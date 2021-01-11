[GtkTemplate (ui = "/org/example/App/view-basic.ui")]
public class SpringAnimation.ViewBasic : Bin {
    private const int TOP_PADDING = 24;

    [GtkChild]
    private Gtk.Adjustment velocity;
    [GtkChild]
    private Gtk.ToggleButton info_btn;
    [GtkChild]
    private Gtk.Stack stack;
    [GtkChild]
    private Gtk.DrawingArea darea;
    [GtkChild]
    private Gtk.Widget label_box;

    public double damping { get; set; }
    public double mass { get; set; }
    public double stiffness { get; set; }
    public double precision { get; set; }

    public Gsk.Transform htranslate { get; private set; }
    public Gsk.Transform vtranslate { get; private set; }
    public Gsk.Transform scale { get; private set; }
    public Gsk.Transform rotate { get; private set; }

    private struct PlotPoint {
        int64 time;
        double value;
    }

    private double _anim_value;
    public double anim_value {
        get { return _anim_value; }
        set {
            _anim_value = value;

            float x = (float) lerp (-30, 30, value);
            float y = (float) lerp (30, -30, value);
            float s = float.max (0, (float) lerp (3, 1, value));
            float r = (float) lerp (0, 90, value);

            htranslate = new Gsk.Transform ().translate ({ x, 0 });
            vtranslate = new Gsk.Transform ().translate ({ 0, y });
            scale = new Gsk.Transform ().scale (s, s);
            rotate = new Gsk.Transform ().rotate (r);
        }
    }

    private SpringAnimation? animation;
    private bool go_back;

    private double _plot_anim_value;
    public double plot_anim_value {
        get { return _plot_anim_value; }
        set {
            _plot_anim_value = value;

            if (points != null) {
                PlotPoint point = { get_frame_clock ().get_frame_time () - start_time, value };
                points += point;

                min = double.min (min, value);
                max = double.max (max, value);

                darea.queue_draw ();
            }
        }
    }

    private SpringAnimation? plot_animation;
    private PlotPoint[]? points;
    private int64 start_time;
    public int64 estimated_duration { get; private set; }
    public double min { get; private set; }
    public double max { get; private set; }

    construct {
        anim_value = 0;
        min = 0;
        max = 1;

        darea.set_draw_func (draw_cb);
    }

    private void run_plot () {
        if (plot_animation != null)
            plot_animation.stop ();

        points = {};

        start_time = get_frame_clock ().get_frame_time ();

        PlotPoint point = { 0, go_back ? 1 - anim_value : anim_value };
        points += point;

        min = double.min (0, points[0].value);
        max = double.max (1, points[0].value);

        plot_animation = new SpringAnimation (
            this,
            0, 1,
            velocity.value,
            damping,
            mass,
            stiffness,
            precision
        );
        plot_animation.bind_property ("value", this, "plot-anim-value", BindingFlags.DEFAULT);
        plot_animation.done.connect (() => {
            plot_animation = null;
        });

        estimated_duration = (int64) (plot_animation.estimated_duration * 1000000);
        plot_animation.start ();

        label_box.opacity = 1;
    }

    private void run_basic () {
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
    private void run_cb () {
        if (info_btn.active)
            run_plot ();
        else
            run_basic ();
    }

    [GtkCallback]
    public void reset () {
        if (animation != null)
            animation.stop ();
        if (plot_animation != null)
            plot_animation.stop ();

        points = null;
        min = 0;
        max = 1;

        label_box.opacity = 0;
        darea.queue_draw ();
    }

    [GtkCallback]
    private void active_changed_cb () {
        stack.visible_child_name = info_btn.active ? "info" : "basic";
    }

    private void set_color_from_css (Gtk.Widget widget, Cairo.Context cr, string name, double alpha_multiplier) {
        Gdk.RGBA rgba = { 0, 0, 0, 1 };
        darea.get_style_context ().lookup_color (name, out rgba);
        cr.set_source_rgba (rgba.red, rgba.green, rgba.blue, rgba.alpha * alpha_multiplier);
    }

    private inline double transform_y (double height, double y) {
        double bottom_padding = label_box.get_allocated_height ();
        return height - (bottom_padding + (y - min) * (height - TOP_PADDING - bottom_padding) / (max - min));
    }

    private void draw_cb (Gtk.DrawingArea darea, Cairo.Context cr, int width, int height) {
        double x = 0;
        double y1 = transform_y (height, 0);
        double y2 = transform_y (height, 1);

        cr.set_line_width (1);
        cr.save ();
        cr.set_dash ({ 4, 2 }, 0);
        cr.translate(0, 0.5);

        set_color_from_css (darea, cr, "borders", 1);

        cr.move_to (0, y1);
        cr.line_to (width, y1);

        cr.move_to (0, y2);
        cr.line_to (width, y2);

        cr.stroke ();
        cr.restore ();

        if (points == null)
            return;

        cr.new_path ();

        foreach (var point in points) {
            x = (double) point.time * width / estimated_duration;

            cr.line_to (x, transform_y (height, point.value));
        }

        var path = cr.copy_path ();

        set_color_from_css (darea, cr, "yellow_1", 0.5);

        cr.line_to (x, height);
        cr.line_to (-1, height);
        cr.close_path ();
        cr.fill ();

        cr.append_path (path);

        cr.set_line_width (2);
        set_color_from_css (darea, cr, "yellow_5", 1);
        cr.stroke ();
   }

    [GtkCallback]
    private string format_duration (int64 duration) {
        return "Duration: %.0lfms".printf (duration / 1000.0);
    }

    [GtkCallback]
    private string format_min (double min) {
        return "Min: %.2lf".printf (min);
    }

    [GtkCallback]
    private string format_max (double max) {
        return "Max: %.2lf".printf (max);
    }
}
