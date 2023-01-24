// This file is part of Spring Editor. License: GPL-3.0+.

public class SpringEditor.Application : Adw.Application {
    public Application () {
        Object (
            application_id: "org.gnome.design.SpringEditor",
            flags: ApplicationFlags.FLAGS_NONE
        );
    }

    construct {
        ActionEntry[] action_entries = {
            { "about", this.on_about_action },
            { "preferences", this.on_preferences_action },
            { "quit", this.quit }
        };
        this.add_action_entries (action_entries, this);

        this.set_accels_for_action ("app.quit", {"<primary>q"});
        this.set_accels_for_action ("app.preferences", {"<primary>comma"});
        this.set_accels_for_action ("editor.basic-view", {"<alt>1"});
        this.set_accels_for_action ("editor.interactive-view", {"<alt>2"});
        this.set_accels_for_action ("editor.run-animation", {"<primary>r"});
        this.set_accels_for_action ("editor.toggle-graph", {"<primary>g"});
        this.set_accels_for_action ("editor.copy-snippet", {"<shift><primary>c"});
        this.set_accels_for_action ("editor.reset", {"<primary>t"});
    }

    public override void activate () {
        base.activate ();

        var win = this.active_window ?? new Window (this);

        win.present ();
    }

    private void on_about_action () {
        string[] developers = { "Alexander Mikhaylenko" };
        string[] designers = { "Tobias Bernard" };

        var about = new Adw.AboutWindow () {
            transient_for = this.active_window,
            application_name = _("Spring Editor"),
            application_icon = "org.gnome.design.SpringEditor",
            developer_name = _("Alexander Mikhaylenko"),
            version = Config.VERSION,
            developers = developers,
            designers = designers,
            translator_credits = _("translator-credits"),
            copyright = "© 2021, 2023 Alexander Mikhaylenko",
            license_type = GPL_3_0,
            website = "https://gitlab.gnome.org/exalm/spring-editor",
            issue_url = "https://gitlab.gnome.org/exalm/spring-editor/-/issues/new",
        };

        about.present ();
    }

    private void on_preferences_action () {
        var win = new PreferencesWindow (this.active_window);

        win.present ();
    }
}
