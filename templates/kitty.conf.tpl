# omakeb — kitty configuration, rendered from the active theme.
# Managed by omakeb-theme-set. Edits are overwritten when the theme changes.
#
# We generate this rather than accept a theme-shipped kitty.conf, and upstream
# refuses one for the same reason: a kitty config can set `shell` and `launch`,
# so a "theme" would be arbitrary code running in every terminal.
#
# No symbol_map for the Nerd Font ranges: kitty falls back through fontconfig,
# and install/50-fonts.sh drops in the snippet that makes the symbol face the
# global fallback.
font_family      JetBrains Mono
bold_font        auto
italic_font      auto
bold_italic_font auto
font_size        11.0

window_padding_width 8
hide_window_decorations yes
confirm_os_window_close 0

enable_audio_bell no
scrollback_lines 10000
cursor_shape beam
cursor_blink_interval 0

tab_bar_edge bottom
tab_bar_style powerline
tab_powerline_style slanted

# Start in the splits layout, where a new pane splits the focused one. stack is
# there for zoom: kitty_mod+enter toggles between it and splits.
enabled_layouts splits,stack

# --- keybindings --------------------------------------------------------------
# kitty_mod is ctrl+shift. omakeb-menu-keybindings (SUPER+K) lists every `map`
# line that has a `#:` description directly above it, here and in
# ~/.config/omakeb/kitty.conf. kitty calls a split pane a "window".
#
# The split keys follow Ghostty, and each split opens in the focused pane's
# directory. vsplit puts the new pane beside the old one, hsplit puts it below.
# They take over kitty_mod+o (pass selection to a program) and kitty_mod+e
# (open a URL by hint). The rest restate kitty's defaults.
# None of these chords is bound in Hyprland, which would see them first.

#: New split pane to the right
map kitty_mod+o launch --location=vsplit --cwd=current
#: New split pane below
map kitty_mod+e launch --location=hsplit --cwd=current
#: Close split pane
map kitty_mod+w close_window
#: Zoom split pane (toggle)
map kitty_mod+enter toggle_layout stack

#: Focus split pane to the left
map ctrl+alt+left neighboring_window left
#: Focus split pane to the right
map ctrl+alt+right neighboring_window right
#: Focus split pane above
map ctrl+alt+up neighboring_window up
#: Focus split pane below
map ctrl+alt+down neighboring_window down

#: Move split pane left
map kitty_mod+alt+left move_window left
#: Move split pane right
map kitty_mod+alt+right move_window right
#: Move split pane up
map kitty_mod+alt+up move_window up
#: Move split pane down
map kitty_mod+alt+down move_window down

#: Make split pane narrower
map ctrl+super+shift+left resize_window narrower 3
#: Make split pane wider
map ctrl+super+shift+right resize_window wider 3
#: Make split pane taller
map ctrl+super+shift+up resize_window taller 3
#: Make split pane shorter
map ctrl+super+shift+down resize_window shorter 3
#: Reset split pane sizes
map ctrl+super+shift+equal resize_window reset

#: New tab
map kitty_mod+t new_tab
#: Close tab
map kitty_mod+q close_tab
#: Next tab
map kitty_mod+right next_tab
#: Previous tab
map kitty_mod+left previous_tab
#: Move tab forward
map kitty_mod+. move_tab_forward
#: Move tab backward
map kitty_mod+, move_tab_backward
#: Rename tab
map kitty_mod+alt+t set_tab_title

background            {{ background }}
foreground            {{ foreground }}
selection_background  {{ selection_background }}
selection_foreground  {{ selection_foreground }}
cursor                {{ cursor }}
cursor_text_color     {{ background }}
url_color             {{ accent }}
active_border_color   {{ accent }}
inactive_border_color {{ omakeb_surface }}

active_tab_background   {{ accent }}
active_tab_foreground   {{ background }}
inactive_tab_background {{ omakeb_surface }}
inactive_tab_foreground {{ omakeb_muted }}

color0  {{ color0 }}
color8  {{ color8 }}
color1  {{ color1 }}
color9  {{ color9 }}
color2  {{ color2 }}
color10 {{ color10 }}
color3  {{ color3 }}
color11 {{ color11 }}
color4  {{ color4 }}
color12 {{ color12 }}
color5  {{ color5 }}
color13 {{ color13 }}
color6  {{ color6 }}
color14 {{ color14 }}
color7  {{ color7 }}
color15 {{ color15 }}

# Your own settings, loaded last so they win: ~/.config/omakeb/kitty.conf,
# seeded once by install/60-config.sh and never overwritten. The pattern is
# relative to ~/.config/kitty/ because globinclude needs a relative one, and a
# missing file is skipped without complaint.
globinclude ../omakeb/kitty.conf
