// This file is part of Elastic. License: GPL-3.0+.

use adw::prelude::*;
use adw::subclass::prelude::*;
use gtk::{cairo, gdk, glib};

use glib::{clone, Properties};
use std::cell::{Cell, RefCell};

use crate::i18n::i18n_f;
use crate::spring_params::ElasticSpringParams;

const TOP_PADDING: f64 = 24.0;
const START_VALUE: f64 = 0.0;
const END_VALUE: f64 = 1.0;
const N_POINTS: i32 = 1000;

const YELLOW_1: &str = "#f9f06b";
const YELLOW_5: &str = "#e5a50a";

mod imp {
    use super::*;

    #[derive(Debug)]
    pub struct GraphPoint {
        time: i64,
        value: f64,
    }

    #[derive(Debug, Default, Properties, gtk::CompositeTemplate)]
    #[template(resource = "/app/drey/Elastic/graph_view.ui")]
    #[properties(wrapper_type = super::ElasticGraphView)]
    pub struct ElasticGraphView {
        #[template_child]
        pub darea: gtk::TemplateChild<gtk::DrawingArea>,
        #[template_child]
        pub label_box: gtk::TemplateChild<gtk::Box>,
        #[template_child]
        pub duration_label: gtk::TemplateChild<gtk::Label>,
        #[template_child]
        pub min_label: gtk::TemplateChild<gtk::Label>,
        #[template_child]
        pub max_label: gtk::TemplateChild<gtk::Label>,

        #[property(get, set)]
        spring: RefCell<Option<ElasticSpringParams>>,

        spring_signals: RefCell<Option<glib::SignalGroup>>,

        pub animation: RefCell<Option<adw::SpringAnimation>>,
        pub points: RefCell<Vec<GraphPoint>>,
        pub start_time: Cell<i64>,
        pub current_time: Cell<i64>,
        pub duration: Cell<i64>,
        pub min: Cell<f64>,
        pub max: Cell<f64>,

        pub last_index: Cell<i32>,
    }

    #[glib::object_subclass]
    impl ObjectSubclass for ElasticGraphView {
        const NAME: &'static str = "ElasticGraphView";
        type Type = super::ElasticGraphView;
        type ParentType = adw::Bin;

        fn class_init(klass: &mut Self::Class) {
            klass.bind_template();
            klass.set_css_name("graph-view");
        }

        fn instance_init(obj: &glib::subclass::InitializingObject<Self>) {
            obj.init_template();
        }
    }

    #[glib::derived_properties]
    impl ObjectImpl for ElasticGraphView {
        fn constructed(&self) {
            self.parent_constructed();

            let obj = self.obj();

            let signals = glib::SignalGroup::new::<ElasticSpringParams>();
            signals.connect_local(
                "changed",
                false,
                clone!(@weak obj => @default-return None, move |_| {
                    obj.imp().prepare_graph();
                    None
                })
            );
            obj.bind_property("spring", &signals, "target").build();
            self.spring_signals.replace(Some(signals));

            obj.connect_spring_notify(clone!(@weak obj => move |_| {
                obj.imp().prepare_graph();
            }));

            let anim = adw::SpringAnimation::new(
                &*obj, START_VALUE, END_VALUE, adw::SpringParams::new_full(1.0, 1.0, 1.0),
                adw::CallbackAnimationTarget::new(clone!(@weak obj => move |_| {
                    let imp = obj.imp();
                    let clock = obj.frame_clock().unwrap();

                    imp.current_time.replace(clock.frame_time() - imp.start_time.get());
                    imp.darea.queue_draw();
                }))
            );
            anim.connect_done(clone!(@weak obj => move |_| {
                let imp = obj.imp();

                imp.current_time.replace(i64::MAX);
                imp.darea.queue_draw();
            }));
            anim.set_follow_enable_animations_setting(false);
            self.animation.replace(Some(anim));

            self.darea.set_draw_func(clone!(@weak obj => move |_, cr, w, h| {
                obj.imp().draw_graph(cr, w, h);
            }));
            self.darea.connect_scale_factor_notify(clone!(@weak obj => move |_| {
                obj.imp().darea.queue_draw();
            }));

            let style_manager = adw::StyleManager::default();
            style_manager.connect_dark_notify(clone!(@weak obj => move |_| {
                obj.imp().darea.queue_draw();
            }));
            style_manager.connect_high_contrast_notify(clone!(@weak obj => move |_| {
                obj.imp().darea.queue_draw();
            }));
        }

