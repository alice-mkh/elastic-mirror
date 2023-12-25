// This file is part of Elastic. License: GPL-3.0+.

use adw::prelude::*;
use adw::subclass::prelude::*;
use gtk::{glib, graphene, gsk};

use glib::{clone, Properties};
use std::cell::{Cell, RefCell};

use crate::spring_params::ElasticSpringParams;
use crate::transform_bin::ElasticTransformBin;

mod imp {
    use super::*;

    #[derive(Debug, Default, Properties, gtk::CompositeTemplate)]
    #[template(resource = "/app/drey/Elastic/transforms_view.ui")]
    #[properties(wrapper_type = super::ElasticTransformsView)]
    pub struct ElasticTransformsView {
        #[template_child]
        pub scale_bin: gtk::TemplateChild<ElasticTransformBin>,
        #[template_child]
        pub htranslate_bin: gtk::TemplateChild<ElasticTransformBin>,
        #[template_child]
        pub rotate_bin: gtk::TemplateChild<ElasticTransformBin>,
        #[template_child]
        pub vtranslate_bin: gtk::TemplateChild<ElasticTransformBin>,

        #[property(get, set)]
        spring: RefCell<Option<ElasticSpringParams>>,
        #[property(get, set = Self::set_compact)]
        compact: Cell<bool>,

        spring_signals: RefCell<Option<glib::SignalGroup>>,

        pub animation: RefCell<Option<adw::SpringAnimation>>,
        pub invert: Cell<bool>,
    }

    #[glib::object_subclass]
    impl ObjectSubclass for ElasticTransformsView {
        const NAME: &'static str = "ElasticTransformsView";
        type Type = super::ElasticTransformsView;
        type ParentType = gtk::Widget;

        fn class_init(klass: &mut Self::Class) {
            klass.bind_template();
            klass.set_css_name("transforms-view");
        }

        fn instance_init(obj: &glib::subclass::InitializingObject<Self>) {
            obj.init_template();
        }
    }

    #[glib::derived_properties]
    impl ObjectImpl for ElasticTransformsView {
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

            let anim = adw::SpringAnimation::new(
                &*obj, 0.0, 1.0, adw::SpringParams::new_full(1.0, 1.0, 1.0),
                adw::CallbackAnimationTarget::new(clone!(@weak obj => move |value| {
                    obj.imp().set_value(value);
                }))
            );
            anim.set_follow_enable_animations_setting(false);
            self.animation.replace(Some(anim));

            self.set_value(0.0);
        }

        fn dispose(&self) {
            self.dispose_template();
        }
    }

    impl WidgetImpl for ElasticTransformsView {
        fn unmap(&self) {
            self.parent_unmap();

            self.reset_animation();
        }
    }

    impl ElasticTransformsView {
        fn set_compact(&self, value: bool) {
            let obj = self.obj();

            self.compact.replace(value);

            let layout = obj.layout_manager().unwrap();

            let rotate_child = layout.layout_child(&self.rotate_bin.get()).downcast::<gtk::GridLayoutChild>().unwrap();
            let vtranslate_child = layout.layout_child(&self.vtranslate_bin.get()).downcast::<gtk::GridLayoutChild>().unwrap();

            if value {
                rotate_child.set_column(0);
                rotate_child.set_row(1);

                vtranslate_child.set_column(1);
                vtranslate_child.set_row(1);
            } else {
                rotate_child.set_column(2);
                rotate_child.set_row(0);

                vtranslate_child.set_column(3);
                vtranslate_child.set_row(0);
            }
        }

        fn reset_animation(&self) {
            if let Some(anim) = self.animation.borrow().as_ref() {
                anim.set_value_from(match self.invert.get() {
                    true => 1.0,
                    false => 0.0,
                });

                anim.reset ();
            }
        }

        fn set_value(&self, value: f64) {
            let x = adw::lerp(-30.0, 30.0, value) as f32;
            let y = adw::lerp(30.0, -30.0, value) as f32;
            let s = adw::lerp(3.0, 1.0, value).max(0.0) as f32;
            let r = adw::lerp(0.0, 90.0, value) as f32;

            self.htranslate_bin.set_transform(gsk::Transform::new().translate(&graphene::Point::new(x, 0.0)));
            self.vtranslate_bin.set_transform(gsk::Transform::new().translate(&graphene::Point::new(0.0, y)));
            self.scale_bin.set_transform(gsk::Transform::new().scale(s, s));
            self.rotate_bin.set_transform(gsk::Transform::new().rotate(r));
        }
    }
}

glib::wrapper! {
    pub struct ElasticTransformsView(ObjectSubclass<imp::ElasticTransformsView>)
        @extends gtk::Widget;
}

impl ElasticTransformsView {
    pub fn new() -> Self {
        glib::Object::builder().build()
    }

    pub fn run_animation(&self) {
        let imp = self.imp();

        if let Some(anim) = imp.animation.borrow().as_ref() {
            self.spring().unwrap().apply(anim);

            anim.set_value_from(anim.value());
            anim.set_value_to(match imp.invert.get() {
                true => 0.0,
                false => 1.0,
            });

            anim.play ();
        }

        let i = imp.invert.get();
        imp.invert.replace(!i);
    }
}
