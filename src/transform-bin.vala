// This file is part of Spring Editor. License: GPL-3.0+.

public class SpringEditor.TransformBin : Adw.Bin {
    private Gsk.Transform? _transform;
    public Gsk.Transform? transform {
        get { return _transform; }
        set {
            if (value == transform)
                return;

            _transform = value;

            queue_allocate ();
        }
    }

    construct {
        layout_manager = new Gtk.CustomLayout (null, measure, allocate);
    }

    static construct {
        set_css_name ("transform-bin");
    }

    private new static void measure (Gtk.Widget widget, Gtk.Orientation orientation, int for_size, out int minimum, out int natural, out int minimum_baseline, out int natural_baseline) {
        var self = widget as TransformBin;

        if (self.child == null) {
            minimum = 0;
            natural = 0;
            minimum_baseline = -1;
            natural_baseline = -1;

            return;
        }

        self.child.measure (orientation, for_size, out minimum, out natural, out minimum_baseline, out natural_baseline);
    }

    private new static void allocate (Gtk.Widget widget, int width, int height, int baseline) {
        var self = widget as TransformBin;

        if (self.child == null)
            return;

        var t = new Gsk.Transform ().translate ({ width / 2, height / 2}).transform (self.transform).translate ({ -width / 2, -height / 2 });
        self.child.allocate (width, height, baseline, t);
    }
}
