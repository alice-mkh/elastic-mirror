[GtkTemplate (ui = "/org/example/App/view-basic.ui")]
public class SpringAnimation.ViewBasic : Adw.Bin {
    private const int TOP_PADDING = 24;

    public double damping { get; set; }
    public double mass { get; set; }
    public double stiffness { get; set; }
    public double precision { get; set; }

    [GtkChild]
    private unowned TransformBin scale_bin;
    [GtkChild]
    private unowned TransformBin htranslate_bin;
    [GtkChild]
    private unowned TransformBin rotate_bin;
    [GtkChild]
    private unowned TransformBin vtranslate_bin;
    [GtkChild]
    private unowned Gtk.Adjustment velocity;
    [GtkChild]
    private unowned Gtk.ToggleButton info_btn;
    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned Gtk.DrawingArea darea;
    [GtkChild]
    private unowned Gtk.Widget label_box;
    [GtkChild]
    private unowned Gtk.Label duration_label;
    [GtkChild]
    private unowned Gtk.Label min_label;
    [GtkChild]
    private unowned Gtk.Label max_label;

    private Adw.SpringAnimation animation;
    private bool invert;

    private struct PlotPoint {
        int64 time;
        double value;
    }

    private Adw.SpringAnimation plot_animation;
    private PlotPoint[]? points;
    private int64 start_time;
    private int64 duration;
    private double min;
    private double max;

    construct {
        darea.set_draw_func (draw_cb);

        animation = new Adw.SpringAnimation (
            this, 0, 1,
            new Adw.SpringParams.full (10, 1, 100),
            new Adw.CallbackAnimationTarget (set_value)
        );

        plot_animation = new Adw.SpringAnimation (
            this, 0, 1,
            new Adw.SpringParams.full (10, 1, 100),
            new Adw.CallbackAnimationTarget (value => {
                add_plot_point (get_frame_clock ().get_frame_time (), value);
            })
        );

        set_value (0);
        reset ();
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

    private void set_min (double min) {
        this.min = min;
        min_label.label = "Min: %.2lf".printf (min);
    }

    private void set_max (double max) {
        this.max = max;
        max_label.label = "Max: %.2lf".printf (max);
    }

    private void add_plot_point (int64 time, double value) {
        PlotPoint point = { time - start_time, value };
        points += point;

        darea.queue_draw ();

        if (value < min)
            set_min (value);

        if (value > max)
            set_max (value);
    }

    private void run_plot () {
        plot_animation.reset ();

        points = {};

        start_time = get_frame_clock ().get_frame_time ();

        set_min (0);
        set_max (1);
        add_plot_point (start_time, 0);

        plot_animation.spring_params = new Adw.SpringParams.full (damping, mass, stiffness);
        plot_animation.initial_velocity = velocity.value;
        plot_animation.epsilon = precision;

        if (plot_animation.estimated_duration == uint.MAX) {
            duration = -1;
            duration_label.label = "Duration: ∞";
        } else {
            duration = (int64) (plot_animation.estimated_duration * 1000);
            duration_label.label = "Duration: %.0lfms".printf (duration / 1000.0);
        }

        plot_animation.play ();

        label_box.opacity = 1;
    }

    private void run_basic () {
        animation.value_from = animation.value;
        animation.value_to = invert ? 0 : 1;
        animation.spring_params = new Adw.SpringParams.full (damping, mass, stiffness);
        animation.initial_velocity = velocity.value;
        animation.epsilon = precision;

        animation.play ();

        invert = !invert;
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
        animation.reset ();
        plot_animation.reset ();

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
        bool dark = Adw.StyleManager.get_default ().dark;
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

        int64 d = duration < 0 ? 1000 : duration;

        foreach (var point in points) {
            x = (double) point.time * width / d;

            cr.line_to (x, transform_y (height, point.value));
        }

        var path = cr.copy_path ();

        if (dark)
            set_color_from_css (darea, cr, "yellow_5", 0.25);
        else
            set_color_from_css (darea, cr, "yellow_1", 0.5);

        cr.line_to (x, height);
        cr.line_to (-1, height);
        cr.close_path ();
        cr.fill ();

        cr.append_path (path);

        cr.set_line_width (2);
        set_color_from_css (darea, cr, dark ? "yellow_1" : "yellow_5", 1);
        cr.stroke ();
   }
}
