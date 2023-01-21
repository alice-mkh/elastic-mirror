// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/property-row.ui")]
public class SpringEditor.PropertyRow : Adw.Bin {
    [GtkChild]
    private unowned Gtk.Scale scale;

    public string title { get; set; }
    public string description { get; set; }
    public uint digits { get; set; }
    public double upper { get; set; }
    public double lower { get; set; }
    public double value { get; set; }
    public double step_increment { get; set; }
    public double page_increment { get; set; }

    private double _default;
    public double default {
        get { return _default; }
        set {
            _default = value;

            scale.clear_marks ();
            scale.add_mark (default, BOTTOM, null);
        }
    }

    construct {
        scale.add_mark (default, BOTTOM, null);
    }
}
