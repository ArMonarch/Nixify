#!/usr/bin/env bash
# Copy hyprland.lua into ~/.config/hypr on every save; Hyprland reloads it.
set -eu

dir="$(dirname "$0")/../modules/aspects/wayland/hyprland"
dst="$HOME/.config/hypr/hyprland.lua"

cat "$dir/hyprland.lua" >"$dst"

# watch the directory: editors save by renaming a new file over the old one
nix shell nixpkgs#inotify-tools -c inotifywait -m -q -e close_write,moved_to --format %f "$dir" |
  while read -r file; do
    [ "$file" = hyprland.lua ] && cat "$dir/hyprland.lua" >"$dst" && echo "copied hyprland.lua"
  done
