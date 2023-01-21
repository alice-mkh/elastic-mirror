// This file is part of Spring Editor. License: GPL-3.0+.

[GtkTemplate (ui = "/org/gnome/design/SpringEditor/export-view.ui")]
public class SpringEditor.ExportView : Adw.Bin {
    private const double DEFAULT_EPSILON = 0.001;
    private const double DEFAULT_VELOCITY = 0;

    [GtkChild]
    private unowned Gtk.Stack stack;
    [GtkChild]
    private unowned GtkSource.Buffer c_buffer;
    [GtkChild]
    private unowned GtkSource.Buffer js_buffer;
    [GtkChild]
    private unowned GtkSource.Buffer python_buffer;
    [GtkChild]
    private unowned GtkSource.Buffer rust_buffer;
    [GtkChild]
    private unowned GtkSource.Buffer vala_buffer;

    public double damping { get; set; }
    public double mass { get; set; }
    public double stiffness { get; set; }
    public double precision { get; set; }
    public double velocity { get; set; }

    public bool use_damping { get; set; }

    private Settings settings;

    construct {
        settings = new Settings ("org.gnome.design.SpringEditor");

        settings.bind ("use-damping", this, "use-damping", GET);
        settings.bind ("last-language", stack, "visible-child-name", DEFAULT);

        var lang_manager = GtkSource.LanguageManager.get_default ();

        c_buffer.language = lang_manager.get_language ("c");
        js_buffer.language = lang_manager.get_language ("js");
        python_buffer.language = lang_manager.get_language ("python");
        rust_buffer.language = lang_manager.get_language ("rust");
        vala_buffer.language = lang_manager.get_language ("vala");

        Adw.StyleManager.get_default ().notify["dark"].connect (update_style_scheme);

        update_style_scheme ();
        update_code ();

        notify["damping"].connect (update_code);
        notify["mass"].connect (update_code);
        notify["stiffness"].connect (update_code);
        notify["precision"].connect (update_code);
        notify["velocity"].connect (update_code);
        notify["use-damping"].connect (update_code);
    }

    static construct {
        install_action ("export.copy", null, widget => {
            ((ExportView) widget).copy_snippet ();
        });
    }

    private void update_style_scheme () {
        var name = Adw.StyleManager.get_default ().dark ? "solarized-dark" : "solarized-light";
        var style_manager = GtkSource.StyleSchemeManager.get_default ();

        c_buffer.style_scheme = style_manager.get_scheme (name);
        js_buffer.style_scheme = style_manager.get_scheme (name);
        python_buffer.style_scheme = style_manager.get_scheme (name);
        rust_buffer.style_scheme = style_manager.get_scheme (name);
        vala_buffer.style_scheme = style_manager.get_scheme (name);
    }

    private double get_damping_ratio () {
        return Utils.damping_to_damping_ratio (damping, mass, stiffness);
    }

    private string construct_c_code () {
        var builder = new StringBuilder ();

        builder.append ("AdwAnimationTarget *target;\n");
        builder.append ("AdwSpringParams *params;\n");
        builder.append ("AdwAnimation *animation;\n");
        builder.append ("\n");

        builder.append ("target = adw_property_animation_target_new (G_OBJECT (widget), \"progress\");\n");

        if (use_damping)
            builder.append_printf ("params = adw_spring_params_new_full (%.2lf, %.1lf, %.1lf);\n", damping, mass, stiffness);
        else
            builder.append_printf ("params = adw_spring_params_new (%.2lf, %.1lf, %.1lf);\n", get_damping_ratio (), mass, stiffness);

        builder.append ("animation = adw_spring_animation_new (widget, 0.0, 1.0, params, target);\n");

        if (precision != DEFAULT_EPSILON || velocity != DEFAULT_VELOCITY) {
            builder.append ("\n");

            if (precision != DEFAULT_EPSILON)
                builder.append_printf ("adw_spring_animation_set_epsilon (ADW_SPRING_ANIMATION (animation), %.4lf);\n", precision);

            if (velocity != DEFAULT_VELOCITY)
                builder.append_printf ("adw_spring_animation_set_initial_velocity (ADW_SPRING_ANIMATION (animation), %.1lf);\n", velocity);
        }

        builder.erase (builder.len - 1);

        return builder.str;
    }

