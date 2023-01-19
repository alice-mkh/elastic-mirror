// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/window.ui")]
public class SpringEditor.Window : Gtk.ApplicationWindow {
    public class Preset : Object {
        public string name { get; set; }
        public double damping { get; set; }
        public double mass { get; set; }
        public double stiffness { get; set; }
        public double precision { get; set; }

        public Preset (double damping, double mass, double stiffness, double precision, string name) {
            Object (name: name, damping: damping, mass: mass, precision: precision, stiffness: stiffness);
        }
    }

    [GtkChild]
    private unowned ViewBasic basic_view;
    [GtkChild]
    private unowned ViewInteractive interactive_view;

    [GtkChild]
    private unowned ListStore presets;
    [GtkChild]
    private unowned Adw.ComboRow presets_row;

    public double damping { get; set; }
    public double mass { get; set; }
    public double stiffness { get; set; }
    public double precision { get; set; }

    public Window (Gtk.Application app) {
        Object (application: app);
    }

    static construct {
        typeof (Preset).ensure ();
        typeof (ViewBasic).ensure ();
        typeof (ViewInteractive).ensure ();
        typeof (AdjustmentRow).ensure ();
    }

    construct {
        presets.append (new Preset (10,  1, 100, 0.001, "Default (Core Animation)"));
        presets.append (new Preset (26,  1, 170, 0.001, "Default (react-spring)"));
        presets.append (new Preset (14,  1, 120, 0.001, "Gentle"));
        presets.append (new Preset (12,  1, 180, 0.001, "Wobbly"));
        presets.append (new Preset (20,  1, 210, 0.001, "Stiff"));
        presets.append (new Preset (60,  1, 280, 0.001, "Slow"));
        presets.append (new Preset (120, 1, 280, 0.001, "Molasses"));

        preset_cb ();
    }

    [GtkCallback]
    private void reset () {
        basic_view.reset ();
        interactive_view.reset ();
    }

    private void apply_preset (Preset preset) {
        damping = preset.damping;
        mass = preset.mass;
        stiffness = preset.stiffness;
        precision = preset.precision;
    }

    [GtkCallback]
    private void preset_cb () {
        apply_preset (presets_row.selected_item as Preset);
    }
}
