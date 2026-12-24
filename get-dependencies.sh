#!/bin/sh
set -eu

arch=$(uname -m)
set --
if [ "$arch" != aarch64 ]; then
	set -- zig
fi

pacman -Syu --needed --noconfirm \
	dbus              \
	fontconfig        \
	freetype2         \
	gawk              \
	harfbuzz          \
	libdrm            \
	libx11            \
	libxcb            \
	libxcursor        \
	libxi             \
	libxkbcommon      \
	libxkbfile        \
	libxpresent       \
	libxrandr         \
	libxshmfence      \
	ncurses           \
	pixman            \
	ttf-dejavu        \
	vulkan-headers    \
	wayland           \
	wayland-protocols \
	"$@"

get-debloated-pkgs --add-common --prefer-nano

patch_file=$PWD/monstar-execve.patch
tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
cd "$tmpdir"

# Arch Linux ARM still packages Zig 0.16. Monstar requires 0.17.
if [ "$arch" = aarch64 ]; then
	zig_version=0.17.1
	zig_dir=zig-aarch64-linux-$zig_version
	zig_sha=a1546d5646eb184437918d6635ca6b762a0e889eac09cef720ee7a1ed3fe7795
	wget "https://ziglang.org/download/$zig_version/$zig_dir.tar.xz"
	printf '%s  %s\n' "$zig_sha" "$zig_dir.tar.xz" | sha256sum -c -
	tar -xJf "$zig_dir.tar.xz"
	export PATH="$tmpdir/$zig_dir:$PATH"
fi

echo "Building Monstar..."
repo=rockorager/monstar
release=$(wget -qO- "https://api.github.com/repos/$repo/releases/latest")
version=$(printf '%s' "$release" | jq -er '.tag_name | ltrimstr("v")')
pkg=monstar-$version-source
sha=$(printf '%s' "$release" | jq -er --arg file "$pkg.tar.gz" '
	.assets[] | select(.name == $file) | .digest | ltrimstr("sha256:")
')
wget "https://github.com/$repo/releases/download/v$version/$pkg.tar.gz"
printf '%s  %s\n' "$sha" "$pkg.tar.gz" | sha256sum -c -
tar -xzf "$pkg.tar.gz"
(
	cd "monstar-$version"
	# Let anylinux.so restore the host HOME for shells and commands.
	patch -Np1 -F0 < "$patch_file"
	zig build --fetch
	DESTDIR=/ zig build --prefix /usr --build-id=sha1 \
		-Doptimize=fast -Dcpu=baseline
	install -Dm644 LICENSE /usr/share/licenses/monstar/LICENSE
)
printf '%s\n' "$version" > ~/version

echo "Building 12to11..."
git clone --depth 1 https://github.com/pkgforge-dev/12to11 ./12to11
make -C ./12to11 PREFIX=/usr DESTDIR=/ ANALYZE=0 EGL=0 install
install -Dm644 ./12to11/COPYING /usr/share/licenses/12to11/COPYING