        fn dispose(&self) {
            self.dispose_template();
        }
    }

    impl WidgetImpl for ElasticGraphView {
        fn unmap(&self) {
            self.parent_unmap();

            self.prepare_graph();
        }
    }

    impl BinImpl for ElasticGraphView {}

    impl ElasticGraphView {
        fn prepare_graph(&self) {
            let obj = self.obj();

            if let Some(anim) = self.animation.borrow().as_ref() {
                anim.reset ();

                let mut points = Vec::new();

                self.min.replace(f64::min(START_VALUE, END_VALUE));
                self.max.replace(f64::max(START_VALUE, END_VALUE));
                self.start_time.replace(0);
                self.current_time.replace(0);
                self.last_index.replace(0);

                if let Some(spring) = obj.spring() {
                    spring.apply (anim);
                }

                let estimated = anim.estimated_duration();

                if estimated == u32::MAX {
                    self.duration.replace(-1);

                    self.label_box.set_opacity(0.0);
                } else {
                    self.duration.replace((estimated * 1000) as i64);
                    self.duration_label.set_label(&i18n_f("Duration: {} ms", &[
                        format!("{:.0}", self.duration.get() as f64 / 1000.0).as_str()
                    ]));

                    // Extrapolate the curve for a second before and after the animation
                    // to ensure the curve is smooth at the ends.
                    let initial_velocity = anim.calculate_velocity(0);
                    let final_velocity = anim.calculate_velocity(estimated);

                    points.push(GraphPoint {
                        time: -1000000,
                        value: START_VALUE - initial_velocity,
                    });

                    for i in 0..N_POINTS {
                        let t = (i as f64 * estimated as f64 / N_POINTS as f64).round() as u32;
                        let value = anim.calculate_value(t);
                        let time = (t * 1000) as i64;

                        let point = GraphPoint { time, value };
                        points.push(point);

                        if value < self.min.get() {
                            self.min.replace(value);
                        }

                        if value > self.max.get() {
                            self.max.replace(value);
                        }
                    }

                    points.push(GraphPoint {
                        time: ((estimated + 1000) * 1000) as i64,
                        value: END_VALUE + final_velocity
                    });

                    self.label_box.set_opacity(1.0);

                }

                self.points.replace(points);

                self.min_label.set_label(&i18n_f("Min: {}", &[
                    format!("{:.2}", self.min.get()).as_str()
                ]));
                self.max_label.set_label(&i18n_f("Max: {}", &[
                    format!("{:.2}", self.max.get()).as_str()
                ]));

                self.darea.queue_draw();
            }
        }

        fn set_color_from_fg(&self, cr: &cairo::Context, alpha_multiplier: f64) {
            let rgba = self.darea.color();

            cr.set_source_rgba(
                rgba.red() as f64,
                rgba.green() as f64,
                rgba.blue() as f64,
                rgba.alpha() as f64 * alpha_multiplier
            );
        }

        fn set_color_from_string(&self, cr: &cairo::Context, color: &str, alpha_multiplier: f64) {
            let rgba = gdk::RGBA::parse(color).unwrap();

            cr.set_source_rgba(
                rgba.red() as f64,
                rgba.green() as f64,
                rgba.blue() as f64,
                rgba.alpha() as f64 * alpha_multiplier
            );
        }

        fn inverse_lerp(a: f64, b: f64, t: f64) -> f64 {
            (t - a) / (b - a)
        }

