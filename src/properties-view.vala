// This file is part of Elastic. License: GPL-3.0+.

[GtkTemplate (ui = "/app/drey/Elastic/properties-view.ui")]
public class Elastic.PropertiesView : Gtk.Widget {
    private const double MIN_DAMPING_RATIO = 0.01;
    private const double MAX_DAMPING_RATIO = 1.5;
    private const double DEFAULT_DAMPING_RATIO = 0.5;
    private const double CRIT_DAMPING_RATIO = 1.0;

    private SpringParams _spring;
    public SpringParams spring {
        get { return _spring; }
        set {
            if (spring == value)
                return;

            if (spring != null)
                spring.notify["damping-ratio"].disconnect (sync_damping);

            _spring = value;

            if (spring != null)
                spring.notify["damping-ratio"].connect (sync_damping);

            sync_damping ();
        }
    }

    public bool use_damping { get; set; }

    private bool _compact;
    public bool compact {
        get { return _compact; }
        set {
            if (compact == value)
                return;

            _compact = value;

            var mass_child = layout_manager.get_layout_child (mass_row) as Gtk.GridLayoutChild;
            var stiffness_child = layout_manager.get_layout_child (stiffness_row) as Gtk.GridLayoutChild;
            var epsilon_child = layout_manager.get_layout_child (epsilon_row) as Gtk.GridLayoutChild;
            var clamp_child = layout_manager.get_layout_child (clamp_listbox) as Gtk.GridLayoutChild;

            if (compact) {
                mass_child.column = 0;
                epsilon_child.column = 0;

                mass_child.row = 1;
                stiffness_child.row = 2;
                epsilon_child.row = 3;
                clamp_child.row = 4;

                clamp_child.column_span = 1;

                stiffness_row.add_css_class ("end");
                damping_row.add_css_class ("end");
                damping_ratio_row.add_css_class ("end");
            } else {
                mass_child.column = 1;
                epsilon_child.column = 1;

                mass_child.row = 0;
                stiffness_child.row = 1;
                epsilon_child.row = 1;
                clamp_child.row = 2;

                clamp_child.column_span = 2;

                stiffness_row.remove_css_class ("end");
                damping_row.remove_css_class ("end");
                damping_ratio_row.remove_css_class ("end");
            }
        }
    }

    [GtkChild]
    private unowned PropertyRow damping_row;
    [GtkChild]
    private unowned PropertyRow damping_ratio_row;
    [GtkChild]
    private unowned PropertyRow mass_row;
    [GtkChild]
    private unowned PropertyRow stiffness_row;
    [GtkChild]
    private unowned PropertyRow epsilon_row;
    [GtkChild]
    private unowned Gtk.ListBox clamp_listbox;
    [GtkChild]
    private unowned Adw.SwitchRow clamp_row;

    private BindingGroup spring_bindings;

    private Settings settings;

    construct {
        settings = new Settings ("app.drey.Elastic");

        settings.bind ("use-damping", this, "use-damping", GET);

        spring_bindings = new BindingGroup ();

        spring_bindings.bind (
            "damping", damping_row,
            "value", SYNC_CREATE | BIDIRECTIONAL
        );
        spring_bindings.bind (
            "damping-ratio", damping_ratio_row,
            "value", SYNC_CREATE | BIDIRECTIONAL
        );
        spring_bindings.bind (
            "mass", mass_row,
             "value", SYNC_CREATE | BIDIRECTIONAL
         );
        spring_bindings.bind (
            "stiffness", stiffness_row,
            "value", SYNC_CREATE | BIDIRECTIONAL
        );
        spring_bindings.bind (
            "epsilon", epsilon_row,
            "value", SYNC_CREATE | BIDIRECTIONAL
        );
        spring_bindings.bind (
            "clamp", clamp_row,
            "active", SYNC_CREATE | BIDIRECTIONAL
        );

        bind_property ("spring", spring_bindings, "source", DEFAULT);
    }

    static construct {
        set_css_name ("properties-view");
    }

    protected override void dispose () {
        dispose_template (typeof (PropertiesView));

        base.dispose ();
    }

    private void sync_damping () {
        damping_row.lower = spring.damping_for_damping_ratio (MIN_DAMPING_RATIO);
        damping_row.upper = spring.damping_for_damping_ratio (MAX_DAMPING_RATIO);
        damping_row.mark = spring.damping_for_damping_ratio (DEFAULT_DAMPING_RATIO);
        damping_row.secondary_mark = spring.damping_for_damping_ratio (CRIT_DAMPING_RATIO);

        damping_row.value = damping_row.value.clamp (
            damping_row.lower, damping_row.upper
        );
    }
}
