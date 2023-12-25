// This file is part of Elastic. License: GPL-3.0+.

use gtk::prelude::*;
use adw::subclass::prelude::*;
use gtk::{gio, glib};

use crate::glib::Properties;

use std::cell::{Cell, RefCell};

mod imp {
    use super::*;

    #[derive(Debug, Default, Properties, gtk::CompositeTemplate)]
    #[template(resource = "/app/drey/Elastic/preferences_window.ui")]
    #[properties(wrapper_type = super::ElasticPreferencesWindow)]
    pub struct ElasticPreferencesWindow {
        #[property(get, set)]
        use_damping: Cell<bool>,

        settings: RefCell<Option<gio::Settings>>,
    }

    #[glib::object_subclass]
    impl ObjectSubclass for ElasticPreferencesWindow {
        const NAME: &'static str = "ElasticPreferencesWindow";
        type Type = super::ElasticPreferencesWindow;
        type ParentType = adw::PreferencesWindow;

        fn class_init(klass: &mut Self::Class) {
            klass.bind_template();
        }

        fn instance_init(obj: &glib::subclass::InitializingObject<Self>) {
            obj.init_template();
        }
    }

    #[glib::derived_properties]
    impl ObjectImpl for ElasticPreferencesWindow {
        fn constructed(&self) {
            self.parent_constructed();

            let obj = self.obj();

            let settings = gio::Settings::new("app.drey.Elastic");
            settings.bind("use-damping", &*obj, "use-damping").get().set().build();

            self.settings.replace(Some(settings));
        }
    }

    impl WidgetImpl for ElasticPreferencesWindow {}
    impl WindowImpl for ElasticPreferencesWindow {}
    impl AdwWindowImpl for ElasticPreferencesWindow {}
    impl PreferencesWindowImpl for ElasticPreferencesWindow {}
}

glib::wrapper! {
    pub struct ElasticPreferencesWindow(ObjectSubclass<imp::ElasticPreferencesWindow>)
        @extends gtk::Widget, gtk::Window, adw::Window, adw::PreferencesWindow,
        @implements gio::ActionGroup, gio::ActionMap;
}

impl ElasticPreferencesWindow {
    pub fn new(parent: &gtk::Window) -> Self {
        glib::Object::builder()
            .property("transient-for", parent)
            .build()
    }
}
