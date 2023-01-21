// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/basic-view.ui")]
public class SpringEditor.BasicView : Adw.Bin {
    public double damping { get; set; }
    public double mass { get; set; }
    public double stiffness { get; set; }
    public double epsilon { get; set; }
    public double velocity { get; set; }

    private bool _showing_graph;
    public bool showing_graph {
        get { return _showing_graph; }
        set {
            if (showing_graph == value)
                return;

            _showing_graph = value;

            if (showing_graph)
                stack.visible_child = graph_view;
            else
                stack.visible_child = transforms_view;
        }
    }

    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned TransformsView transforms_view;
    [GtkChild]
    private unowned GraphView graph_view;

    static construct {
        typeof (AdjustmentRow).ensure ();

        install_property_action ("editor.toggle-graph", "showing-graph");
        install_action ("editor.run-animation", null, widget => {
            ((BasicView) widget).run_animation ();
        });
    }

    private void run_animation () {
        if (showing_graph)
            graph_view.run_animation ();
        else
            transforms_view.run_animation ();
    }
}
