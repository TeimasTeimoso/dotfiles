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

echo "Copying configuration files..."
bash bin/copy_configs.sh configs

echo "Copying wallpapers..."
bash bin/copy_wallpapers.sh

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    hyprctl reload
fi

echo "Setup completed successfully."
