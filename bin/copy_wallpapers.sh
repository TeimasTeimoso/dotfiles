#!/bin/bash

mkdir -p "$HOME/Pictures" &&
    cp -R "$(dirname "$0")/../images/wallpapers" "$HOME/Pictures/"
