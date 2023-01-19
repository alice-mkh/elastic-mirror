// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/preferences-window.ui")]
public class SpringEditor.PreferencesWindow : Adw.PreferencesWindow {
    public bool use_damping { get; set; }

    private Settings settings;

    public PreferencesWindow (Gtk.Window parent) {
        Object (transient_for: parent);

        settings = new Settings ("org.gnome.design.SpringEditor");

        settings.bind ("use-damping", this, "use-damping", DEFAULT);
    }

    static construct {
        install_property_action ("preferences.use-damping", "use-damping");
    }
}
