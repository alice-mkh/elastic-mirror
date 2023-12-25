// This file is part of Elastic. License: GPL-3.0+.

use gtk::prelude::*;
use adw::subclass::prelude::*;
use gtk::{glib, gio};

use glib::{clone, Properties};
use std::cell::{Cell, RefCell};

use crate::property_row::ElasticPropertyRow;
use crate::spring_params::ElasticSpringParams;

const MIN_DAMPING_RATIO: f64 = 0.01;
const MAX_DAMPING_RATIO: f64 = 1.5;
const DEFAULT_DAMPING_RATIO: f64 = 0.5;
const CRIT_DAMPING_RATIO: f64 = 1.0;

mod imp {
    use super::*;

    #[derive(Debug, Default, Properties, gtk::CompositeTemplate)]
    #[template(resource = "/app/drey/Elastic/properties_view.ui")]
    #[properties(wrapper_type = super::ElasticPropertiesView)]
    pub struct ElasticPropertiesView {
        #[template_child]
        pub damping_row: gtk::TemplateChild<ElasticPropertyRow>,
        #[template_child]
        pub damping_ratio_row: gtk::TemplateChild<ElasticPropertyRow>,
        #[template_child]
        pub mass_row: gtk::TemplateChild<ElasticPropertyRow>,
        #[template_child]
        pub stiffness_row: gtk::TemplateChild<ElasticPropertyRow>,
        #[template_child]
        pub epsilon_row: gtk::TemplateChild<ElasticPropertyRow>,

        #[property(get, set)]
        spring: RefCell<Option<ElasticSpringParams>>,
        #[property(get, set)]
        use_damping: Cell<bool>,
        #[property(get, set = Self::set_compact)]
        compact: Cell<bool>,

        settings: RefCell<Option<gio::Settings>>,
        spring_bindings: RefCell<Option<glib::BindingGroup>>,
        spring_signals: RefCell<Option<glib::SignalGroup>>,
    }

    #[glib::object_subclass]
    impl ObjectSubclass for ElasticPropertiesView {
        const NAME: &'static str = "ElasticPropertiesView";
        type Type = super::ElasticPropertiesView;
        type ParentType = gtk::Widget;

        fn class_init(klass: &mut Self::Class) {
            ElasticPropertyRow::ensure_type();

            klass.bind_template();
            klass.set_css_name("properties-view");
        }

        fn instance_init(obj: &glib::subclass::InitializingObject<Self>) {
            obj.init_template();
        }
    }

    #[glib::derived_properties]
    impl ObjectImpl for ElasticPropertiesView {
        fn constructed(&self) {
            self.parent_constructed();

            let obj = self.obj();

            let settings = gio::Settings::new("app.drey.Elastic");
            settings.bind("use-damping", &*obj, "use-damping").get().build();
            self.settings.replace(Some(settings));

            let bindings = glib::BindingGroup::new();
            bindings.bind("damping",       &*self.damping_row,       "value").sync_create().bidirectional().build();
            bindings.bind("damping-ratio", &*self.damping_ratio_row, "value").sync_create().bidirectional().build();
            bindings.bind("mass",          &*self.mass_row,          "value").sync_create().bidirectional().build();
            bindings.bind("stiffness",     &*self.stiffness_row,     "value").sync_create().bidirectional().build();
            bindings.bind("epsilon",       &*self.epsilon_row,       "value").sync_create().bidirectional().build();
            obj.bind_property("spring", &bindings, "source").build();
            self.spring_bindings.replace(Some(bindings));

            let signals = glib::SignalGroup::new::<ElasticSpringParams>();
            signals.connect_notify_local(
                Some("damping-ratio"),
                clone!(@weak obj => move |_, _| {
                    obj.imp().sync_damping();
                }),
            );
            obj.bind_property("spring", &signals, "target").build();
            self.spring_signals.replace(Some(signals));

            obj.connect_spring_notify(clone!(@weak obj => move |_| {
                obj.imp().sync_damping();
            }));
        }

        fn dispose(&self) {
            self.dispose_template();
        }
    }

    impl WidgetImpl for ElasticPropertiesView {}

    impl ElasticPropertiesView {
        fn set_compact(&self, value: bool) {
            let obj = self.obj();

            self.compact.replace(value);

            let layout = obj.layout_manager().unwrap();

            let mass_child = layout.layout_child(&self.mass_row.get()).downcast::<gtk::GridLayoutChild>().unwrap();
            let stiffness_child = layout.layout_child(&self.stiffness_row.get()).downcast::<gtk::GridLayoutChild>().unwrap();
            let epsilon_child = layout.layout_child(&self.epsilon_row.get()).downcast::<gtk::GridLayoutChild>().unwrap();

            if value {
                mass_child.set_column(0);
                epsilon_child.set_column(0);

                mass_child.set_row(1);
                stiffness_child.set_row(2);
                epsilon_child.set_row(3);
            } else {
                mass_child.set_column(1);
                epsilon_child.set_column(1);

                mass_child.set_row(0);
                stiffness_child.set_row(1);
                epsilon_child.set_row(1);
            }
        }

        fn sync_damping(&self) {
            let obj = self.obj();
            let spring = obj.spring().unwrap();
            let row = &self.damping_row;

            row.set_lower(spring.damping_for_damping_ratio(MIN_DAMPING_RATIO));
            row.set_upper(spring.damping_for_damping_ratio(MAX_DAMPING_RATIO));
            row.set_mark(spring.damping_for_damping_ratio(DEFAULT_DAMPING_RATIO));
            row.set_secondary_mark(spring.damping_for_damping_ratio(CRIT_DAMPING_RATIO));
            row.set_value(row.value().clamp (row.lower(), row.upper()));
        }
    }
}

glib::wrapper! {
    pub struct ElasticPropertiesView(ObjectSubclass<imp::ElasticPropertiesView>)
        @extends gtk::Widget;
}

impl ElasticPropertiesView {
    pub fn new() -> Self {
        glib::Object::builder().build()
    }
}
