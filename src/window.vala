// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/window.ui")]
public class SpringEditor.Window : Gtk.ApplicationWindow {
    public SpringParams spring { get; set; }

    [GtkChild]
    private unowned InteractiveView interactive_view;
    [GtkChild]
    private unowned Adw.ToastOverlay toast_overlay;

    public Window (Gtk.Application app) {
        Object (application: app);
    }

    static construct {
        typeof (BasicView).ensure ();
        typeof (ExportView).ensure ();
        typeof (PropertiesView).ensure ();

        install_action ("editor.reset", null, widget => {
            ((Window) widget).spring.reset_to_defaults ();
        });
    }

    construct {
        spring = new SpringParams ();

        spring.notify["is-modified"].connect (() => {
            action_set_enabled ("editor.reset", spring.is_modified);
        });

        action_set_enabled ("editor.reset", false);
    }

    protected override void snapshot (Gtk.Snapshot snapshot) {
        base.snapshot (snapshot);

        interactive_view.snapshot_toplevel (this, snapshot);
    }

    public void show_copy_toast () {
        var toast = new Adw.Toast (_("Copied to clipboard"));

        toast_overlay.add_toast (toast);
    }
}
