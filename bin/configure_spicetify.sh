#!/bin/bash

set -euo pipefail

repo_dir=$(cd "$(dirname "$0")/.." && pwd)
if command -v spicetify >/dev/null 2>&1; then
    spicetify=$(command -v spicetify)
else
    spicetify="$HOME/.spicetify/spicetify"
fi

if [ ! -x "$spicetify" ]; then
    echo "Spicetify is not installed; run bin/install_spicetify.sh first." >&2
    exit 1
fi

spotify_dir="$(flatpak info --user --show-location com.spotify.Client)/files/extra/share/spotify"
prefs="$HOME/.var/app/com.spotify.Client/config/spotify/prefs"
if [ ! -f "$prefs" ]; then
    echo "Spotify preferences not found. Open Spotify and log in before configuring Spicetify." >&2
    exit 1
fi
if [ ! -w "$spotify_dir" ] || [ ! -w "$spotify_dir/Apps" ]; then
    echo "The user Spotify Flatpak files are not writable: $spotify_dir" >&2
    exit 1
fi

theme_dir="${XDG_CONFIG_HOME:-$HOME/.config}/spicetify/Themes/Steam"
mkdir -p "$theme_dir"
cp "$repo_dir/configs/spicetify/Themes/Steam/color.ini" "$repo_dir/configs/spicetify/Themes/Steam/user.css" "$theme_dir/"

"$spicetify" config spotify_path "$spotify_dir" prefs_path "$prefs" current_theme Steam color_scheme Steam inject_css 1 replace_colors 1
shopt -s nullglob
archives=("$spotify_dir"/Apps/*.spa)
if [ "${#archives[@]}" -gt 0 ]; then
    "$spicetify" backup apply -n
else
    "$spicetify" apply -n
fi
echo "Steam theme applied. Restart Spotify to see it."
