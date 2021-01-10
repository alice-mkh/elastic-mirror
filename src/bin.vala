public class SpringAnimation.Bin : Gtk.Widget, Gtk.Buildable {
    private Gtk.Widget? _child;
    public Gtk.Widget? child {
        get { return _child; }
        set {
            if (value == child)
                return;

            if (child != null)
                child.unparent ();

            _child = value;

            if (child != null)
                child.set_parent (this);
        }
    }

    static construct {
        set_layout_manager_type (typeof (Gtk.BinLayout));
    }

    protected override void dispose () {
        child = null;

        base.dispose ();
    }

    private void add_child (Gtk.Builder builder, Object object, string? type) {
        if (object is Gtk.Widget)
            child = object as Gtk.Widget;
        else
            base.add_child (builder, object, type);
    }
}