        fn transform_y (&self, height: f64, y: f64) -> f64 {
            let bottom_padding = self.label_box.height() as f64;
            let height = height - bottom_padding;

            let min = self.min.get();
            let max = self.max.get();

            if min == max {
                return height / 2.0;
            }

            let start = height - (height - TOP_PADDING) * Self::inverse_lerp(
                min, max, START_VALUE
            );
            let end = height - (height - TOP_PADDING) * Self::inverse_lerp(
                min, max, END_VALUE
            );

            // Round to physical pixels so we get better precision on hidpi
            let scale_factor = self.obj().scale_factor() as f64;
            let start = (start * scale_factor).round() / scale_factor;
            let end = (end * scale_factor).round() / scale_factor;

            adw::lerp(start, end, y)
        }

        fn transform_x(&self, width: f64, x: f64) -> f64 {
            x * width / self.duration.get() as f64
        }

        fn draw_graph(&self, cr: &cairo::Context, width: i32, height: i32) {
            let style_manager = adw::StyleManager::default();
            let dark = style_manager.is_dark();
            let hc = style_manager.is_high_contrast();

            let w = width as f64;
            let h = height as f64;
            let y1 = self.transform_y(h, START_VALUE);
            let y2 = self.transform_y(h, END_VALUE);

            let points = self.points.borrow();
            let len = points.len() as i32;
            if len == 0 {
                return;
            }

            cr.set_line_width(1.0);
            self.set_color_from_fg(cr, match hc {
                true => 0.5,
                false => 0.15,
            });

            cr.save().unwrap();
            cr.translate(0.0, 0.5);

            cr.save().unwrap();
            cr.set_dash(&[4.0, 2.0], 0.0);
            cr.move_to(0.0, y1);
            cr.line_to(w, y1);
            cr.move_to(0.0, y2);
            cr.line_to(w, y2);
            cr.stroke().unwrap();
            cr.restore().unwrap();

            self.set_color_from_fg(cr, match hc {
                true => 0.65,
                false => 0.25,
            });

            let last_index = self.last_index.get();
            for i in last_index..len {
                let x = self.transform_x(w, points[i as usize].time as f64);
                let y = self.transform_y(h, points[i as usize].value);

                if i == last_index {
                    cr.move_to(x, y);
                }

                cr.line_to(x, y);
            }

            cr.stroke().unwrap();
            cr.restore().unwrap();

            if self.current_time.get() == 0 {
                return;
            }

            cr.new_path();

            let mut last_x = 0.0;
            for i in 0..len {
                if points[i as usize].time > self.current_time.get() {
                    self.last_index.replace(i - 1);
                    break;
                }

                let x = self.transform_x(w, points[i as usize].time as f64);
                let y = self.transform_y(h, points[i as usize].value);

                last_x = x;

                cr.line_to(x, y);
            }

            let path = cr.copy_path().unwrap();

            if dark {
                self.set_color_from_string(cr, YELLOW_5, 0.25);
            } else {
                self.set_color_from_string(cr, YELLOW_1, 0.5);
            }

            cr.line_to(last_x, h);
            cr.line_to(self.transform_x(w, points[0].time as f64), h);
            cr.line_to(self.transform_x(w, points[0].time as f64), self.transform_y(h, points[0].value));
            cr.close_path();
            cr.fill().unwrap();

            cr.append_path(&path);

            cr.set_line_width(2.0);
            if dark {
                self.set_color_from_string(cr, YELLOW_1, 1.0);
            } else {
                self.set_color_from_string(cr, YELLOW_5, 1.0);
            }
            cr.stroke().unwrap();
        }
    }
}

glib::wrapper! {
    pub struct ElasticGraphView(ObjectSubclass<imp::ElasticGraphView>)
        @extends gtk::Widget, adw::Bin;
}

impl ElasticGraphView {
    pub fn new() -> Self {
        glib::Object::builder().build()
    }

    pub fn run_animation(&self) {
        let imp = self.imp();
        let clock = self.frame_clock().unwrap();

        imp.start_time.replace(clock.frame_time());

        if let Some(anim) = imp.animation.borrow().as_ref() {
            anim.play ();
        }
    }
}
