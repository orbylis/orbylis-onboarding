/*-
 * Copyright 2020 elementary, Inc. (https://elementary.io)
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

public class Onboarding.StyleView : AbstractOnboardingView {
    public StyleView () {
        Object (
            view_name: "style",
            description: _("Make it your own by choosing a visual style and accent color. Apps may override these with their own look."),
            icon_name: "preferences-desktop-theme",
            title: _("Choose Your Look")
        );
    }

    construct {
        var prefer_default_card = new DesktopPreview ();
        prefer_default_card.add_css_class ("prefer-default");

        var prefer_default_radio = new Gtk.CheckButton () {
            accessible_role = RADIO
        };
        prefer_default_radio.add_css_class ("image-button");

        var default_label = new Gtk.Label (_("Default"));

        var prefer_default_grid = new Gtk.Grid ();
        prefer_default_grid.attach (prefer_default_card, 0, 0);
        prefer_default_grid.attach (default_label, 0, 1);
        prefer_default_grid.set_parent (prefer_default_radio);

        prefer_default_radio.update_property_value (
            {LABEL, DESCRIPTION},
            {_("Style"), default_label.label}
        );

        var prefer_dark_card = new DesktopPreview ();
        prefer_dark_card.add_css_class ("prefer-dark");

        var prefer_dark_radio = new Gtk.CheckButton () {
            accessible_role = RADIO,
            group = prefer_default_radio
        };
        prefer_dark_radio.add_css_class ("image-button");

        var dark_label = new Gtk.Label (_("Dark"));

        var prefer_dark_grid = new Gtk.Grid ();
        prefer_dark_grid.attach (prefer_dark_card, 0, 0);
        prefer_dark_grid.attach (dark_label, 0, 1);
        prefer_dark_grid.set_parent (prefer_dark_radio);

        prefer_dark_radio.update_property_value (
            {LABEL, DESCRIPTION},
            {_("Style"), dark_label.label}
        );

        var prefer_scheduled_card = new DesktopPreview ();
        prefer_scheduled_card.add_css_class ("prefer-scheduled");

        var prefer_scheduled_radio = new Gtk.CheckButton () {
            accessible_role = RADIO,
            group = prefer_default_radio
        };
        prefer_scheduled_radio.add_css_class ("image-button");

        var prefer_scheduled_label = new Gtk.Label (_("Sunset to Sunrise")) {
            justify = CENTER,
            wrap = true
        };

        var prefer_scheduled_grid = new Gtk.Grid ();
        prefer_scheduled_grid.attach (prefer_scheduled_card, 0, 0);
        prefer_scheduled_grid.attach (prefer_scheduled_label, 0, 1);
        prefer_scheduled_grid.set_parent (prefer_scheduled_radio);

        prefer_scheduled_radio.update_property_value (
            {LABEL, DESCRIPTION},
            {_("Style"), prefer_scheduled_label.label}
        );

        var color_scheme_box = new Granite.Box (HORIZONTAL, HALF);
        color_scheme_box.append (prefer_default_radio);
        color_scheme_box.append (prefer_dark_radio);
        color_scheme_box.append (prefer_scheduled_radio);

        var accent_box = new Granite.Box (HORIZONTAL, HALF) {
            halign = CENTER
        };

        Granite.AccentColor[] colors = {
            BLUE,
            TEAL,
            GREEN,
            YELLOW,
            ORANGE,
            RED,
            PINK,
            PURPLE,
            BROWN,
            GRAY,
            LATTE,
            AUTOMATIC
        };
        foreach (unowned var color in colors) {
            accent_box.append (new PrefersAccentColorButton (color));
        }

        custom_bin.child_spacing = DOUBLE;

        // Absent with an older settings daemon, which then has nothing to choose
        var interface_settings = new GLib.Settings ("io.elementary.settings-daemon.interface");
        if (interface_settings.settings_schema.has_key ("theme")) {
            var theme_actions = new SimpleActionGroup ();
            theme_actions.add_action (interface_settings.create_action ("theme"));

            // The previews below are drawn in the theme picked here, so there is one set of them
            var theme_box = new Gtk.Box (HORIZONTAL, 0) {
                halign = CENTER
            };
            theme_box.add_css_class ("linked");
            theme_box.append (create_theme_button ("watson", "Watson"));
            theme_box.append (create_theme_button ("stained-glass", _("Stained Glass")));
            if (offers_theme (interface_settings, "tokyo")) {
                theme_box.append (create_theme_button ("tokyo", _("Tokyo")));
            }
            theme_box.insert_action_group ("theme", theme_actions);
            theme_box.update_property_value ({LABEL}, {_("Theme")});
            custom_bin.append (theme_box);

            DesktopPreview[] previews = { prefer_default_card, prefer_dark_card, prefer_scheduled_card };
            ulong handler = interface_settings.changed["theme"].connect (() => {
                show_theme (previews, interface_settings.get_string ("theme"));
            });
            destroy.connect (() => interface_settings.disconnect (handler));
            show_theme (previews, interface_settings.get_string ("theme"));
        }

        custom_bin.append (color_scheme_box);
        custom_bin.append (accent_box);

        var background_settings = new Settings ("org.gnome.desktop.background");

        // A theme brings its own wallpaper, so the cards follow the picture
        var background_provider = new Gtk.CssProvider ();
        Gtk.StyleContext.add_provider_for_display (
            Gdk.Display.get_default (),
            background_provider,
            Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        );
        ulong background_handler = background_settings.changed["picture-uri"].connect (() => {
            show_background (background_provider, background_settings.get_string ("picture-uri"));
        });
        destroy.connect (() => background_settings.disconnect (background_handler));
        show_background (background_provider, background_settings.get_string ("picture-uri"));

        var settings = new GLib.Settings ("io.elementary.settings-daemon.prefers-color-scheme");

        if (settings.get_string ("prefer-dark-schedule") == "sunset-to-sunrise") {
            prefer_scheduled_radio.active = true;
        } else if (settings.get_string ("color-scheme") == "prefer-dark") {
            prefer_dark_radio.active = true;
        } else {
            prefer_default_radio.active = true;
        }

        prefer_default_radio.toggled.connect (() => {
            settings.set_string ("color-scheme", "no-preference");
            settings.set_string ("prefer-dark-schedule", "disabled");
        });

        prefer_dark_radio.toggled.connect (() => {
            settings.set_string ("color-scheme", "prefer-dark");
            settings.set_string ("prefer-dark-schedule", "disabled");
        });

        prefer_scheduled_radio.toggled.connect (() => {
            settings.set_string ("color-scheme", "no-preference");
            settings.set_string ("prefer-dark-schedule", "sunset-to-sunrise");
        });
    }

    // Whether the settings daemon offers a theme: an older one knows fewer
    private static bool offers_theme (GLib.Settings settings, string theme) {
        var range = settings.settings_schema.get_key ("theme").get_range ();
        string kind;
        Variant values;
        range.get ("(sv)", out kind, out values);
        return kind == "enum" && theme in values.get_strv ();
    }

    private static void show_background (Gtk.CssProvider background_provider, string background_uri) {
        if (!File.new_for_uri (background_uri).query_exists ()) {
            return;
        }

        background_provider.load_from_string (
            """
            desktop-preview {
                background-image: url("%s");
            }

            desktop-preview.prefer-dark {
                background-image:
                    linear-gradient(
                        to bottom,
                        color-mix(in srgb, black 45%%, transparent),
                        color-mix(in srgb, black 45%%, transparent)
                    ),
                    url("%s");
            }

            desktop-preview.prefer-scheduled {
                background-image:
                    linear-gradient(
                        120deg,
                        transparent 50%%,
                        color-mix(in srgb, black 45%%, transparent) 51%%
                    ),
                    url("%s");
            }
            """.printf (background_uri, background_uri, background_uri)
        );
    }

    private Gtk.ToggleButton create_theme_button (string theme, string name) {
        return new Gtk.ToggleButton.with_label (name) {
            action_name = "theme.theme",
            action_target = new Variant.string (theme),
            width_request = 130
        };
    }

    private static void show_theme (DesktopPreview[] previews, string theme) {
        foreach (var preview in previews) {
            if (theme == "stained-glass") {
                preview.add_css_class ("glass");
            } else {
                preview.remove_css_class ("glass");
            }

            if (theme == "tokyo") {
                preview.add_css_class ("tokyo");
            } else {
                preview.remove_css_class ("tokyo");
            }
        }
    }

    private class DesktopPreview : Gtk.Widget {
        class construct {
            set_css_name ("desktop-preview");
            set_layout_manager_type (typeof (Gtk.BinLayout));
        }

        construct {
            add_css_class (Granite.CssClass.CARD);

            // A window with a sidebar and a header bar, the parts a theme changes
            var sidebar = new Gtk.Box (HORIZONTAL, 0);
            sidebar.add_css_class ("sidebar");

            var header = new Gtk.Box (HORIZONTAL, 0);
            header.add_css_class ("header");

            var content = new Gtk.Box (HORIZONTAL, 0) {
                vexpand = true
            };
            content.add_css_class ("content");

            var column = new Gtk.Box (VERTICAL, 0) {
                hexpand = true
            };
            column.append (header);
            column.append (content);

            var window = new Gtk.Box (HORIZONTAL, 0) {
                halign = CENTER,
                valign = CENTER
            };
            window.add_css_class ("preview-window");
            window.append (sidebar);
            window.append (column);
            window.set_parent (this);

            var dock = new Gtk.Box (HORIZONTAL, 0) {
                halign = CENTER,
                valign = END
            };
            dock.add_css_class ("preview-dock");
            dock.set_parent (this);
        }

        ~DesktopPreview () {
            while (get_first_child () != null) {
                get_first_child ().unparent ();
            }
        }
    }

    private class PrefersAccentColorButton : Gtk.CheckButton {
        public Granite.AccentColor color { get; construct; }

        private static SimpleActionGroup action_group;

        public PrefersAccentColorButton (Granite.AccentColor color) {
            Object (color: color);
        }

        static construct {
            var interface_settings = new GLib.Settings ("io.elementary.settings-daemon.interface");
            action_group = new SimpleActionGroup ();
            action_group.add_action (interface_settings.create_action ("accent-color"));
        }

        construct {
            tooltip_text = color.to_name ();
            if (color == AUTOMATIC) {
                tooltip_text = _("Automatic based on wallpaper");
            }

            insert_action_group ("interface", action_group);

            var action_target_string = color.to_css_class ();
            action_target_string = action_target_string.replace ("teal", "mint");

            action_target = new Variant.string (action_target_string);
            action_name = "interface.accent-color";

            accessible_role = Gtk.AccessibleRole.RADIO;
            add_css_class (Granite.CssClass.ACCENT);
            add_css_class (color.to_css_class ());

            update_property_value (
                {LABEL},
                {_("accent color")}
            );
        }
    }
}
