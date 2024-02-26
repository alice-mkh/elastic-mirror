// This file is part of Elastic. License: GPL-3.0+.

// For the most part a direct port of gtkstackswitcher.c

use gtk::prelude::*;
use adw::subclass::prelude::*;
use gtk::{glib, gio};

use glib::{clone, Properties};
use std::cell::{Cell, RefCell};

const TIMEOUT_EXPAND: i32 = 500;

mod imp {
    use super::*;

    #[derive(Debug, Default, Properties)]
    #[properties(wrapper_type = super::ElasticInlineStackSwitcher)]
    pub struct ElasticInlineStackSwitcher {
        #[property(get, set = Self::set_stack, nullable)]
        stack: RefCell<Option<gtk::Stack>>,

        pages: RefCell<Option<gtk::SelectionModel>>,
        model_signals: RefCell<Option<glib::SignalGroup>>,
        selection_signals: RefCell<Option<glib::SignalGroup>>,
    }

    #[glib::object_subclass]
    impl ObjectSubclass for ElasticInlineStackSwitcher {
        const NAME: &'static str = "ElasticInlineStackSwitcher";
        type Type = super::ElasticInlineStackSwitcher;
        type ParentType = gtk::Widget;

        fn class_init(klass: &mut Self::Class) {
            klass.set_css_name("inline-stack-switcher");
            klass.set_accessible_role(gtk::AccessibleRole::TabList);
            klass.set_layout_manager_type::<gtk::BoxLayout>();
        }
    }

    #[glib::derived_properties]
    impl ObjectImpl for ElasticInlineStackSwitcher {
        fn constructed(&self) {
            self.parent_constructed();

            let obj = self.obj();

            let signals = glib::SignalGroup::new::<gio::ListModel>();
            signals.connect_local(
                "items-changed",
                false,
                clone!(@weak obj => @default-return None, move |_| {
                    let imp = obj.imp();
                    imp.clear_switcher();
                    imp.populate_switcher();
                    None
                })
            );
            self.model_signals.replace(Some(signals));

            let signals = glib::SignalGroup::new::<gtk::SelectionModel>();
            signals.connect_local(
                "selection-changed",
                false,
                clone!(@weak obj => @default-return None, move |values| {
                    let position = values[1].get::<u32>().unwrap();
                    let n_items = values[1].get::<u32>().unwrap();
                    print!("{} {}\n", position, n_items);
                    None
                })
            );
            self.selection_signals.replace(Some(signals));
        }

        fn dispose(&self) {
            let obj = self.obj();

            if obj.stack() != None {
                self.disconnect_stack();
            }
        }
    }

    impl WidgetImpl for ElasticInlineStackSwitcher {}

    impl ElasticInlineStackSwitcher {
        fn set_stack(&self, value: Option<gtk::Stack>) {
            let obj = self.obj();

            if obj.stack() != None {
                self.disconnect_stack();
            }

            self.stack.replace(value);

            if obj.stack() != None {
                self.connect_stack();
            }
        }

        fn connect_stack(&self) {
            let obj = self.obj();
            let stack = obj.stack().unwrap();

            let pages = stack.pages();
            if let Some(signals) = self.model_signals.borrow().as_ref() {
                signals.set_target(Some(&pages));
            }
            if let Some(signals) = self.selection_signals.borrow().as_ref() {
                signals.set_target(Some(&pages));
            }
            self.pages.replace(Some(pages));

            self.populate_switcher();
        }

        fn disconnect_stack(&self) {
            self.clear_switcher();

            self.pages.replace(None);
            if let Some(signals) = self.model_signals.borrow().as_ref() {
                signals.set_target(None::<&gio::ListModel>);
            }
            if let Some(signals) = self.selection_signals.borrow().as_ref() {
                signals.set_target(None::<&gtk::SelectionModel>);
            }
        }

        fn populate_switcher(&self) {
            for i in 0..self.pages.borrow().as_ref().unwrap().n_items() {
                self.add_child(i);
            }
        }

        fn clear_switcher(&self) {
        }

        fn add_child(&self, i: u32) {
        }

        fn update_button(&self, page: gtk::StackPage, button: gtk::Button) {
            let icon_name = page.icon_name();
            let title = page.title();
            let uses_underline = page.uses_underline();

            if icon_name != None {
                button.set_icon_name(icon_name.unwrap().as_str());
                match title {
                    Some(title) => button.set_tooltip_text(Some(title.as_str())),
                    None => button.set_tooltip_text(None),
                };
            } else if title != None {
                button.set_label(title.unwrap().as_str());
                button.set_use_underline(uses_underline);
                button.set_tooltip_text(None);
            }

            // FIXME this doesn't handle null
            button.update_property(&[gtk::accessible::Property::Label(&page.title().unwrap().as_str())]);

            button.set_visible(page.is_visible() && (page.title() != None || page.icon_name() != None));

            if page.needs_attention() {
                button.add_css_class("needs-attention");
            } else {
                button.remove_css_class("needs-attention");
            }
        }

        fn should_hide_separators(&self, widget: Option<gtk::Widget>) -> bool {
            if let Some(widget) = widget {
                let flags = widget.state_flags();

                if (flags & (gtk::StateFlags::PRELIGHT |
                             gtk::StateFlags::ACTIVE |
                             gtk::StateFlags::CHECKED)) != gtk::StateFlags::empty() {
                    return true;
                }

                if flags & gtk::StateFlags::FOCUSED != gtk::StateFlags::empty() &&
                   flags & gtk::StateFlags::FOCUS_VISIBLE != gtk::StateFlags::empty() {
                    return true;
                }

                false
            } else {
                true
            }
        }

        fn update_separator(&self, separator: &gtk::Widget) {
            let prev_button = separator.prev_sibling ();
            let next_button = separator.next_sibling ();

            separator.set_visible(prev_button != None && next_button != None);

            if self.should_hide_separators(prev_button) ||
               self.should_hide_separators(next_button) {
                separator.add_css_class("hidden");
            } else {
                separator.remove_css_class("hidden");
            }
        }
    }
}

glib::wrapper! {
    pub struct ElasticInlineStackSwitcher(ObjectSubclass<imp::ElasticInlineStackSwitcher>)
        @extends gtk::Widget;
}

impl ElasticInlineStackSwitcher {
    pub fn new() -> Self {
        glib::Object::builder().build()
    }
}
