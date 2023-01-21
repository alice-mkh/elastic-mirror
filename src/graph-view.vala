// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/graph-view.ui")]
public class SpringEditor.GraphView : Adw.Bin {
    private const int TOP_PADDING = 24;

    private SpringParams _spring;
    public SpringParams spring {
        get { return _spring; }
        set {
            if (spring == value)
                return;

            if (spring != null)
                spring.changed.disconnect (update_graph);

            _spring = value;

            if (spring != null)
                spring.changed.connect (update_graph);

            update_graph ();
        }
    }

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

    private struct GraphPoint {
        int64 time;
        double value;
    }

    private Adw.SpringAnimation animation;
    private GraphPoint[]? calculated_points;
    private GraphPoint[]? points;
    private int64 start_time;
    private int64 duration;
    private double min;
    private double max;

    construct {
        darea.set_draw_func (draw_cb);

        animation = new Adw.SpringAnimation (
            this, 0, 1, new Adw.SpringParams.full (1, 1, 1),
            new Adw.CallbackAnimationTarget (value => {
                add_graph_point (get_frame_clock ().get_frame_time (), value);
            })
        );

        animation.follow_enable_animations_setting = false;
    }

    static construct {
        set_css_name ("graph-view");
    }

    public void run_animation () {
        points = {};

        add_graph_point (start_time, 0);

        start_time = get_frame_clock ().get_frame_time ();

        animation.play ();
    }

    private void set_min (double min) {
        this.min = min;
        min_label.label = _("Min: %.2lf").printf (min);
    }

    private void set_max (double max) {
        this.max = max;
        max_label.label = _("Max: %.2lf").printf (max);
    }

    private void add_graph_point (int64 time, double value) {
        GraphPoint point = { time - start_time, value };
        points += point;

        darea.queue_draw ();
    }

    private void prepare_graph () {
        animation.reset ();

        calculated_points = {};

        min = 0;
        max = 1;

        spring.apply (animation);

        uint estimated = animation.estimated_duration;

        if (estimated == uint.MAX) {
            duration = -1;
            duration_label.label = _("Duration: ∞");

            label_box.opacity = 0;
        } else {
            duration = (int64) (estimated * 1000);
            duration_label.label = _("Duration: %.0lfms").printf (
                duration / 1000.0
            );

            int n_points = int.min ((int) duration / 10000, 1000);
            for (int i = 0; i <= n_points; i++) {
                uint t = (uint) Math.round ((double) i * estimated / n_points);
                double value = animation.calculate_value (t);
                int64 time = (int64) t * 1000;

                GraphPoint point = { time, value };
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

    private void update_graph () {
        animation.reset ();

        points = {};

        prepare_graph ();
    }

    private void set_color_from_fg (
        Gtk.Widget widget,
        Cairo.Context cr,
        double alpha_multiplier
    ) {
        Gdk.RGBA rgba = darea.get_color ();

        cr.set_source_rgba (
            rgba.red, rgba.green, rgba.blue,
            rgba.alpha * alpha_multiplier
        );
    }

    private void set_color_from_css (
        Gtk.Widget widget,
        Cairo.Context cr,
        string name,
        double alpha_multiplier
    ) {
        Gdk.RGBA rgba = { 0, 0, 0, 1 };

        darea.get_style_context ().lookup_color (name, out rgba);

        cr.set_source_rgba (
            rgba.red, rgba.green, rgba.blue,
            rgba.alpha * alpha_multiplier
        );
    }

    private inline double inverse_lerp (double a, double b, double t) {
        return (t - a) / (b - a);
    }

    private inline double transform_y (double height, double y) {
        double bottom_padding = label_box.get_allocated_height ();

        height -= bottom_padding;

        return height - (height - TOP_PADDING) * inverse_lerp (min, max, y);
    }

    private void draw_cb (
        Gtk.DrawingArea darea,
        Cairo.Context cr,
        int width,
        int height
    ) {
        bool dark = Adw.StyleManager.get_default ().dark;
        bool hc = Adw.StyleManager.get_default ().high_contrast;
        double x = 0;
        double y1 = transform_y (height, 0);
        double y2 = transform_y (height, 1);

        cr.set_line_width (1);
        set_color_from_fg (darea, cr, hc ? 0.5 : 0.15);

        cr.save ();
        cr.set_dash ({ 4, 2 }, 0);
        cr.translate (0, 0.5);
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

        update_graph ();
    }
}
