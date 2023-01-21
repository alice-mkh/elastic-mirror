// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/view-basic.ui")]
public class SpringEditor.ViewBasic : Adw.Bin {
    private const int TOP_PADDING = 24;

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
    private PlotPoint[]? calculated_points;
    private PlotPoint[]? points;
    private int64 start_time;
    private int64 duration;
    private double min;
    private double max;

    static construct {
        typeof (AdjustmentRow).ensure ();
        typeof (TransformBin).ensure ();
    }

    construct {
        darea.set_draw_func (draw_cb);

        animation = new Adw.SpringAnimation (
            this, 0, 1,
            new Adw.SpringParams.full (damping, mass, stiffness),
            new Adw.CallbackAnimationTarget (set_value)
        );

        plot_animation = new Adw.SpringAnimation (
            this, 0, 1,
            new Adw.SpringParams.full (damping, mass, stiffness),
            new Adw.CallbackAnimationTarget (value => {
                add_plot_point (get_frame_clock ().get_frame_time (), value);
            })
        );

        animation.follow_enable_animations_setting = false;
        plot_animation.follow_enable_animations_setting = false;

        notify["velocity"].connect (values_changed);

        set_value (0);
        values_changed ();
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
        min_label.label = _("Min: %.2lf").printf (min);
    }

    private void set_max (double max) {
        this.max = max;
        max_label.label = _("Max: %.2lf").printf (max);
    }

    private void add_plot_point (int64 time, double value) {
        PlotPoint point = { time - start_time, value };
        points += point;

        darea.queue_draw ();
    }

    private void prepare_plot () {
        plot_animation.reset ();

        calculated_points = {};

        if (mass == 0)
            return;

        min = 0;
        max = 1;

        plot_animation.spring_params = new Adw.SpringParams.full (damping, mass, stiffness);
        plot_animation.initial_velocity = velocity;
        plot_animation.epsilon = epsilon;

        if (plot_animation.estimated_duration == uint.MAX) {
            duration = -1;
            duration_label.label = _("Duration: ∞");

            label_box.opacity = 0;
        } else {
            duration = (int64) (plot_animation.estimated_duration * 1000);
            duration_label.label = _("Duration: %.0lfms").printf (duration / 1000.0);

            int n_points = int.min ((int) duration / 10000, 1000);
            for (int i = 0; i <= n_points; i++) {
                uint t = (uint) Math.round ((double) i * plot_animation.estimated_duration / n_points);
                double value = plot_animation.calculate_value (t);
                int64 time = (int64) t * 1000;

                PlotPoint point = { time, value };
                calculated_points += point;

                if (value < min)
                    min = value;

                if (value > max)
                    max = value;
            }

            label_box.opacity = 1;
        }

        set_min (min);
        set_max (max);

        darea.queue_draw ();
    }

    private void run_plot () {
        points = {};

        add_plot_point (start_time, 0);

        start_time = get_frame_clock ().get_frame_time ();

        plot_animation.play ();
    }

    private void run_basic () {
        animation.value_from = animation.value;
        animation.value_to = invert ? 0 : 1;
        animation.spring_params = new Adw.SpringParams.full (damping, mass, stiffness);
        animation.initial_velocity = velocity;
        animation.epsilon = epsilon;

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

    public void values_changed () {
        animation.value_from = invert ? 1 : 0;

        animation.reset ();
        plot_animation.reset ();

        points = {};

        prepare_plot ();
    }

    [GtkCallback]
    private void active_changed_cb () {
        stack.visible_child_name = info_btn.active ? "info" : "basic";
    }

    private void set_color_from_fg (Gtk.Widget widget, Cairo.Context cr, double alpha_multiplier) {
        Gdk.RGBA rgba = darea.get_color ();
        cr.set_source_rgba (rgba.red, rgba.green, rgba.blue, rgba.alpha * alpha_multiplier);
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
        bool hc = Adw.StyleManager.get_default ().high_contrast;
        double x = 0;
        double y1 = transform_y (height, 0);
        double y2 = transform_y (height, 1);

        cr.set_line_width (1);
        set_color_from_fg (darea, cr, hc ? 0.5 : 0.15);

        cr.save ();
        cr.set_dash ({ 4, 2 }, 0);
        cr.translate(0, 0.5);
        cr.move_to (0, y1);
        cr.line_to (width, y1);
        cr.move_to (0, y2);
        cr.line_to (width, y2);
        cr.stroke ();
        cr.restore ();

        set_color_from_fg (darea, cr, hc ? 0.65 : 0.25);

        int64 d = duration < 0 ? 1000 : duration;

        foreach (var point in calculated_points) {
            x = (double) point.time * width / d;

            cr.line_to (x, transform_y (height, point.value));
        }

        cr.stroke ();

        if (points == null)
            return;

        cr.new_path ();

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

    protected override void unmap () {
        base.unmap ();

        values_changed ();
    }
}
