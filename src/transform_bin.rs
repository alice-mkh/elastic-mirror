// This file is part of Elastic. License: GPL-3.0+.

use adw::prelude::*;
use adw::subclass::prelude::*;
use gtk::{glib, graphene, gsk};

use glib::{clone, Properties};
use std::cell::RefCell;

mod imp {
    use super::*;

    #[derive(Debug, Default, Properties)]
    #[properties(wrapper_type = super::ElasticTransformBin)]
    pub struct ElasticTransformBin {
        #[property(get, set)]
        transform: RefCell<Option<gsk::Transform>>,
    }

    #[glib::object_subclass]
    impl ObjectSubclass for ElasticTransformBin {
        const NAME: &'static str = "ElasticTransformBin";
        type Type = super::ElasticTransformBin;
        type ParentType = adw::Bin;

        fn class_init(klass: &mut Self::Class) {
            klass.set_css_name("transform-bin");
        }
    }

    #[glib::derived_properties]
    impl ObjectImpl for ElasticTransformBin {
        fn constructed(&self) {
            self.parent_constructed();

            let obj = self.obj();

            obj.set_layout_manager(None::<gtk::LayoutManager>);

            obj.connect_transform_notify(clone!(@weak obj => move |_| {
                obj.queue_allocate();
            }));
        }
    }

    impl WidgetImpl for ElasticTransformBin {
        fn measure(&self, orientation: gtk::Orientation, for_size: i32) -> (i32, i32, i32, i32) {
            let obj = self.obj();

            if let Some(child) = obj.child() {
                child.measure(orientation, for_size)
            } else {
                (0, 0, -1, -1)
            }
        }

        fn size_allocate(&self, width: i32, height: i32, baseline: i32) {
            let obj = self.obj();

            if let Some(child) = obj.child() {
                let mut t = gsk::Transform::new();

                t = t.translate(&graphene::Point::new(
                    (width as f32 / 2.0).round(), (height as f32 / 2.0).round()
                ));
                t = t.transform(self.transform.borrow().as_ref());
                t = t.translate(&graphene::Point::new(
                    (-width as f32 / 2.0).round(), (-height as f32 / 2.0).round()
                ));

                child.allocate(width, height, baseline, Some(t));
            }
        }
    }

    impl BinImpl for ElasticTransformBin {}
}

glib::wrapper! {
    pub struct ElasticTransformBin(ObjectSubclass<imp::ElasticTransformBin>)
        @extends gtk::Widget, adw::Bin;
}

impl ElasticTransformBin {
    pub fn new() -> Self {
        glib::Object::builder().build()
    }
}
