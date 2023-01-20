// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/window.ui")]
public class SpringEditor.Window : Gtk.ApplicationWindow {
    private const double MIN_DAMPING_RATIO = 0.01;
    private const double MAX_DAMPING_RATIO = 1.5;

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

    public bool use_damping { get; set; }

    public double damping { get; set; }
    public double damping_ratio { get; set; }
    public double mass { get; set; }
    public double stiffness { get; set; }
    public double precision { get; set; }

    public double lower_damping { get; set; }
    public double upper_damping { get; set; }
    public double default_damping { get; set; }

    private Settings settings;

    public Window (Gtk.Application app) {
        Object (application: app);
    }

    static construct {
        typeof (AdjustmentRow).ensure ();
        typeof (ExportView).ensure ();
        typeof (Preset).ensure ();
        typeof (ViewBasic).ensure ();
        typeof (ViewInteractive).ensure ();
    }

    construct {
        settings = new Settings ("org.gnome.design.SpringEditor");

        settings.bind ("use-damping", this, "use-damping", GET);

        presets.append (new Preset (10,  1, 100, 0.001, "Default (Core Animation)"));
        presets.append (new Preset (26,  1, 170, 0.001, "Default (react-spring)"));
        presets.append (new Preset (14,  1, 120, 0.001, "Gentle"));
        presets.append (new Preset (12,  1, 180, 0.001, "Wobbly"));
        presets.append (new Preset (20,  1, 210, 0.001, "Stiff"));
        presets.append (new Preset (60,  1, 280, 0.001, "Slow"));
        presets.append (new Preset (120, 1, 280, 0.001, "Molasses"));

        preset_cb ();

        notify["damping"].connect (reset);
        notify["damping-ratio"].connect (reset);
        notify["mass"].connect (reset);
        notify["stiffness"].connect (reset);
        notify["precision"].connect (reset);
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        base.snapshot (snapshot);

        interactive_view.snapshot_toplevel (this, snapshot);
    }

    [GtkCallback]
    private void reset () {
        sync_damping ();

        basic_view.reset ();
        interactive_view.reset ();
    }

    private void apply_preset (Preset preset) {
        damping = preset.damping;
        damping_ratio = damping_to_damping_ratio (preset.damping, preset.mass, preset.stiffness);
        mass = preset.mass;
        stiffness = preset.stiffness;
        precision = preset.precision;
    }

    [GtkCallback]
    private void preset_cb () {
        apply_preset (presets_row.selected_item as Preset);
    }

    private void sync_damping () {
        lower_damping = damping_ratio_to_damping (MIN_DAMPING_RATIO, mass, stiffness);
        upper_damping = damping_ratio_to_damping (MAX_DAMPING_RATIO, mass, stiffness);
        default_damping = damping_ratio_to_damping (1.0, mass, stiffness);

        if (use_damping) {
            damping = damping.clamp (lower_damping, upper_damping);
            damping_ratio = damping_to_damping_ratio (damping, mass, stiffness);
        } else {
            damping_ratio = damping_ratio.clamp (MIN_DAMPING_RATIO, MAX_DAMPING_RATIO);
            damping = damping_ratio_to_damping (damping_ratio, mass, stiffness);
        }
    }

    private double damping_to_damping_ratio (double damping, double mass, double stiffness) {
        double critical_damping = 2 * Math.sqrt (mass * stiffness);

        return damping / critical_damping;
    }

    private double damping_ratio_to_damping (double damping_ratio, double mass, double stiffness) {
        double critical_damping = 2 * Math.sqrt (mass * stiffness);

        return damping_ratio * critical_damping;
    }
}
