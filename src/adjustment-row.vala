[GtkTemplate (ui = "/org/gnome/design/SpringEditor/adjustment-row.ui")]
public class SpringAnimation.AdjustmentRow : Adw.Bin {
    public string title { get; set; }
    public Gtk.Adjustment adjustment { get; set; }
    public uint digits { get; set; }
}
