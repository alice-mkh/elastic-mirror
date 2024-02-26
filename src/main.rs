// This file is part of Elastic. License: GPL-3.0+.

mod application;
mod basic_view;
mod config;
mod graph_view;
mod i18n;
mod inline_stack_switcher;
mod interactive_view;
mod preferences_window;
mod properties_view;
mod property_row;
mod spring_params;
mod transform_bin;
mod transforms_view;
mod window;

use self::application::ElasticApplication;
use self::preferences_window::ElasticPreferencesWindow;
use self::window::ElasticWindow;

use config::{GETTEXT_PACKAGE, LOCALEDIR, PKGDATADIR};
use gettextrs::{bind_textdomain_codeset, bindtextdomain, textdomain};
use gtk::{gio, glib};
use gtk::prelude::*;
use sourceview5::*;

fn main() -> glib::ExitCode {
    bindtextdomain(GETTEXT_PACKAGE, LOCALEDIR).expect("Unable to bind the text domain");
    bind_textdomain_codeset(GETTEXT_PACKAGE, "UTF-8")
        .expect("Unable to set the text domain encoding");
    textdomain(GETTEXT_PACKAGE).expect("Unable to switch to the text domain");

    let resources = gio::Resource::load(PKGDATADIR.to_owned() + "/elastic.gresource")
        .expect("Could not load resources");
    gio::resources_register(&resources);

    gtk::init().expect("Failed to init gtk");
    sourceview5::init();

    let app = ElasticApplication::new("app.drey.Elastic", &gio::ApplicationFlags::empty());
    app.run()
}
