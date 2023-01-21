// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/properties-view.ui")]
public class SpringEditor.PropertiesView : Adw.Bin {
    private const double MIN_DAMPING_RATIO = 0.01;
    private const double MAX_DAMPING_RATIO = 1.5;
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

    [GtkChild]
    private unowned AdjustmentRow damping_row;
    [GtkChild]
    private unowned Gtk.Adjustment damping_adj;
    [GtkChild]
    private unowned Gtk.Adjustment damping_ratio_adj;
    [GtkChild]
    private unowned Gtk.Adjustment mass_adj;
    [GtkChild]
    private unowned Gtk.Adjustment stiffness_adj;
    [GtkChild]
    private unowned Gtk.Adjustment epsilon_adj;

    private BindingGroup spring_bindings;

    private Settings settings;

    construct {
        settings = new Settings ("org.gnome.design.SpringEditor");

        settings.bind ("use-damping", this, "use-damping", GET);

        spring_bindings = new BindingGroup ();
        spring_bindings.bind ("damping",       damping_adj,       "value", SYNC_CREATE | BIDIRECTIONAL);
        spring_bindings.bind ("damping-ratio", damping_ratio_adj, "value", SYNC_CREATE | BIDIRECTIONAL);
        spring_bindings.bind ("mass",          mass_adj,          "value", SYNC_CREATE | BIDIRECTIONAL);
        spring_bindings.bind ("stiffness",     stiffness_adj,     "value", SYNC_CREATE | BIDIRECTIONAL);
        spring_bindings.bind ("epsilon",       epsilon_adj,       "value", SYNC_CREATE | BIDIRECTIONAL);

        bind_property ("spring", spring_bindings, "source", DEFAULT);
    }

    private void sync_damping () {
        damping_adj.lower = spring.damping_for_damping_ratio (MIN_DAMPING_RATIO);
        damping_adj.upper = spring.damping_for_damping_ratio (MAX_DAMPING_RATIO);
        damping_row.default = spring.damping_for_damping_ratio (CRIT_DAMPING_RATIO);

        damping_adj.value = damping_adj.value.clamp (damping_adj.lower, damping_adj.upper);
    }
}
