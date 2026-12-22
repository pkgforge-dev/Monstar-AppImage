#!/bin/sh
set -eu

ARCH=$(uname -m)
VERSION=$(pacman -Q monstar-bin | awk '{print $2; exit}')
VERSION=${VERSION#*:}
: "${VERSION:?missing monstar-bin version}"
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS=self-updater.hook
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/dev.rockorager.monstar.svg
export DESKTOP=/usr/share/applications/dev.rockorager.monstar.desktop
export MAIN_BIN=monstar
export STRACE_BINARY=monstar

# Monstar requires Wayland even when quick-sharun supplies Xvfb.
XDG_RUNTIME_DIR=$(mktemp -d)
export XDG_RUNTIME_DIR WAYLAND_DISPLAY=wayland-monstar
weston --no-config --backend=headless --renderer=pixman --idle-time=0 \
	--socket="$WAYLAND_DISPLAY" &
weston_pid=$!
trap 'kill "$weston_pid" 2>/dev/null || true; wait "$weston_pid" || true; rm -rf "$XDG_RUNTIME_DIR"' EXIT
for attempt in 1 2 3 4 5; do
	[ ! -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ] || break
	kill -0 "$weston_pid"
	sleep 1
done
test -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY"

quick-sharun /usr/bin/monstar \
	/usr/share/monstar \
	/usr/share/terminfo/m \
	/usr/share/licenses/monstar-bin

# Desktop menus may hide the entry when monstar is absent from the host PATH.
sed -i '/^TryExec=/d' ./AppDir/dev.rockorager.monstar.desktop
test -s ./AppDir/share/terminfo/m/monstar
test -s ./AppDir/share/licenses/monstar-bin/LICENSE
test -d ./AppDir/share/monstar/themes
quick-sharun --make-appimage

# Verify a real PTY and the bundled terminal database in the child shell.
unset TERMINFO
DISABLE_AUTO_UPDATES=1 quick-sharun --test ./dist/*.AppImage -e /bin/sh -ec '
	test -t 0
	test "$TERM" = monstar
	test -s "$TERMINFO/m/monstar"
	infocmp -A "$TERMINFO" "$TERM" > "$XDG_RUNTIME_DIR/monstar.info"
	exec sleep 30
'
test -s "$XDG_RUNTIME_DIR/monstar.info"
