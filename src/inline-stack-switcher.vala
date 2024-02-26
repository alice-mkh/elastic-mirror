    private Gtk.SelectionModel pages;
    private HashTable<Gtk.StackPage, Gtk.ToggleButton> buttons;

    construct {
        buttons = new HashTable<Gtk.StackPage, Gtk.ToggleButton> (direct_hash, direct_equal);
    }

    private void clear_switcher () {
        buttons.for_each ((page, button) => {
            var separator = button.get_next_sibling ();
            button.unparent ();
            if (separator != NULL)
                separator.unparent ();
            page.notify.disconnect (page_updated_cb);
        });

        buttons.remove_all ();
    }

    private void selection_changed_cb (uint position, uint n_items) {
        for (uint i = position; i < position + n_items; i++) {
            var page = pages.get_item (i) as Gtk.StackPage;
            var button = buttons[page];

            if (button != null) {
                bool selected = pages.is_selected (i);

                button.active = selected;
                button.update_state (Gtk.AccessibleState.SELECTED, selected, -1);
            }
        }
    }

    private void add_child (int index) {
        var button = new Gtk.ToggleButton () {
            accessible_role = TAB,
            hexpand = true,
            vexpand = true,
            focus_on_click = false,
        };

        button.can_shrink = true;

        button.add_css_class ("flat");

        var controller = new Gtk.DropControllerMotion ();
        controller.enter.connect (() => {
            if (button.active)
                return;

            uint switch_timer = Timeout.add (TIMEOUT_EXPAND, () => {
                button.steal_data<uint> ("switch-timer");
                button.active = true;

                return Source.REMOVE;
            });
            button.set_data_full ("switch-timer", (void *) switch_timer, data => {
                if (data != null)
                    Source.remove ((uint) data);
            });
        });
        controller.leave.connect (() => {
            uint switch_timer = button.steal_data<uint> ("switch-timer");

            if (switch_timer > 0)
                Source.remove (switch_timer);
        });
        button.add_controller (controller);

        var page = pages.get_item (index) as Gtk.StackPage;
        update_button (page, button);

        button.set_parent (this);

        bool selected = pages.is_selected (index);
        button.active = selected;
        button.update_state (Gtk.AccessibleState.SELECTED, selected, -1);
        button.update_relation (Gtk.AccessibleRelation.CONTROLS, page, null, -1);

        button.notify["active"].connect (() => {
            if (button.active)
                pages.select_item (index, true);
            else
                button.active = pages.is_selected (index);
        });

        page.notify.connect (page_updated_cb);

        buttons[page] = button;

        var separator = new Gtk.Separator (VERTICAL);
        separator.set_parent (this);

        button.state_flags_changed.connect (() => {
            var prev_separator = button.get_prev_sibling ();
            var next_separator = button.get_next_sibling ();

            if (prev_separator != null)
                update_separator (prev_separator);

            if (next_separator != null)
                update_separator (next_separator);
        });

        var prev_separator = button.get_prev_sibling ();
        var next_separator = button.get_next_sibling ();

        if (prev_separator != null)
            update_separator (prev_separator);

        if (next_separator != null)
            update_separator (next_separator);
    }

    private void page_updated_cb (Object object, ParamSpec pspec) {
        var page = object as Gtk.StackPage;
        var button = buttons[page];

        update_button (page, button);
    }

