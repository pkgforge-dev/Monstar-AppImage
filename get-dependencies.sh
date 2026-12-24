#!/bin/sh
set -eu

ARCH=$(uname -m)

pacman -Syu --needed --noconfirm \
	fontconfig   \
	freetype2    \
	gawk         \
	harfbuzz     \
	libdrm       \
	libx11       \
	libxcb       \
	libxcursor   \
	libxi        \
	libxkbcommon \
	libxkbfile   \
	libxpresent  \
	libxrandr    \
	libxshmfence \
	ncurses      \
	pixman       \
	ttf-dejavu   \
	wayland

get-debloated-pkgs --add-common --prefer-nano

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
cd "$tmpdir"

echo "Installing Monstar..."
repo=rockorager/monstar
release=$(wget -qO- "https://api.github.com/repos/$repo/releases/latest")
version=$(printf '%s' "$release" | jq -er '.tag_name | ltrimstr("v")')
pkg=monstar-$version-$ARCH-linux
sha=$(printf '%s' "$release" | jq -er --arg file "$pkg.tar.gz" '
	.assets[] | select(.name == $file) | .digest | ltrimstr("sha256:")
')
wget "https://github.com/$repo/releases/download/v$version/$pkg.tar.gz"
printf '%s  %s\n' "$sha" "$pkg.tar.gz" | sha256sum -c -
tar -xzf "$pkg.tar.gz"
cp -r "$pkg/bin" "$pkg/share" /usr/
install -Dm644 "$pkg/LICENSE" /usr/share/licenses/monstar/LICENSE
printf '%s\n' "$version" > ~/version

echo "Building 12to11..."
git clone --depth 1 https://github.com/pkgforge-dev/12to11 ./12to11
make -C ./12to11 PREFIX=/usr DESTDIR=/ ANALYZE=0 EGL=0 install
install -Dm644 ./12to11/COPYING /usr/share/licenses/12to11/COPYING
