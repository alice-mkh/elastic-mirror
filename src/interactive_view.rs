// This file is part of Elastic. License: GPL-3.0+.

use adw::prelude::*;
use adw::subclass::prelude::*;
use gtk::{gdk, glib, graphene, gsk};

use glib::{clone, Properties};
use std::cell::{Cell, RefCell};

use crate::spring_params::ElasticSpringParams;
use crate::transform_bin::ElasticTransformBin;

mod imp {
    use super::*;

    #[derive(Debug, Default, Properties, gtk::CompositeTemplate)]
    #[template(resource = "/app/drey/Elastic/interactive_view.ui")]
    #[properties(wrapper_type = super::ElasticInteractiveView)]
    pub struct ElasticInteractiveView {
        #[template_child]
        pub transform_bin: gtk::TemplateChild<ElasticTransformBin>,
        #[template_child]
        pub child: gtk::TemplateChild<gtk::Widget>,
        #[template_child]
        pub drag_gesture: gtk::TemplateChild<gtk::GestureDrag>,
        #[template_child]
        pub swipe_gesture: gtk::TemplateChild<gtk::GestureSwipe>,

        #[property(get, set)]
        spring: RefCell<Option<ElasticSpringParams>>,
        spring_signals: RefCell<Option<glib::SignalGroup>>,

        pub animation_x: RefCell<Option<adw::SpringAnimation>>,
        pub animation_y: RefCell<Option<adw::SpringAnimation>>,

        pub start_x: Cell<f64>,
        pub start_y: Cell<f64>,
        pub last_x: Cell<f64>,
        pub last_y: Cell<f64>,
    }

    #[glib::object_subclass]
    impl ObjectSubclass for ElasticInteractiveView {
        const NAME: &'static str = "ElasticInteractiveView";
        type Type = super::ElasticInteractiveView;
        type ParentType = adw::Bin;

        fn class_init(klass: &mut Self::Class) {
            klass.bind_template();
            klass.set_css_name("interactive-view");
        }

        fn instance_init(obj: &glib::subclass::InitializingObject<Self>) {
            obj.init_template();
        }
    }

    #[glib::derived_properties]
    impl ObjectImpl for ElasticInteractiveView {
        fn constructed(&self) {
            self.parent_constructed();

            let obj = self.obj();

            let signals = glib::SignalGroup::new::<ElasticSpringParams>();
            signals.connect_local(
                "changed",
                false,
                clone!(@weak obj => @default-return None, move |_| {
                    obj.imp().reset_animation();
                    None
                })
            );
            obj.bind_property("spring", &signals, "target").build();
            self.spring_signals.replace(Some(signals));

            obj.connect_spring_notify(clone!(@weak obj => move |_| {
                obj.imp().reset_animation();
            }));

            self.child.set_cursor(gdk::Cursor::from_name("grab", None).as_ref());

            self.drag_gesture.connect_drag_begin(clone!(@weak obj => move |_, start_x, start_y| {
                obj.imp().begin_drag(start_x, start_y);
            }));
            self.drag_gesture.connect_drag_update(clone!(@weak obj => move |_, offset_x, offset_y| {
                let imp = obj.imp();

                imp.set_translation(
                    imp.start_x.get() + offset_x,
                    imp.start_y.get() + offset_y,
                );
            }));
            self.drag_gesture.connect_cancel(clone!(@weak obj => move |_, _| {
                obj.imp().animate(0.0, 0.0);
            }));
            self.swipe_gesture.connect_swipe(clone!(@weak obj => move |_, velocity_x, velocity_y| {
                obj.imp().animate(velocity_x, velocity_y);
            }));
            self.swipe_gesture.group_with(&self.drag_gesture.get());

            let anim = adw::SpringAnimation::new(
                &*obj, 0.0, 0.0, adw::SpringParams::new_full(1.0, 1.0, 1.0),
                adw::CallbackAnimationTarget::new(clone!(@weak obj => move |value| {
                    obj.imp().set_translation(value, obj.imp().last_y.get());
                }))
            );
            anim.set_follow_enable_animations_setting(false);
            self.animation_x.replace(Some(anim));

            let anim = adw::SpringAnimation::new(
                &*obj, 0.0, 0.0, adw::SpringParams::new_full(1.0, 1.0, 1.0),
                adw::CallbackAnimationTarget::new(clone!(@weak obj => move |value| {
                    obj.imp().set_translation(obj.imp().last_x.get(), value);
                }))
            );
            anim.set_follow_enable_animations_setting(false);
            self.animation_y.replace(Some(anim));
        }
    }

