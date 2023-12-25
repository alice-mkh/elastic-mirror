// This file is part of Elastic. License: GPL-3.0+.

use gtk::prelude::*;
use adw::subclass::prelude::*;
use gtk::glib;

use glib::Properties;
use std::cell::{Cell, RefCell};

use crate::graph_view::ElasticGraphView;
use crate::property_row::ElasticPropertyRow;
use crate::spring_params::ElasticSpringParams;
use crate::transforms_view::ElasticTransformsView;

mod imp {
    use super::*;

    #[derive(Debug, Default, Properties, gtk::CompositeTemplate)]
    #[template(resource = "/app/drey/Elastic/basic_view.ui")]
    #[properties(wrapper_type = super::ElasticBasicView)]
    pub struct ElasticBasicView {
        #[template_child]
        pub stack: gtk::TemplateChild<gtk::Stack>,
        #[template_child]
        pub transforms_view: gtk::TemplateChild<ElasticTransformsView>,
        #[template_child]
        pub graph_view: gtk::TemplateChild<ElasticGraphView>,
        #[template_child]
        pub bottom_box: gtk::TemplateChild<gtk::Box>,
        #[template_child]
        pub bottom_separator: gtk::TemplateChild<gtk::Separator>,
        #[template_child]
        pub button_box: gtk::TemplateChild<gtk::Box>,
        #[template_child]
        pub velocity_row: gtk::TemplateChild<ElasticPropertyRow>,

        #[property(get, set)]
        spring: RefCell<Option<ElasticSpringParams>>,
        #[property(get, set = Self::set_showing_graph)]
        showing_graph: Cell<bool>,
        #[property(get, set = Self::set_compact)]
        compact: Cell<bool>,

        spring_bindings: RefCell<Option<glib::BindingGroup>>,
    }

    #[glib::object_subclass]
    impl ObjectSubclass for ElasticBasicView {
        const NAME: &'static str = "ElasticBasicView";
        type Type = super::ElasticBasicView;
        type ParentType = adw::Bin;

        fn class_init(klass: &mut Self::Class) {
            klass.install_property_action("editor.toggle-graph", "showing-graph");
            klass.install_action("editor.run-animation", None, move |view, _, _| {
                if view.showing_graph() {
                    view.imp().graph_view.run_animation();
                } else {
                    view.imp().transforms_view.run_animation();
                }
            });

            klass.bind_template();
            klass.set_css_name("basic-view");
        }

        fn instance_init(obj: &glib::subclass::InitializingObject<Self>) {
            obj.init_template();
        }
    }

    #[glib::derived_properties]
    impl ObjectImpl for ElasticBasicView {
        fn constructed(&self) {
            self.parent_constructed();

            let obj = self.obj();

            let bindings = glib::BindingGroup::new();
            bindings.bind("velocity", &*self.velocity_row, "value").sync_create().bidirectional().build();
            obj.bind_property("spring", &bindings, "source").build();
            self.spring_bindings.replace(Some(bindings));
        }
    }

    impl WidgetImpl for ElasticBasicView {}

    impl BinImpl for ElasticBasicView {}

    impl ElasticBasicView {
        fn set_showing_graph(&self, value: bool) {
            self.showing_graph.replace(value);

            if value {
                self.stack.set_visible_child(&self.graph_view.get());
            } else {
                self.stack.set_visible_child(&self.transforms_view.get());
            }
        }

        fn set_compact(&self, value: bool) {
            self.compact.replace(value);

            if value {
                self.bottom_box.set_orientation(gtk::Orientation::Vertical);
                self.bottom_box.set_margin_end(0);
                self.bottom_separator.set_visible(true);
                self.button_box.set_margin_top(12);
                self.button_box.set_margin_bottom(12);
            } else {
                self.bottom_box.set_orientation(gtk::Orientation::Horizontal);
                self.bottom_box.set_margin_end(18);
                self.bottom_separator.set_visible(false);
                self.button_box.set_margin_top(0);
                self.button_box.set_margin_bottom(0);
            }
        }
    }
}

glib::wrapper! {
    pub struct ElasticBasicView(ObjectSubclass<imp::ElasticBasicView>)
        @extends gtk::Widget, adw::Bin;
}

impl ElasticBasicView {
    pub fn new() -> Self {
        glib::Object::builder().build()
    }
}
