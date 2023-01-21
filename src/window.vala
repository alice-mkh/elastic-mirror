// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/window.ui")]
public class SpringEditor.Window : Gtk.ApplicationWindow {
    [GtkChild]
    private unowned BasicView basic_view;
    [GtkChild]
    private unowned InteractiveView interactive_view;
    [GtkChild]
    private unowned PropertiesView properties_view;
    [GtkChild]
    private unowned Adw.ToastOverlay toast_overlay;

    public bool use_damping { get; set; }

    public double damping { get; set; }
    public double damping_ratio { get; set; }
    public double mass { get; set; }
    public double stiffness { get; set; }
    public double epsilon { get; set; }
    public double velocity { get; set; }

    private Settings settings;

    public Window (Gtk.Application app) {
        Object (application: app);
    }

    static construct {
        typeof (BasicView).ensure ();
        typeof (ExportView).ensure ();
        typeof (InteractiveView).ensure ();
        typeof (PropertiesView).ensure ();

        install_action ("editor.reset", null, widget => {
            ((Window) widget).reset ();
        });
    }

    construct {
        settings = new Settings ("org.gnome.design.SpringEditor");

        settings.bind ("use-damping", this, "use-damping", GET);

        notify["damping"].connect (values_changed);
        notify["damping-ratio"].connect (values_changed);
        notify["mass"].connect (values_changed);
        notify["stiffness"].connect (values_changed);
        notify["epsilon"].connect (values_changed);
        notify["velocity"].connect (values_changed);

        reset ();
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        base.snapshot (snapshot);

        interactive_view.snapshot_toplevel (this, snapshot);
    }

    private void values_changed () {
        properties_view.sync_damping ();

        action_set_enabled ("editor.reset",
                            damping != Utils.DEFAULT_DAMPING ||
                            mass != Utils.DEFAULT_MASS ||
                            stiffness != Utils.DEFAULT_STIFFNESS ||
                            epsilon != Utils.DEFAULT_EPSILON ||
                            velocity != Utils.DEFAULT_VELOCITY);

        basic_view.values_changed ();
        interactive_view.values_changed ();
    }

    private void reset () {
        properties_view.reset ();

        velocity = Utils.DEFAULT_VELOCITY;
    }

    public void show_copy_toast () {
        var toast = new Adw.Toast (_("Copied to clipboard"));

        toast_overlay.add_toast (toast);
    }
}