    impl WidgetImpl for ElasticInteractiveView {
        fn unmap(&self) {
            self.parent_unmap();

            self.reset_animation();
        }

        fn snapshot(&self, snapshot: &gtk::Snapshot) {
            if !self.is_child_out_of_bounds() {
                self.parent_snapshot(snapshot);
            }
        }
    }

    impl BinImpl for ElasticInteractiveView {}

    impl ElasticInteractiveView {
        fn begin_drag(&self, start_x: f64, start_y: f64) {
            let obj = self.obj();
            let picked = obj.pick(start_x, start_y, gtk::PickFlags::DEFAULT);
            if picked != Some(self.child.get()) {
                self.drag_gesture.set_state(gtk::EventSequenceState::Denied);
                return;
            }

            self.drag_gesture.set_state(gtk::EventSequenceState::Claimed);
            self.start_x.replace(self.last_x.get());
            self.start_y.replace(self.last_y.get());

            if let Some(anim) = self.animation_x.borrow().as_ref() {
                anim.reset ();
            }
            if let Some(anim) = self.animation_y.borrow().as_ref() {
                anim.reset ();
            }

            self.set_translation(self.start_x.get(), self.start_y.get());

            self.child.set_cursor(gdk::Cursor::from_name("grabbing", None).as_ref());
        }

        fn animate(&self, velocity_x: f64, velocity_y: f64) {
            self.child.set_cursor(gdk::Cursor::from_name("grab", None).as_ref());

            let obj = self.obj();

            if let Some(anim) = self.animation_x.borrow().as_ref() {
                obj.spring().unwrap().apply(anim);

                anim.set_value_from(self.last_x.get());

                anim.set_initial_velocity(velocity_x);

                anim.play();
            }

            if let Some(anim) = self.animation_y.borrow().as_ref() {
                obj.spring().unwrap().apply(anim);

                anim.set_value_from(self.last_y.get());

                anim.set_initial_velocity(velocity_y);

                anim.play();
            }
        }

        fn set_translation(&self, x: f64, y: f64) {
            self.last_x.replace(x);
            self.last_y.replace(y);

            let point = graphene::Point::new(x as f32, y as f32);
            let transform = gsk::Transform::new().translate(&point);
            self.transform_bin.set_transform(transform);
        }

        fn reset_animation(&self) {
            if let Some(anim) = self.animation_x.borrow().as_ref() {
                anim.reset ();
            }
            if let Some(anim) = self.animation_y.borrow().as_ref() {
                anim.reset ();
            }

            self.set_translation(0.0, 0.0);
        }

        pub fn is_child_out_of_bounds(&self) -> bool {
            let obj = self.obj();
            let width = obj.width() as f64;
            let height = obj.height() as f64;

            let child_width = self.child.width() as f64;
            let child_height = self.child.height() as f64;

            let last_x = self.last_x.get();
            let last_y = self.last_y.get();

            if last_x < (width - child_width) / -2.0 {
                return true;
            }
            if last_x > (width - child_width) / 2.0 {
                return true;
            }
            if last_y < (height - child_height) / -2.0 {
                return true;
            }
            if last_y > (height - child_height) / 2.0 {
                return true;
            }

            false
        }
    }
}

glib::wrapper! {
    pub struct ElasticInteractiveView(ObjectSubclass<imp::ElasticInteractiveView>)
        @extends gtk::Widget, adw::Bin;
}

impl ElasticInteractiveView {
    pub fn new() -> Self {
        glib::Object::builder().build()
    }

    pub fn snapshot_root(&self, root: &gtk::Widget, snapshot: &gtk::Snapshot) {
        let imp = self.imp();

        if !imp.is_child_out_of_bounds() {
            return;
        }

        if let Some(matrix) = self.compute_transform(root) {
            snapshot.save();
            snapshot.transform_matrix(&matrix);

            let child = self.child().unwrap();
            self.snapshot_child(&child, snapshot);

            snapshot.restore();
        }
    }
}
