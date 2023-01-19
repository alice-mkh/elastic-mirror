using SpringAnimation;

int main (string[] args) {
    var app = new Adw.Application ("org.gnome.design.SpringEditor", ApplicationFlags.FLAGS_NONE);

    app.activate.connect (() => {
        var win = app.active_window ?? new SpringAnimation.Window (app);

        win.present ();
    });

    typeof (AdjustmentRow).ensure ();
    typeof (TransformBin).ensure ();
    typeof (ViewBasic).ensure ();
    typeof (ViewInteractive).ensure ();

    return app.run (args);
}
