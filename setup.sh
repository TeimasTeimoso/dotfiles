#!/bin/sh

# Author: Ruben Teimas (@TeimasTeimoso)

set -e

if [ "$(id -u)" -eq 0 ]; then
    echo "Run this script as your regular user, not root." >&2
    exit 1
fi

cd "$(dirname "$0")"

echo "Refreshing repositories and upgrading Fedora packages..."
sudo dnf upgrade -y --refresh

echo "Installing new packages..."
bash bin/install_packages.sh

echo "Installing fonts..."
FONT_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/fonts/dotfiles"
mkdir -p "$FONT_DIR"
cp -R fonts/. "$FONT_DIR/"
fc-cache -f "$FONT_DIR"

echo "Copying configuration files..."
bash bin/copy_configs.sh configs

if [ -f "$HOME/.var/app/com.spotify.Client/config/spotify/prefs" ]; then
    echo "Configuring Spicetify..."
    bash bin/configure_spicetify.sh
else
    echo "Open Spotify and log in, then run bash bin/configure_spicetify.sh to apply the theme."
fi

echo "Copying wallpapers..."
mkdir -p "$HOME/Pictures"
cp -R images/wallpapers "$HOME/Pictures/"

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    hyprctl reload
fi

echo "Setup completed successfully."
