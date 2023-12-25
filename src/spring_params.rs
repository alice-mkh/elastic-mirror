// This file is part of Elastic. License: GPL-3.0+.

use adw::prelude::*;
use adw::subclass::prelude::*;
use adw::{glib, gio};

use glib::Properties;
use glib::subclass::Signal;
use std::cell::{Cell, RefCell};
use once_cell::sync::Lazy;
use std::marker::PhantomData;

const DEFAULT_DAMPING: f64 = 10.0;
const DEFAULT_MASS: f64 = 1.0;
const DEFAULT_STIFFNESS: f64 = 100.0;
const DEFAULT_EPSILON: f64 = 0.001;
const DEFAULT_VELOCITY: f64 = 0.0;

mod imp {
    use super::*;

    #[derive(Debug, Default, Properties)]
    #[properties(wrapper_type = super::ElasticSpringParams)]
    pub struct ElasticSpringParams {
        #[property(get, set = Self::set_damping, default = DEFAULT_DAMPING)]
        #[property(name = "damping-ratio", get = Self::get_damping_ratio, set = Self::set_damping_ratio)]
        damping: Cell<f64>,
        #[property(get, set = Self::set_mass, default = DEFAULT_MASS)]
        mass: Cell<f64>,
        #[property(get, set = Self::set_stiffness, default = DEFAULT_STIFFNESS)]
        stiffness: Cell<f64>,
        #[property(get, set = Self::set_epsilon, default = DEFAULT_EPSILON)]
        epsilon: Cell<f64>,
        #[property(get, set = Self::set_velocity, default = DEFAULT_VELOCITY)]
        velocity: Cell<f64>,
        #[property(get = Self::get_is_modified)]
        is_modified: PhantomData<bool>,

        settings: RefCell<Option<gio::Settings>>,
    }

    #[glib::object_subclass]
    impl ObjectSubclass for ElasticSpringParams {
        const NAME: &'static str = "ElasticSpringParams";
        type Type = super::ElasticSpringParams;
        type ParentType = glib::Object;
    }

    #[glib::derived_properties]
    impl ObjectImpl for ElasticSpringParams {
        fn signals() -> &'static [Signal] {
            static SIGNALS: Lazy<Vec<Signal>> = Lazy::new(|| {
                vec![Signal::builder("changed")
                    .build()]
            });
            SIGNALS.as_ref()
        }

        fn constructed(&self) {
            self.parent_constructed();

            self.settings.replace(Some(gio::Settings::new("app.drey.Elastic")));
            self.damping.replace(DEFAULT_DAMPING);
            self.mass.replace(DEFAULT_MASS);
            self.stiffness.replace(DEFAULT_STIFFNESS);
            self.epsilon.replace(DEFAULT_EPSILON);
            self.velocity.replace(DEFAULT_VELOCITY);
        }
    }

    impl ElasticSpringParams {
        fn set_damping(&self, value: f64) {
            let obj = self.obj();

            if obj.damping() == value {
                return;
            }

            let was_modified = obj.is_modified();

            self.damping.replace(value);

            obj.notify_damping_ratio();

            if was_modified != obj.is_modified() {
                obj.notify_is_modified();
            }

            obj.emit_by_name::<()>("changed", &[]);
        }

        fn get_damping_ratio(&self) -> f64 {
            let obj = self.obj();
            obj.damping_ratio_for_damping(obj.damping())
        }

        fn set_damping_ratio(&self, value: f64) {
            let obj = self.obj();

            if obj.damping_ratio() == value {
                return;
            }

            obj.set_damping(obj.damping_for_damping_ratio (value));
        }

        fn set_mass(&self, value: f64) {
            let obj = self.obj();
            let old_damping_ratio = obj.damping_ratio();
            let was_modified = obj.is_modified();

            self.mass.replace(value);

            obj.notify_damping_ratio();

            if self.settings.borrow().clone().unwrap().boolean ("use-damping") {
                obj.notify_damping_ratio();
            } else {
                obj.set_damping(obj.damping_for_damping_ratio (old_damping_ratio));
            }

            if was_modified != obj.is_modified() {
                obj.notify_is_modified();
            }

            obj.emit_by_name::<()>("changed", &[]);
        }

        fn set_stiffness(&self, value: f64) {
            let obj = self.obj();
            let old_damping_ratio = obj.damping_ratio();
            let was_modified = obj.is_modified();

            self.stiffness.replace(value);

            obj.notify_damping_ratio();

            if self.settings.borrow().clone().unwrap().boolean ("use-damping") {
                obj.notify_damping_ratio();
            } else {
                obj.set_damping(obj.damping_for_damping_ratio (old_damping_ratio));
            }

            if was_modified != obj.is_modified() {
                obj.notify_is_modified();
            }

            obj.emit_by_name::<()>("changed", &[]);
        }

        fn set_epsilon(&self, value: f64) {
            let obj = self.obj();
            let was_modified = obj.is_modified();

            self.epsilon.replace(value);

            if was_modified != obj.is_modified() {
                obj.notify_is_modified();
            }

            obj.emit_by_name::<()>("changed", &[]);
        }

        fn set_velocity(&self, value: f64) {
            let obj = self.obj();
            let was_modified = obj.is_modified();

            self.velocity.replace(value);

            if was_modified != obj.is_modified() {
                obj.notify_is_modified();
            }

            obj.emit_by_name::<()>("changed", &[]);
        }

        fn get_is_modified(&self) -> bool {
            let obj = self.obj();

            obj.damping() != DEFAULT_DAMPING ||
            obj.mass() != DEFAULT_MASS ||
            obj.stiffness() != DEFAULT_STIFFNESS ||
            obj.epsilon() != DEFAULT_EPSILON ||
            obj.velocity() != DEFAULT_VELOCITY
        }
    }
}

glib::wrapper! {
    pub struct ElasticSpringParams(ObjectSubclass<imp::ElasticSpringParams>);
}

impl ElasticSpringParams {
    pub fn new() -> Self {
        glib::Object::builder().build()
    }

    pub fn reset_to_defaults(&self) {
        self.set_mass(DEFAULT_MASS);
        self.set_stiffness(DEFAULT_STIFFNESS);
        self.set_damping(DEFAULT_DAMPING);
        self.set_epsilon(DEFAULT_EPSILON);
        self.set_velocity(DEFAULT_VELOCITY);
    }

    pub fn apply(&self, animation: &adw::SpringAnimation) {
        animation.set_spring_params(&adw::SpringParams::new_full (
            self.damping(), self.mass(), self.stiffness()
        ));
        animation.set_initial_velocity(self.velocity());
        animation.set_epsilon(self.epsilon());
    }

    pub fn is_epsilon_modified(&self) -> bool {
        self.epsilon() != DEFAULT_EPSILON
    }

    pub fn is_velocity_modified(&self) -> bool {
        self.velocity() != DEFAULT_VELOCITY
    }

    pub fn damping_ratio_for_damping(&self, damping: f64) -> f64 {
        let critical_damping = 2.0 * (self.mass() * self.stiffness()).sqrt ();

        damping / critical_damping
    }

    pub fn damping_for_damping_ratio(&self, damping_ratio: f64) -> f64 {
        let critical_damping = 2.0 * (self.mass() * self.stiffness()).sqrt ();

        damping_ratio * critical_damping
    }
}
