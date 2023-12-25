// This file is part of Elastic. License: GPL-3.0+.

use gtk::prelude::*;
use adw::subclass::prelude::*;
use gtk::{gio, glib};

use crate::ElasticWindow;
use crate::ElasticPreferencesWindow;
use crate::i18n::i18n;

mod imp {
    use super::*;

    #[derive(Debug, Default)]
    pub struct ElasticApplication;

    #[glib::object_subclass]
    impl ObjectSubclass for ElasticApplication {
        const NAME: &'static str = "ElasticApplication";
        type Type = super::ElasticApplication;
        type ParentType = adw::Application;
    }

    impl ObjectImpl for ElasticApplication {
        fn constructed(&self) {
            self.parent_constructed();
            let obj = self.obj();
            obj.setup_gactions();
            obj.setup_accels();
        }
    }

    impl ApplicationImpl for ElasticApplication {
        // We connect to the activate callback to create a window when the application
        // has been launched. Additionally, this callback notifies us when the user
        // tries to launch a "second instance" of the application. When they try
        // to do that, we'll just present any existing window.
        fn activate(&self) {
            let application = self.obj();
            // Get the current window or create one if necessary
            let window = if let Some(window) = application.active_window() {
                window
            } else {
                let window = ElasticWindow::new(&*application);
                window.upcast()
            };

            // Ask the window manager/compositor to present the window
            window.present();
        }
    }

    impl GtkApplicationImpl for ElasticApplication {}
    impl AdwApplicationImpl for ElasticApplication {}
}

glib::wrapper! {
    pub struct ElasticApplication(ObjectSubclass<imp::ElasticApplication>)
        @extends gio::Application, gtk::Application, adw::Application,
        @implements gio::ActionGroup, gio::ActionMap;
}

impl ElasticApplication {
    pub fn new(application_id: &str, flags: &gio::ApplicationFlags) -> Self {
        glib::Object::builder()
            .property("application-id", application_id)
            .property("flags", flags)
            .build()
    }

    fn setup_gactions(&self) {
        let about_action = gio::ActionEntry::builder("about")
            .activate(move |app: &Self, _, _| app.show_about())
            .build();
        let preferences_action = gio::ActionEntry::builder("preferences")
            .activate(move |app: &Self, _, _| app.show_preferences())
            .build();
        let quit_action = gio::ActionEntry::builder("quit")
            .activate(move |app: &Self, _, _| app.quit())
            .build();
        self.add_action_entries([
            about_action,
            preferences_action,
            quit_action,
        ]);
    }

    fn setup_accels(&self) {
        self.set_accels_for_action("app.quit", &["<primary>q"]);
        self.set_accels_for_action("app.preferences", &["<primary>comma"]);
        self.set_accels_for_action("editor.basic-view", &["<alt>1"]);
        self.set_accels_for_action("editor.interactive-view", &["<alt>2"]);
        self.set_accels_for_action("editor.run-animation", &["<primary>r"]);
        self.set_accels_for_action("editor.toggle-graph", &["<primary>g"]);
        self.set_accels_for_action("editor.copy-snippet", &["<shift><primary>c"]);
        self.set_accels_for_action("editor.reset", &["<primary>t"]);
    }

    fn show_about(&self) {
        let active_window = self.active_window().unwrap();
        let developers = vec!["Alice Mikhaylenko"];
        let designers = vec!["Tobias Bernard"];
        let appdata = "/app/drey/Elastic/app.drey.Elastic.metainfo.xml";

        let about = adw::AboutWindow::from_appdata(appdata, None);
        about.set_transient_for(Some(&active_window));
        about.set_developers(&developers);
        about.set_designers(&designers);
        // Translators: Replace "translator-credits" with your names, one name per line
        about.set_translator_credits(&i18n("translator-credits"));
        about.set_copyright("© 2021, 2023 Alice Mikhaylenko");

        about.present();
    }

    fn show_preferences(&self) {
        let active_window = self.active_window().unwrap();
        let pref_window = ElasticPreferencesWindow::new(&active_window);

        pref_window.present();
    }
}
