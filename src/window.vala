[GtkTemplate (ui = "/org/example/App/window.ui")]
public class SpringAnimation.Window : Hdy.ApplicationWindow {
    public class Preset : Object {
        public string name { get; set; }
        public double damping { get; set; }
        public double mass { get; set; }
        public double stiffness { get; set; }

        public Preset (double damping, double mass, double stiffness, string name) {
            Object (name: name, damping: damping, mass: mass, stiffness: stiffness);
        }
    }

    [GtkChild]
    private ViewBasic basic_view;
    [GtkChild]
    private ViewInteractive interactive_view;

    [GtkChild]
    private ListStore presets;
    [GtkChild]
    private Hdy.ComboRow presets_row;

    [GtkChild]
    private Gtk.Adjustment damping;
    [GtkChild]
    private Gtk.Adjustment mass;
    [GtkChild]
    private Gtk.Adjustment stiffness;

    public Window (Gtk.Application app) {
        Object (application: app);
    }

    static construct {
        typeof (Preset).ensure ();
    }

    construct {
        presets.append (new Preset (10, 1, 100, "Default (Core Animation)"));
        presets.append (new Preset (26, 1, 170, "Default (react-spring)"));
        presets.append (new Preset (14, 1, 120, "Gentle"));
        presets.append (new Preset (12, 1, 180, "Wobbly"));
        presets.append (new Preset (20, 1, 210, "Stiff"));
        presets.append (new Preset (60, 1, 280, "Slow"));
        presets.append (new Preset (120, 1, 280, "Molasses"));
    }

    [GtkCallback]
    private bool can_allow_overdamping (double damping, double mass, double stiffness) {
        return (damping /(2 * mass) > Math.sqrt (stiffness / mass));
    }

    [GtkCallback]
    private void reset () {
        basic_view.reset ();
        interactive_view.reset ();
    }

    [GtkCallback]
    private void reset2 (Object s, ParamSpec spec) {
        basic_view.reset ();
        interactive_view.reset ();
    }

    [GtkCallback]
    private void preset_cb () {
        var preset = presets_row.selected_item as Preset;

        damping.value = preset.damping;
        mass.value = preset.mass;
        stiffness.value = preset.stiffness;
    }
}
