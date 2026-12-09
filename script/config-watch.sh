#!/usr/bin/env bash
# Copy the repo's plain config files into ~/.config on every save, so an edit
# shows up without a rebuild; Hyprland and niri reload their config by
# themselves. A rebuild puts the repo's version back.
#
# Only files the repo keeps as they are go here: zed and ghostty configs are
# generated from Nix, so they change only on a rebuild.
set -eu

repo="$(cd "$(dirname "$0")/.." && pwd)"
hypr="$repo/modules/aspects/wayland/hyprland"
niri="$repo/modules/aspects/wayland/niri"

# sync <src> <dst>: write src into dst, if this host installs dst at all
sync() {
  [ -e "$2" ] || return 0
  if cat "$1" >"$2"; then
    echo "copied $1 -> $2"
  else
    echo "failed to copy $1 -> $2" >&2
  fi
}

sync "$hypr/hyprland.lua" "$HOME/.config/hypr/hyprland.lua"
sync "$niri/niri_config.kdl" "$HOME/.config/niri/config.kdl"

# watch the directories: editors save by renaming a new file over the old one
nix shell nixpkgs#inotify-tools -c inotifywait -m -q -e close_write,moved_to --format %w%f "$hypr/" "$niri/" |
  while read -r path; do
    case "$path" in
    "$hypr/hyprland.lua") sync "$path" "$HOME/.config/hypr/hyprland.lua" ;;
    "$niri/niri_config.kdl") sync "$path" "$HOME/.config/niri/config.kdl" ;;
    esac
  done
