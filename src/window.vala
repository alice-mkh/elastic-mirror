// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/window.ui")]
public class SpringEditor.Window : Gtk.ApplicationWindow {
    private const double MIN_DAMPING_RATIO = 0.01;
    private const double MAX_DAMPING_RATIO = 1.5;
    private const double DEFAULT_DAMPING = 10;
    private const double DEFAULT_MASS = 1;
    private const double DEFAULT_STIFFNESS = 100;
    private const double DEFAULT_PRECISION = 0.001;
    private const double DEFAULT_VELOCITY = 0;

    [GtkChild]
    private unowned ViewBasic basic_view;
    [GtkChild]
    private unowned ViewInteractive interactive_view;
    [GtkChild]
    private unowned Adw.ToastOverlay toast_overlay;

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
        typeof (ViewBasic).ensure ();
        typeof (ViewInteractive).ensure ();

        install_action ("editor.reset", null, widget => {
            ((Window) widget).reset_values ();
        });
    }

    construct {
        settings = new Settings ("org.gnome.design.SpringEditor");

        settings.bind ("use-damping", this, "use-damping", GET);

        notify["damping"].connect (reset);
        notify["damping-ratio"].connect (reset);
        notify["mass"].connect (reset);
        notify["stiffness"].connect (reset);
        notify["precision"].connect (reset);
        basic_view.notify["velocity"].connect (reset);

        reset_values ();
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        base.snapshot (snapshot);

        interactive_view.snapshot_toplevel (this, snapshot);
    }

    [GtkCallback]
    private void reset () {
        sync_damping ();

        action_set_enabled ("editor.reset",
                            damping != DEFAULT_DAMPING ||
                            mass != DEFAULT_MASS ||
                            stiffness != DEFAULT_STIFFNESS ||
                            precision != DEFAULT_PRECISION ||
                            basic_view.velocity != DEFAULT_VELOCITY);

        basic_view.reset ();
        interactive_view.reset ();
    }

    private void reset_values () {
        damping = DEFAULT_DAMPING;
        damping_ratio = Utils.damping_to_damping_ratio (DEFAULT_DAMPING, DEFAULT_MASS, DEFAULT_STIFFNESS);
        mass = DEFAULT_MASS;
        stiffness = DEFAULT_STIFFNESS;
        precision = DEFAULT_PRECISION;
        basic_view.velocity = DEFAULT_VELOCITY;
    }

    private void sync_damping () {
        lower_damping = Utils.damping_ratio_to_damping (MIN_DAMPING_RATIO, mass, stiffness);
        upper_damping = Utils.damping_ratio_to_damping (MAX_DAMPING_RATIO, mass, stiffness);
        default_damping = Utils.damping_ratio_to_damping (1.0, mass, stiffness);

        if (use_damping) {
            damping = damping.clamp (lower_damping, upper_damping);
            damping_ratio = Utils.damping_to_damping_ratio (damping, mass, stiffness);
        } else {
            damping_ratio = damping_ratio.clamp (MIN_DAMPING_RATIO, MAX_DAMPING_RATIO);
            damping = Utils.damping_ratio_to_damping (damping_ratio, mass, stiffness);
        }
    }

    public void show_copy_toast () {
        var toast = new Adw.Toast (_("Copied to clipboard"));

        toast_overlay.add_toast (toast);
    }
}
