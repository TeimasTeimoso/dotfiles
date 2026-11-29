#!/bin/bash

set -euo pipefail

link_spicetify() {
    local link="$HOME/.local/bin/spicetify"
    mkdir -p "$HOME/.local/bin"
    if [ ! -e "$link" ] && [ ! -L "$link" ]; then
        ln -s "$HOME/.spicetify/spicetify" "$link"
    elif [ ! "$link" -ef "$HOME/.spicetify/spicetify" ]; then
        echo "Not replacing existing $link; use $HOME/.spicetify/spicetify directly." >&2
    fi
}

if [ -x "$HOME/.spicetify/spicetify" ]; then
    link_spicetify
    echo "Spicetify is already installed."
    exit 0
fi
if command -v spicetify >/dev/null 2>&1; then
    echo "Spicetify is already installed."
    exit 0
fi

version=2.46.7
case "$(uname -m)" in
    x86_64)
        target=linux-amd64
        checksum=be73b8c82c445f0d5425ef6044d5d46330fb7a3413d81031225c71bba55bb3e2
        ;;
    *)
        echo "No verified Spicetify release is configured for $(uname -m)." >&2
        exit 1
        ;;
esac

tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT
archive="$tmp_dir/spicetify.tar.gz"
curl -fL "https://github.com/spicetify/cli/releases/download/v${version}/spicetify-${version}-${target}.tar.gz" -o "$archive"
echo "$checksum  $archive" | sha256sum -c -
mkdir -p "$HOME/.spicetify"
tar -xzf "$archive" -C "$HOME/.spicetify"
link_spicetify
"$HOME/.spicetify/spicetify" --version
