#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	dbus             \
	fontconfig       \
	freetype2        \
	gawk             \
	git              \
	harfbuzz         \
	libdrm           \
	libx11           \
	libxcb           \
	libxcursor       \
	libxext          \
	libxfixes        \
	libxi            \
	libxkbcommon     \
	libxkbfile       \
	libxpresent      \
	libxrandr        \
	libxrender       \
	libxshmfence     \
	ncurses          \
	pixman           \
	pkgconf          \
	ttf-dejavu       \
	vulkan-headers   \
	wayland          \
	wayland-protocols \
	zig

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

echo "Building 12to11..."
echo "---------------------------------------------------------------"
git clone https://github.com/pkgforge-dev/12to11 ./12to11 && (
	cd ./12to11
	make PREFIX=/usr DESTDIR=/ ANALYZE=0 EGL=0 install
)

echo "Building Monstar..."
echo "---------------------------------------------------------------"
REPO=https://github.com/rockorager/monstar
VERSION="$(git ls-remote --tags --sort="v:refname" "$REPO" \
	| tail -n1 | sed 's/.*\///; s/\^{}//; s/^v//')"
git clone --branch "v$VERSION" --single-branch --depth 1 "$REPO" ./monstar
echo "$VERSION" > ~/version
(
	cd ./monstar
	# Use libc's execve so hooks like anylinux.so can clean the environment
	# of shell and command children instead of being bypassed by a syscall.
	sed -i 's/_ = linux\.execve(/_ = std.c.execve(/g' src/Pty.zig src/App.zig
	# Drop git metadata so build.zig reports the release version.
	rm -rf .git
	zig build --fetch
	DESTDIR=/ zig build --prefix /usr --build-id=sha1 \
		-Doptimize=fast -Dcpu=baseline
	install -Dm644 LICENSE /usr/share/licenses/monstar/LICENSE
)
