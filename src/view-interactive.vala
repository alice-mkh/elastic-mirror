[GtkTemplate (ui = "/org/example/App/view-interactive.ui")]
public class SpringAnimation.ViewInteractive : TransformBin {
    public double damping { get; set; }
    public double mass { get; set; }
    public double stiffness { get; set; }
    public double precision { get; set; }

    [GtkChild]
    private unowned Gtk.Gesture drag_gesture;
    [GtkChild]
    private unowned Gtk.Gesture swipe_gesture;

    private SpringAnimation? animation_x;
    private SpringAnimation? animation_y;

    private double start_x;
    private double start_y;
    private double last_x;
    private double last_y;

    [GtkCallback]
    private void drag_begin_cb (double start_x, double start_y) {
        if (pick (start_x, start_y, Gtk.PickFlags.DEFAULT) != child) {
            drag_gesture.set_state (Gtk.EventSequenceState.DENIED);
            return;
        }

        drag_gesture.set_state (Gtk.EventSequenceState.CLAIMED);
        this.start_x = last_x;
        this.start_y = last_y;

        if (animation_x != null)
            animation_x.stop ();

        if (animation_y != null)
            animation_y.stop ();

        set_translation (this.start_x, this.start_y);

        child.cursor = new Gdk.Cursor.from_name ("grabbing", null);
    }

    [GtkCallback]
    private void drag_update_cb (double offset_x, double offset_y) {
        set_translation (offset_x + start_x, offset_y + start_y);
    }

    [GtkCallback]
    private void drag_cancel_cb () {
        if (animation_x != null)
            animation_x.stop ();

        if (animation_y != null)
            animation_y.stop ();

        animate (0, 0);
    }

    construct {
        child.cursor = new Gdk.Cursor.from_name ("grab", null);

        swipe_gesture.group (drag_gesture);
    }

    [GtkCallback]
    private void animate (double velocity_x, double velocity_y) {
        child.cursor = new Gdk.Cursor.from_name ("grab", null);

        animation_x = new SpringAnimation (
            child, last_x, 0, velocity_x, damping, mass, stiffness, precision
        );
        animation_x.notify["value"].connect (() => {
            set_translation (animation_x.value, last_y);
        });
        animation_x.done.connect (() => {
            animation_x = null;
        });

        animation_y = new SpringAnimation (
            child, last_y, 0, velocity_y, damping, mass, stiffness, precision
        );
        animation_y.notify["value"].connect (() => {
            set_translation (last_x, animation_y.value);
        });
        animation_y.done.connect (() => {
            animation_y = null;
        });

        animation_x.start ();
        animation_y.start ();
    }

    private void set_translation (double x, double y) {
        last_x = x;
        last_y = y;
        transform = new Gsk.Transform ().translate ({ (float) x, (float) y });
    }

    public void reset () {
        if (animation_x != null)
            animation_x.stop ();

        if (animation_y != null)
            animation_y.stop ();

        set_translation (0, 0);
    }
}
