#!/bin/sh
set -eu

# Weston provides the Wayland display for dependency tracing and the test.
pacman -Syu --needed --noconfirm ncurses ttf-dejavu weston
make-aur-package monstar-bin
get-debloated-pkgs --add-common --prefer-nano
