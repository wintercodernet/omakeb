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

# Start in the splits layout, where a new pane splits the focused one instead
# of being arranged by the layout. kitty_mod+l still cycles to the others.
enabled_layouts splits,stack,fat,grid,horizontal,tall,vertical

# --- keybindings --------------------------------------------------------------
# kitty_mod is ctrl+shift. Apart from the three split bindings, these restate
# kitty's own defaults. They are spelled out so omakeb-menu-keybindings
# (SUPER+K) can list them: it reads every `map` line that has a `#:`
# description directly above it. kitty calls a split pane a "window".
#
# The split keys follow iTerm (d beside, alt+d below) because letters sit in
# the same place on every layout, unlike \ or -; kitty_mod+minus is also taken
# by font size. Each split opens in the focused pane's directory.
# vsplit puts the new pane beside the old one, hsplit puts it below.

#: New split pane (along the longer side)
map kitty_mod+enter launch --location=split --cwd=current
#: New split pane to the right
map kitty_mod+d launch --location=vsplit --cwd=current
#: New split pane below
map kitty_mod+alt+d launch --location=hsplit --cwd=current
#: Close split pane
map kitty_mod+w close_window
#: Focus next split pane
map kitty_mod+] next_window
#: Focus previous split pane
map kitty_mod+[ previous_window
#: Move split pane forward
map kitty_mod+f move_window_forward
#: Move split pane backward
map kitty_mod+b move_window_backward
#: Move split pane to the top
map kitty_mod+` move_window_to_top
#: Resize split pane
map kitty_mod+r start_resizing_window
#: Cycle split pane layout
map kitty_mod+l next_layout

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
