// This file is part of Elastic. License: GPL-3.0+.

[GtkTemplate (ui = "/app/drey/Elastic/window.ui")]
public class Elastic.Window : Adw.ApplicationWindow {
    public SpringParams spring { get; set; }

    [GtkChild]
    private unowned Adw.ViewStack stack;
    [GtkChild]
    private unowned BasicView basic_view;
    [GtkChild]
    private unowned InteractiveView interactive_view;
    [GtkChild]
    private unowned Adw.ToastOverlay toast_overlay;

    public Window (Gtk.Application app) {
        Object (application: app);
    }

    static construct {
        typeof (PropertiesView).ensure ();
        typeof (ExportView).ensure ();

        install_action (
            "editor.reset", null,
            (Gtk.WidgetActionActivateFunc) reset_cb
        );
        install_action (
            "editor.basic-view", null,
            (Gtk.WidgetActionActivateFunc) basic_view_cb
        );
        install_action (
            "editor.interactive-view", null,
            (Gtk.WidgetActionActivateFunc) interactive_view_cb
        );

        add_binding_action (Gdk.Key.W, CONTROL_MASK, "window.close", null);
    }

    private void reset_cb () {
        spring.reset_to_defaults ();
    }

    private void basic_view_cb () {
        stack.visible_child = basic_view;
    }

    private void interactive_view_cb () {
        stack.visible_child = interactive_view;
    }

    construct {
        spring = new SpringParams ();

        spring.notify["is-modified"].connect (update_actions);
        stack.notify["visible-child"].connect (update_actions);
    }

    private void update_actions () {
        action_set_enabled ("editor.reset", spring.is_modified);

        action_set_enabled (
            "editor.basic-view",
            stack.visible_child != basic_view
        );

        action_set_enabled (
            "editor.interactive-view",
            stack.visible_child != interactive_view
        );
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
