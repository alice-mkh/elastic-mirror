// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/graph-view.ui")]
public class SpringEditor.GraphView : Adw.Bin {
    private const int TOP_PADDING = 24;
    private const double START_VALUE = 0;
    private const double END_VALUE = 1;
    private const int N_POINTS = 1000;

    private SpringParams _spring;
    public SpringParams spring {
        get { return _spring; }
        set {
            if (spring == value)
                return;

            if (spring != null)
                spring.changed.disconnect (prepare_graph);

            _spring = value;

            if (spring != null)
                spring.changed.connect (prepare_graph);

            prepare_graph ();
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
    private GraphPoint[]? points;
    private int64 start_time;
    private int64 current_time;
    private int64 duration;
    private double min;
    private double max;

    private int last_index;

    construct {
        darea.set_draw_func (draw_cb);

        animation = new Adw.SpringAnimation (
            this, START_VALUE, END_VALUE, new Adw.SpringParams.full (1, 1, 1),
            new Adw.CallbackAnimationTarget (value => {
                current_time = get_frame_clock ().get_frame_time () - start_time;
                darea.queue_draw ();
            })
        );

        animation.done.connect (() => {
            current_time = int64.MAX;
            darea.queue_draw ();
        });

        animation.follow_enable_animations_setting = false;

        darea.notify["scale-factor"].connect (() => {
            darea.queue_draw ();
        });

        var style_manager = Adw.StyleManager.get_default ();
        style_manager.notify["dark"].connect (darea.queue_draw);
        style_manager.notify["high-contrast"].connect (darea.queue_draw);
    }

    static construct {
        set_css_name ("graph-view");
    }

    public void run_animation () {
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

    private void prepare_graph () {
        animation.reset ();

        points = {};

        min = double.min (START_VALUE, END_VALUE);
        max = double.max (START_VALUE, END_VALUE);
        start_time = current_time = 0;
        last_index = 0;

        spring.apply (animation);

        uint estimated = animation.estimated_duration;

        if (estimated == uint.MAX) {
            duration = -1;

            label_box.opacity = 0;
        } else {
            duration = (int64) (estimated * 1000);
            duration_label.label = _("Duration: %.0lfms").printf (
                duration / 1000.0
            );

            // Extrapolate the curve for a second before and after the animation
            // to ensure the curve is smooth at the ends.
            double initial_velocity = animation.calculate_velocity (0);
            double final_velocity = animation.calculate_velocity (estimated);

            GraphPoint initial_point = {
                -1000000,
                START_VALUE - initial_velocity
            };

            points += initial_point;

            for (int i = 0; i <= N_POINTS; i++) {
                uint t = (uint) Math.round ((double) i * estimated / N_POINTS);
                double value = animation.calculate_value (t);
                int64 time = (int64) t * 1000;

                GraphPoint point = { time, value };
                points += point;

                if (value < min)
                    min = value;

                if (value > max)
                    max = value;
            }

            GraphPoint final_point = {
                (estimated + 1000) * 1000,
                END_VALUE + final_velocity
            };

            points += final_point;

            label_box.opacity = 1;
        }

        set_min (min);
        set_max (max);

        darea.queue_draw ();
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

        if (min == max)
            return height / 2;

        double start = height - (height - TOP_PADDING) * inverse_lerp (
            min, max, START_VALUE
        );
        double end = height - (height - TOP_PADDING) * inverse_lerp (
            min, max, END_VALUE
        );

        // Round to physical pixels so we get better precision on hidpi
        start = Math.round (start * scale_factor) / scale_factor;
        end = Math.round (end * scale_factor) / scale_factor;

        return Adw.lerp (start, end, y);
    }

    private inline double transform_x (double width, double x) {
        return (double) x * width / duration;
    }

    private void draw_cb (
        Gtk.DrawingArea darea,
        Cairo.Context cr,
        int width,
        int height
    ) {
        bool dark = Adw.StyleManager.get_default ().dark;
        bool hc = Adw.StyleManager.get_default ().high_contrast;
        double y1 = transform_y (height, START_VALUE);
        double y2 = transform_y (height, END_VALUE);

        assert (points != null);

        if (points.length == 0)
            return;

        cr.set_line_width (1);
        set_color_from_fg (darea, cr, hc ? 0.5 : 0.15);

        cr.save ();
        cr.translate (0, 0.5);

        cr.save ();
        cr.set_dash ({ 4, 2 }, 0);
        cr.move_to (0, y1);
        cr.line_to (width, y1);
        cr.move_to (0, y2);
        cr.line_to (width, y2);
        cr.stroke ();
        cr.restore ();

        set_color_from_fg (darea, cr, hc ? 0.65 : 0.25);

        for (int i = last_index; i < points.length; i++) {
            double x = transform_x (width, points[i].time);
            double y = transform_y (height, points[i].value);

            if (i == last_index)
                cr.move_to (x, y);

            cr.line_to (x, y);
        }

        cr.stroke ();
        cr.restore ();

        if (current_time == 0)
            return;

        cr.new_path ();

        double last_x = 0;

        for (int i = 0; i < points.length; i++) {
            if (points[i].time > current_time) {
                last_index = i - 1;
                break;
            }

            double x = transform_x (width, points[i].time);
            double y = transform_y (height, points[i].value);

            last_x = x;

            cr.line_to (x, y);
        }

        var path = cr.copy_path ();

        if (dark)
            set_color_from_css (darea, cr, "yellow_5", 0.25);
        else
            set_color_from_css (darea, cr, "yellow_1", 0.5);

        cr.line_to (last_x, height);
        cr.line_to (transform_x (width, points[0].time), height);
        cr.line_to (transform_x (width, points[0].time), transform_y (height, points[0].value));
        cr.close_path ();
        cr.fill ();

        cr.append_path (path);

        cr.set_line_width (2);
        set_color_from_css (darea, cr, dark ? "yellow_1" : "yellow_5", 1);
        cr.stroke ();
    }

    protected override void unmap () {
        base.unmap ();

        prepare_graph ();
    }
}