    private string construct_js_code () {
        var builder = new StringBuilder ();

        builder.append ("let target = Adw.PropertyAnimationTarget.new(widget, 'progress');\n");

        if (use_damping)
            builder.append_printf ("let params = Adw.SpringParams.new_full(%.2lf, %.1lf, %.1lf);\n", damping, mass, stiffness);
        else
            builder.append_printf ("let params = new Adw.SpringParams(%.2lf, %.1lf, %.1lf);\n", get_damping_ratio (), mass, stiffness);

        builder.append ("let animation = Adw.SpringAnimation.new(widget, 0.0, 1.0, params, target);\n");

        if (precision != DEFAULT_EPSILON || velocity != DEFAULT_VELOCITY) {
            builder.append ("\n");

            if (precision != DEFAULT_EPSILON)
                builder.append_printf ("animation.epsilon = %.4lf;\n", precision);

            if (velocity != DEFAULT_VELOCITY)
                builder.append_printf ("animation.initial_velocity = %.1lf;\n", velocity);
        }

        builder.erase (builder.len - 1);

        return builder.str;
    }

    private string construct_python_code () {
        var builder = new StringBuilder ();

        builder.append ("target = Adw.PropertyAnimationTarget.new(widget, 'progress')\n");

        if (use_damping)
            builder.append_printf ("params = Adw.SpringParams.new_full(%.2lf, %.1lf, %.1lf)\n", damping, mass, stiffness);
        else
            builder.append_printf ("params = Adw.SpringParams(%.2lf, %.1lf, %.1lf)\n", get_damping_ratio (), mass, stiffness);

        builder.append ("animation = Adw.SpringAnimation.new(widget, 0.0, 1.0, params, target)\n");

        if (precision != DEFAULT_EPSILON || velocity != DEFAULT_VELOCITY) {
            builder.append ("\n");

            if (precision != DEFAULT_EPSILON)
                builder.append_printf ("animation.props.epsilon = %.4lf\n", precision);

            if (velocity != DEFAULT_VELOCITY)
                builder.append_printf ("animation.props.initial_velocity = %.1lf\n", velocity);
        }

        builder.erase (builder.len - 1);

        return builder.str;
    }

    private string construct_rust_code () {
        var builder = new StringBuilder ();

        builder.append ("let target = adw::PropertyAnimationTarget::new(&widget, \"progress\");\n");
        if (use_damping)
            builder.append_printf ("let params = adw::SpringParams::new_full(%.2lf, %.1lf, %.1lf);\n", damping, mass, stiffness);
        else
            builder.append_printf ("let params = adw::SpringParams::new(%.2lf, %.1lf, %.1lf);\n", get_damping_ratio (), mass, stiffness);

        builder.append ("let animation = adw::SpringAnimation::new(&widget, 0.0, 1.0, &params, &target);\n");

        if (precision != DEFAULT_EPSILON || velocity != DEFAULT_VELOCITY) {
            builder.append ("\n");

            if (precision != DEFAULT_EPSILON)
                builder.append_printf ("animation.set_epsilon(%.4lf);\n", precision);

            if (velocity != DEFAULT_VELOCITY)
                builder.append_printf ("animation.set_initial_velocity(%.1lf);\n", velocity);
        }

        builder.erase (builder.len - 1);

        return builder.str;
    }

    private string construct_vala_code () {
        var builder = new StringBuilder ();

        builder.append ("var target = new Adw.PropertyAnimationTarget (widget, \"progress\");\n");

        if (use_damping)
            builder.append_printf ("var params = new Adw.SpringParams.full (%.2lf, %.1lf, %.1lf);\n", damping, mass, stiffness);
        else
            builder.append_printf ("var params = new Adw.SpringParams (%.2lf, %.1lf, %.1lf);\n", get_damping_ratio (), mass, stiffness);

        builder.append ("var animation = new Adw.SpringAnimation (widget, 0.0, 1.0, params, target);");

        if (precision != DEFAULT_EPSILON || velocity != DEFAULT_VELOCITY) {
            builder.erase (builder.len - 1);
            builder.append (" {\n");

            if (precision != DEFAULT_EPSILON)
                builder.append_printf ("    epsilon = %.4lf,\n", precision);

            if (velocity != DEFAULT_VELOCITY)
                builder.append_printf ("    initial_velocity = %.1lf,\n", velocity);

            builder.erase (builder.len - 2);
            builder.append ("\n};");
        }

        return builder.str;
    }

    private void update_code () {
        c_buffer.text = construct_c_code ();
        js_buffer.text = construct_js_code ();
        python_buffer.text = construct_python_code ();
        rust_buffer.text = construct_rust_code ();
        vala_buffer.text = construct_vala_code ();
    }

    private void copy_snippet () {
        GtkSource.Buffer buffer;

        if (stack.visible_child_name == "cc")
            buffer = c_buffer;
        else if (stack.visible_child_name == "js")
            buffer = js_buffer;
        else if (stack.visible_child_name == "python")
            buffer = python_buffer;
        else if (stack.visible_child_name == "rust")
            buffer = rust_buffer;
        else if (stack.visible_child_name == "vala")
            buffer = vala_buffer;
        else
            assert_not_reached ();

        var clipboard = get_clipboard ();

        clipboard.set_text (buffer.text);

        ((Window) get_root ()).show_copy_toast ();
    }
}
