// This file is part of Elastic. License: GPL-3.0+.

use gtk::prelude::*;
use adw::subclass::prelude::*;
use gtk::{gdk, glib};

use glib::{clone, Properties};

use std::cell::RefCell;

use crate::basic_view::ElasticBasicView;
//use crate::export_view::ElasticExportView;
use crate::inline_stack_switcher::ElasticInlineStackSwitcher;
use crate::interactive_view::ElasticInteractiveView;
use crate::properties_view::ElasticPropertiesView;
use crate::spring_params::ElasticSpringParams;

use crate::i18n::i18n;

mod imp {
    use super::*;

    #[derive(Debug, Default, Properties, gtk::CompositeTemplate)]
    #[template(resource = "/app/drey/Elastic/window.ui")]
    #[properties(wrapper_type = super::ElasticWindow)]
    pub struct ElasticWindow {
        #[template_child]
        pub toast_overlay: TemplateChild<adw::ToastOverlay>,
        #[template_child]
        pub stack: TemplateChild<gtk::Stack>,
        #[template_child]
        basic_view: TemplateChild<ElasticBasicView>,
        #[template_child]
        interactive_view: TemplateChild<ElasticInteractiveView>,

        #[property(get, set)]
        spring: RefCell<Option<ElasticSpringParams>>,
    }

    #[glib::object_subclass]
    impl ObjectSubclass for ElasticWindow {
        const NAME: &'static str = "ElasticWindow";
        type Type = super::ElasticWindow;
        type ParentType = adw::ApplicationWindow;

        fn class_init(klass: &mut Self::Class) {
            // ElasticExportView::ensure_type();
            ElasticInlineStackSwitcher::ensure_type();
            ElasticPropertiesView::ensure_type();

            klass.bind_template();

            klass.install_action ("editor.reset", None, move |window, _, _| {
                window.spring().unwrap().reset_to_defaults();
            });
            klass.install_action ("editor.basic-view", None, move |window, _, _| {
                let imp = window.imp();
                imp.stack.set_visible_child(&imp.basic_view.get());
            });
            klass.install_action ("editor.interactive-view", None, move |window, _, _| {
                let imp = window.imp();
                imp.stack.set_visible_child(&imp.interactive_view.get());
            });

            klass.add_binding_action (gdk::Key::W, gdk::ModifierType::CONTROL_MASK, "window.close", None);
        }

        fn instance_init(obj: &glib::subclass::InitializingObject<Self>) {
            obj.init_template();
        }
    }

    #[glib::derived_properties]
    impl ObjectImpl for ElasticWindow {
        fn constructed(&self) {
            self.parent_constructed();

            let obj = self.obj();
            let spring = ElasticSpringParams::new();
            obj.set_spring(spring.clone());

            spring.connect_is_modified_notify(clone!(@weak obj => move |_| {
                let spring = obj.spring().unwrap();
                obj.action_set_enabled("editor.reset", spring.is_modified());
            }));

            obj.action_set_enabled("editor.reset", false);

            self.stack.connect_visible_child_notify(clone!(@weak obj => move |_| {
                let imp = obj.imp();
                let child = imp.stack.visible_child().unwrap();

                obj.action_set_enabled("editor.basic-view", child != imp.basic_view.get());
                obj.action_set_enabled("editor.interactive-view", child != imp.interactive_view.get());
            }));
        }
    }

    impl WidgetImpl for ElasticWindow {
        fn snapshot(&self, snapshot: &gtk::Snapshot) {
            self.parent_snapshot(snapshot);

            let widget = self.obj().clone().upcast::<gtk::Widget>();
            self.interactive_view.snapshot_root(&widget, snapshot);
        }
    }

    impl WindowImpl for ElasticWindow {}
    impl ApplicationWindowImpl for ElasticWindow {}
    impl AdwApplicationWindowImpl for ElasticWindow {}
}

glib::wrapper! {
    pub struct ElasticWindow(ObjectSubclass<imp::ElasticWindow>)
        @extends gtk::Widget, gtk::Window, gtk::ApplicationWindow, adw::ApplicationWindow;
}

impl ElasticWindow {
    pub fn new<P: glib::IsA<gtk::Application>>(application: &P) -> Self {
        glib::Object::builder()
            .property("application", application)
            .build()
    }

    pub fn show_copy_toast(&self) {
        let imp = self.imp();
        let toast = adw::Toast::new(&i18n("Copied to clipboard"));

        imp.toast_overlay.add_toast(toast);
    }
}
