[GtkTemplate (ui = "/org/example/App/view-basic.ui")]
public class SpringAnimation.ViewBasic : Bin {
    [GtkChild]
    private Gtk.Adjustment velocity;

    public double damping { get; set; }
    public double mass { get; set; }
    public double stiffness { get; set; }
    public double precision { get; set; }
    public bool allow_overdamping { get; set; }

    public Gsk.Transform htranslate { get; set; }
    public Gsk.Transform vtranslate { get; set; }
    public Gsk.Transform scale { get; set; }
    public Gsk.Transform rotate { get; set; }

    private double _anim_value;
    public double anim_value {
        get { return _anim_value; }
        set {
            _anim_value = value;

            float t = (float) lerp (-48, 48, value);
            float s = float.max (0, (float) lerp (1, 3, value));
            float r = (float) lerp (0, 90, value);

            htranslate = new Gsk.Transform ().translate ({ 0, t });
            vtranslate = new Gsk.Transform ().translate ({ t, 0 });
            scale = new Gsk.Transform ().scale (s, s);
            rotate = new Gsk.Transform ().rotate (r);
        }
    }

    private SpringAnimation? animation;
    private bool go_back;

    construct {
        anim_value = 0;
    }

    [GtkCallback]
    private void run_cb () {
        if (animation != null) {
            var value = anim_value;
            animation.stop ();
            anim_value = value;
        }

        animation = new SpringAnimation (
            this,
            anim_value,
            go_back ? 0 : 1,
            velocity.value,
            damping,
            mass,
            stiffness,
            allow_overdamping,
            precision
        );
        animation.bind_property ("value", this, "anim-value", BindingFlags.DEFAULT);
        animation.done.connect (() => {
            animation = null;
        });

        animation.start ();

        go_back = !go_back;
    }

    [GtkCallback]
    public void reset () {
        if (animation != null)
            animation.stop ();
    }
}
