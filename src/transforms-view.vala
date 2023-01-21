// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/transforms-view.ui")]
public class SpringEditor.TransformsView : Adw.Bin {
    public double damping { get; set; default = Utils.DEFAULT_DAMPING; }
    public double mass { get; set; default = Utils.DEFAULT_MASS; }
    public double stiffness { get; set; default = Utils.DEFAULT_STIFFNESS; }
    public double epsilon { get; set; default = Utils.DEFAULT_EPSILON; }
    public double velocity { get; set; default = Utils.DEFAULT_VELOCITY; }

    [GtkChild]
    private unowned TransformBin scale_bin;
    [GtkChild]
    private unowned TransformBin htranslate_bin;
    [GtkChild]
    private unowned TransformBin rotate_bin;
    [GtkChild]
    private unowned TransformBin vtranslate_bin;

    private Adw.SpringAnimation animation;
    private bool invert;

    construct {
        animation = new Adw.SpringAnimation (
            this, 0, 1,
            new Adw.SpringParams.full (damping, mass, stiffness),
            new Adw.CallbackAnimationTarget (set_value)
        );

        animation.follow_enable_animations_setting = false;

        notify["damping"].connect (values_changed);
        notify["mass"].connect (values_changed);
        notify["stiffness"].connect (values_changed);
        notify["epsilon"].connect (values_changed);
        notify["velocity"].connect (values_changed);

        set_value (0);
        values_changed ();
    }

    public void run_animation () {
        animation.value_from = animation.value;
        animation.value_to = invert ? 0 : 1;
        animation.spring_params = new Adw.SpringParams.full (damping, mass, stiffness);
        animation.initial_velocity = velocity;
        animation.epsilon = epsilon;

        animation.play ();

        invert = !invert;
    }

    private void set_value (double value) {
        float x = (float) Adw.lerp (-30, 30, value);
        float y = (float) Adw.lerp (30, -30, value);
        float s = float.max (0, (float) Adw.lerp (3, 1, value));
        float r = (float) Adw.lerp (0, 90, value);

        htranslate_bin.transform = new Gsk.Transform ().translate ({ x, 0 });
        vtranslate_bin.transform = new Gsk.Transform ().translate ({ 0, y });
        scale_bin.transform = new Gsk.Transform ().scale (s, s);
        rotate_bin.transform = new Gsk.Transform ().rotate (r);
    }

    private void values_changed () {
        animation.value_from = invert ? 1 : 0;

        animation.reset ();
    }

    protected override void unmap () {
        base.unmap ();

        values_changed ();
    }
}
