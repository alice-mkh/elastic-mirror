// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/basic-view.ui")]
public class SpringEditor.BasicView : Adw.Bin {
    public double damping { get; set; }
    public double mass { get; set; }
    public double stiffness { get; set; }
    public double epsilon { get; set; }
    public double velocity { get; set; }

    [GtkChild]
    private unowned Gtk.ToggleButton info_btn;
    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned TransformsView transforms_view;
    [GtkChild]
    private unowned GraphView graph_view;

    static construct {
        typeof (AdjustmentRow).ensure ();
    }

    [GtkCallback]
    private void run_cb () {
        if (info_btn.active)
            graph_view.run_animation ();
        else
            transforms_view.run_animation ();
    }

    [GtkCallback]
    private void active_changed_cb () {
        stack.visible_child_name = info_btn.active ? "info" : "basic";
    }
}
