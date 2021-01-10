[GtkTemplate (ui = "/org/example/App/adjustment-row.ui")]
public class SpringAnimation.AdjustmentRow : Hdy.PreferencesRow {
    public Gtk.Adjustment adjustment { get; set; }
    public uint digits { get; set; }
}
