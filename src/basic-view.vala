// This file is part of Elastic. License: GPL-3.0+.

[GtkTemplate (ui = "/app/drey/Elastic/basic-view.ui")]
public class Elastic.BasicView : Adw.Bin {
    public SpringParams spring { get; set; }
    public bool showing_graph { get; set; }

    private bool _compact;
    public bool compact {
        get { return _compact; }
        set {
            if (compact == value)
                return;

            _compact = value;

            if (compact) {
                bottom_box.orientation = VERTICAL;
                bottom_box.margin_end = 0;
                bottom_separator.visible = true;
                button_box.margin_top = 12;
                button_box.margin_bottom = 12;
            } else {
                bottom_box.orientation = HORIZONTAL;
                bottom_box.margin_end = 18;
                bottom_separator.visible = false;
                button_box.margin_top = 0;
                button_box.margin_bottom = 0;
            }
        }
    }

    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned TransformsView transforms_view;
    [GtkChild]
    private unowned GraphView graph_view;
    [GtkChild]
    private unowned Gtk.Box bottom_box;
    [GtkChild]
    private unowned Gtk.Separator bottom_separator;
    [GtkChild]
    private unowned Gtk.Box button_box;
    [GtkChild]
    private unowned PropertyRow velocity_row;

    private BindingGroup spring_bindings;

    static construct {
        install_property_action ("editor.toggle-graph", "showing-graph");
        install_action ("editor.run-animation", null, widget => {
            var self = widget as BasicView;

            if (self.showing_graph)
                self.graph_view.run_animation ();
            else
                self.transforms_view.run_animation ();
        });

        set_css_name ("basic-view");
    }

    construct {
        spring_bindings = new BindingGroup ();

        spring_bindings.bind (
            "velocity", velocity_row,
            "value", SYNC_CREATE | BIDIRECTIONAL
        );

        bind_property ("spring", spring_bindings, "source", DEFAULT);

        notify["showing-graph"].connect (() => {
            if (showing_graph)
                stack.visible_child = graph_view;
            else
                stack.visible_child = transforms_view;
        });
    }
}
