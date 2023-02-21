// This file is part of Elastic. License: GPL-3.0+.

[GtkTemplate (ui = "/app/drey/Elastic/preferences-window.ui")]
public class Elastic.PreferencesWindow : Adw.PreferencesWindow {
    public bool use_damping { get; set; }

    private Settings settings;

    public PreferencesWindow (Gtk.Window parent) {
        Object (transient_for: parent);

        settings = new Settings ("app.drey.Elastic");

        settings.bind ("use-damping", this, "use-damping", DEFAULT);
    }

    static construct {
        install_property_action ("preferences.use-damping", "use-damping");
    }
}
