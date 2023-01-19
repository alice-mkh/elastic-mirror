int main (string[] args) {
    var app = new Adw.Application ("org.gnome.design.SpringEditor", ApplicationFlags.FLAGS_NONE);

    app.activate.connect (() => {
        var win = app.active_window ?? new SpringEditor.Window (app);

        win.present ();
    });

    typeof (SpringEditor.AdjustmentRow).ensure ();
    typeof (SpringEditor.TransformBin).ensure ();
    typeof (SpringEditor.ViewBasic).ensure ();
    typeof (SpringEditor.ViewInteractive).ensure ();

    return app.run (args);
}
