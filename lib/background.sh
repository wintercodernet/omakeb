#!/bin/bash
# Desktop backgrounds: where they come from, which one is chosen, and how
# hyprpaper is told.
#
#   $OMAKEB_PATH/backgrounds/          ours, shipped (credits in README.md there)
#   $OMAKEB_CONFIG/backgrounds/        the user's own; drop images in
#   <theme-dir>/backgrounds/           a theme's artwork, if it carries any
#   $OMAKEB_STATE/current/background   symlink to the chosen image
#
# THE CHOICE IS THE SYMLINK, AND hyprpaper.conf IS DERIVED FROM IT. hyprpaper
# reads its config once, at start. Every change goes through
# background_write_conf, which names the chosen image in hyprpaper.conf, and
# the running hyprpaper is then RESTARTED to read it — never told over IPC.
#
# hyprpaper 0.8 moved its IPC to hyprwire, and hyprctl still speaks the old
# text protocol. `hyprctl hyprpaper preload` answers "invalid hyprpaper
# request"; `hyprctl hyprpaper wallpaper` is worse: it segfaults hyprpaper and
# leaves hyprctl spinning at full CPU, forever. omakeb-theme-set calls this on
# every switch, so a theme change hung before it reached its reload step and
# kitty, waybar and mako kept the old colours. A restart costs a frame of
# misc:background_color and works on every hyprpaper version.
#
# shellcheck shell=bash

OMAKEB_BACKGROUND_DEFAULT="$OMAKEB_PATH/backgrounds/roman-orion.jpg"

# background_is_image <path> — a regular file with an extension hyprpaper reads.
# The directories hold a README too, and a picker that offers it gets a blank
# desktop and an error from hyprpaper.
background_is_image() {
  [[ -f $1 ]] || return 1
  case "${1,,}" in
    *.jpg|*.jpeg|*.png|*.webp|*.jxl) return 0 ;;
  esac
  return 1
}

# background_list — every background on offer, one path per line: the user's,
# then every installed theme's, then ours. Within a directory, sorted.
background_list() {
  local dir f
  for dir in "$OMAKEB_CONFIG/backgrounds" \
             "$OMAKEB_CONFIG/themes"/*/backgrounds \
             "$OMAKEB_PATH/themes"/*/backgrounds \
             "$OMAKEB_PATH/backgrounds"; do
    [[ -d $dir ]] || continue
    for f in "$dir"/*; do
      background_is_image "$f" && printf '%s\n' "$f"
    done
  done
}

# background_find <path|name> — a path as given, or a name looked up in
# background_list by file name with or without its extension. First match wins,
# which is the user's own over a theme's over ours.
background_find() {
  local want=$1 f base
  if [[ $want == */* ]]; then
    background_is_image "$want" || return 1
    readlink -f -- "$want"
    return 0
  fi
  while IFS= read -r f; do
    base=$(basename "$f")
    if [[ $base == "$want" || ${base%.*} == "$want" ]]; then
      printf '%s\n' "$f"
      return 0
    fi
  done < <(background_list)
  return 1
}

# background_current — the chosen image's real path, or nothing if none is
# chosen or the chosen file has since gone. Always exits 0.
background_current() {
  local link="$OMAKEB_STATE/current/background" target
  [[ -L $link ]] || return 0
  target=$(readlink -f -- "$link" 2>/dev/null) || return 0
  background_is_image "$target" && printf '%s\n' "$target"
  return 0
}

# background_record <path> — make <path> the chosen background.
background_record() {
  mkdir -p "$OMAKEB_STATE/current"
  ln -sfn "$1" "$OMAKEB_STATE/current/background"
}

# background_write_conf — hyprpaper.conf for the chosen background, or for
# none (misc:background_color is then the desktop).
#
# The real path is written, not the symlink: hyprpaper picks the decoder from
# the file name, and the link has no extension. A '#' in it is doubled, because
# hyprlang ends the line at an unescaped one (see templates/hyprland-colors.conf.tpl)
# and the wallpaper would silently become a truncated path.
#
# Sets BACKGROUND_CONF_CHANGED when the file's content changed, so
# background_apply restarts hyprpaper only when it has something new to read.
background_write_conf() {
  local config_home="${XDG_CONFIG_HOME:-$HOME/.config}" current conf before
  conf="$config_home/hypr/hyprpaper.conf"
  before=$(cksum < "$conf" 2>/dev/null || true)
  current=$(background_current)
  {
    echo "# Managed by omakeb. Edits are overwritten on update."
    echo "# Change the background with omakeb-background-set, or SUPER+SPACE → Style."
    echo "ipc = on"
    echo "splash = false"
    if [[ -n $current ]]; then
      echo
      echo "wallpaper {"
      echo "    monitor ="
      echo "    path = ${current//#/##}"
      echo "    fit_mode = cover"
      echo "}"
    fi
  } | write_file "$conf" 0644
  BACKGROUND_CONF_CHANGED=
  [[ $(cksum < "$conf" 2>/dev/null || true) == "$before" ]] || BACKGROUND_CONF_CHANGED=1
}

# background_apply — show the chosen background now, by restarting hyprpaper
# when background_write_conf changed its config, or starting it if it is not
# running. Through systemd when systemd runs it, as lib/units.sh prefers. A
# failure is reported and ignored: with no compositor the config written above
# takes over at hyprpaper's next start.
background_apply() {
  [[ -n ${HYPRLAND_INSTANCE_SIGNATURE:-} ]] || return 0
  if [[ -n ${BACKGROUND_CONF_CHANGED:-} ]]; then
    service_restart hyprpaper.service hyprpaper >/dev/null 2>&1 ||
      log_warn "hyprpaper did not restart; the background applies at its next start"
  else
    pgrep -x hyprpaper >/dev/null 2>&1 ||
      service_up hyprpaper.service hyprpaper >/dev/null 2>&1 || true
  fi
}
