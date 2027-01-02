#!/bin/sh
set -eu

ARCH=$(uname -m)
export ARCH
export OUTPATH=./dist
export ADD_HOOKS=self-updater.hook
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/dev.rockorager.monstar.svg
export DESKTOP=/usr/share/applications/dev.rockorager.monstar.desktop
export MAIN_BIN=monstar
export URUNTIME_PRELOAD=1
export USE_HOST_DRIVERS=1

# Dependency tracing runs Monstar before AppRun can source the X11 hook.
XDG_RUNTIME_DIR=$(mktemp -d)
export XDG_RUNTIME_DIR XDG_SESSION_TYPE=x11 WAYLAND_DISPLAY=
unset WAYLAND_SOCKET
trap 'rm -rf "$XDG_RUNTIME_DIR"' EXIT
xvfb-run -d -w 0.5 -- sh -ec '
	. ./AppDir/bin/x11-compat.hook
	export STRACE_BINARY=monstar
	export STRACE_FLAGS="-e /usr/bin/touch $XDG_RUNTIME_DIR/traced"
	quick-sharun \
		/usr/bin/monstar \
		/usr/share/monstar \
		/usr/share/terminfo/m \
		/usr/share/licenses/monstar \
		/usr/bin/12to11 \
		/usr/share/licenses/12to11
	test -f "$XDG_RUNTIME_DIR/traced"
'

# Desktop menus may hide the entry when monstar is absent from the host PATH.
sed -i '/^TryExec=/d' ./AppDir/dev.rockorager.monstar.desktop
test -s ./AppDir/share/terminfo/m/monstar
test -s ./AppDir/share/licenses/monstar/LICENSE
test -d ./AppDir/share/monstar/themes
quick-sharun --make-appimage

# The child shell must see the host HOME even in portable mode.
set -- ./dist/*.AppImage
test "$#" -eq 1
mkdir "$1.home"
trap 'rm -rf "$XDG_RUNTIME_DIR" "$1.home"' EXIT

# Verify a real PTY and the bundled terminal database in the child shell.
unset REAL_HOME TERMINFO
DISABLE_AUTO_UPDATES=1 quick-sharun --test ./dist/*.AppImage -e /bin/sh -ec '
	test -t 0
	test "$HOME" = "$REAL_HOME"
	test "$TERM" = monstar
	test -s "$TERMINFO/m/monstar"
	infocmp -A "$TERMINFO" "$TERM" > "$XDG_RUNTIME_DIR/monstar.info"
	exec sleep 30
'
test -s "$XDG_RUNTIME_DIR/monstar.info"
