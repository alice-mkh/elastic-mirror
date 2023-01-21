// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/properties-view.ui")]
public class SpringEditor.PropertiesView : Adw.Bin {
    private const double MIN_DAMPING_RATIO = 0.01;
    private const double MAX_DAMPING_RATIO = 1.5;

    public bool use_damping { get; set; }

    public double damping { get; set; }
    public double damping_ratio { get; set; }
    public double mass { get; set; }
    public double stiffness { get; set; }
    public double epsilon { get; set; }

    public double lower_damping { get; set; }
    public double upper_damping { get; set; }
    public double default_damping { get; set; }

    private Settings settings;

    static construct {
        typeof (AdjustmentRow).ensure ();
    }

    construct {
        settings = new Settings ("org.gnome.design.SpringEditor");

        settings.bind ("use-damping", this, "use-damping", GET);

        notify["damping"].connect (sync_damping);
        notify["damping-ratio"].connect (sync_damping);
        notify["mass"].connect (sync_damping);
        notify["stiffness"].connect (sync_damping);
    }

    public void reset () {
        damping = Utils.DEFAULT_DAMPING;
        damping_ratio = Utils.damping_to_damping_ratio (Utils.DEFAULT_DAMPING,
                                                        Utils.DEFAULT_MASS,
                                                        Utils.DEFAULT_STIFFNESS);
        mass = Utils.DEFAULT_MASS;
        stiffness = Utils.DEFAULT_STIFFNESS;
        epsilon = Utils.DEFAULT_EPSILON;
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
}
