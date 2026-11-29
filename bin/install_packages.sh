#!/bin/bash

# Author: Ruben Teimas (@TeimasTeimoso)

# Install essential packages for my Fedora setup
set -euo pipefail

########################### Variables ##########################

ESSENTIALS=(
    git
    curl
    wget
    zsh
    htop
    fastfetch
    fontconfig
    nmtui
    kitty
    hyprland
    hyprlock
    hypridle
    hyprpaper
    hyprlauncher
    hyprland-guiutils
    swayosd
    waybar
    grim
    slurp
    wl-clipboard
    hyprshot
    flatpak
    dunst
    brightnessctl
    playerctl
    libnotify
    xdg-desktop-portal-hyprland
)

DEVELOPMENT_TOOLS=(
    gcc
    code
    podman
    podman-compose
    golang
)

FLATPAK_APPS=(
    com.bitwarden.desktop
    com.spotify.Client
    io.github.seadve.Kooha
)

########################## Functions ##########################

check_installed() {
    echo "🔍 Verifying installed packages:"
    local type="$1"
    shift
    local pkg
    local missing=0
    for pkg in "$@"; do
        if [ "$type" = "rpm" ]; then
            if rpm -q --whatprovides "$pkg" >/dev/null 2>&1; then
                echo "✅ $pkg is installed"
            else
                echo "❌ $pkg is NOT installed"
                missing=1
            fi
        elif [ "$type" = "flatpak" ]; then
            if flatpak info --user "$pkg" >/dev/null 2>&1; then
                echo "✅ $pkg is installed"
            else
                echo "❌ $pkg is NOT installed"
                missing=1
            fi
        else
            echo "Unknown package type: $type"
            return 1
        fi
    done
    return "$missing"
}

########################## main ################################

if [ "$EUID" -eq 0 ]; then
    echo "Run this script as your regular user, not root." >&2
    exit 1
fi

echo "Setting up the Visual Studio Code repository..."
if ! dnf repolist --enabled | awk 'NR > 1 {print $1}' | grep -Fxq code; then
    if [ -e /etc/yum.repos.d/vscode.repo ]; then
        echo "The VS Code repository file exists but the code repository is not enabled. Enable it before continuing." >&2
        exit 1
    fi
    sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc
    sudo tee /etc/yum.repos.d/vscode.repo >/dev/null <<'EOF'
[code]
name=Visual Studio Code
baseurl=https://packages.microsoft.com/yumrepos/vscode
enabled=1
gpgcheck=1
gpgkey=https://packages.microsoft.com/keys/microsoft.asc
EOF
fi

if [[ " ${ESSENTIALS[*]} " == *" hyprland "* ]]; then
    echo "Enabling the Hyprland COPR..."
    sudo dnf copr enable -y lionheartp/Hyprland
    sudo dnf copr enable erikreider/swayosd
fi

# Installing packages
echo "Installing essential packages..."
sudo dnf install -y --refresh --setopt=install_weak_deps=False --exclude=foot "${ESSENTIALS[@]}"
check_installed rpm "${ESSENTIALS[@]}"

echo "Installing development tools..."
sudo dnf install -y "${DEVELOPMENT_TOOLS[@]}"
check_installed rpm "${DEVELOPMENT_TOOLS[@]}"

# Adding Flatpak repos and installing Flatpak apps
echo "Setting up Flatpak repositories and installing applications..."
flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak install --user -y flathub "${FLATPAK_APPS[@]}"
check_installed flatpak "${FLATPAK_APPS[@]}"

echo "Installing Spicetify..."
bash "$(dirname "$0")/install_spicetify.sh"

if [ -d "${ZSH:-$HOME/.oh-my-zsh}" ]; then
    echo "Oh My Zsh is already installed, skipping."
else
    echo "Installing Oh My Zsh..."
    installer=$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)
    RUNZSH=no CHSH=yes KEEP_ZSHRC=yes sh -c "$installer" ""
fi

echo "Package installation completed successfully!"