// This file is part of Elastic. License: GPL-3.0+.

use gtk::prelude::*;
use adw::subclass::prelude::*;
use gtk::glib;

use glib::{clone, Properties};

use std::cell::{Cell, RefCell};

mod imp {
    use super::*;

    #[derive(Debug, Default, Properties, gtk::CompositeTemplate)]
    #[template(resource = "/app/drey/Elastic/property_row.ui")]
    #[properties(wrapper_type = super::ElasticPropertyRow)]
    pub struct ElasticPropertyRow {
        #[template_child]
        pub scale: TemplateChild<gtk::Scale>,

        #[property(get, set)]
        title: RefCell<String>,
        #[property(get, set)]
        description: RefCell<String>,
        #[property(get, set)]
        description_tooltip: RefCell<String>,
        #[property(get, set)]
        digits: Cell<u32>,
        #[property(get, set)]
        upper: Cell<f64>,
        #[property(get, set)]
        lower: Cell<f64>,
        #[property(get, set)]
        value: Cell<f64>,
        #[property(get, set)]
        step_increment: Cell<f64>,
        #[property(get, set)]
        page_increment: Cell<f64>,

        #[property(get, set)]
        mark: Cell<f64>,
        #[property(get, set)]
        secondary_mark: Cell<f64>,
        #[property(get, set)]
        has_secondary_mark: Cell<bool>,
    }

    #[glib::object_subclass]
    impl ObjectSubclass for ElasticPropertyRow {
        const NAME: &'static str = "ElasticPropertyRow";
        type Type = super::ElasticPropertyRow;
        type ParentType = adw::Bin;

        fn class_init(klass: &mut Self::Class) {
            klass.bind_template();
            klass.set_css_name("property-row");
        }

        fn instance_init(obj: &glib::subclass::InitializingObject<Self>) {
            obj.init_template();
        }
    }

    #[glib::derived_properties]
    impl ObjectImpl for ElasticPropertyRow {
        fn constructed(&self) {
            self.parent_constructed();

            let obj = self.obj();
            obj.update_marks();

            obj.connect_mark_notify(clone!(@weak obj => move |_| {
                obj.update_marks();
            }));
            obj.connect_secondary_mark_notify(clone!(@weak obj => move |_| {
                obj.update_marks();
            }));
            obj.connect_has_secondary_mark_notify(clone!(@weak obj => move |_| {
                obj.update_marks();
            }));
        }
    }

    impl WidgetImpl for ElasticPropertyRow {}
    impl BinImpl for ElasticPropertyRow {}
}

glib::wrapper! {
    pub struct ElasticPropertyRow(ObjectSubclass<imp::ElasticPropertyRow>)
        @extends gtk::Widget, adw::Bin;
}

impl ElasticPropertyRow {
    pub fn new() -> Self {
        glib::Object::builder().build()
    }

    fn update_marks(&self) {
        let imp = self.imp();

        imp.scale.clear_marks();

        imp.scale.add_mark(self.mark(), gtk::PositionType::Bottom, None);

        if self.has_secondary_mark() {
            imp.scale.add_mark(self.secondary_mark(), gtk::PositionType::Bottom, None);
        }
    }
}
