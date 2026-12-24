#!/bin/sh

set -eu

ARCH=$(uname -m)
export ARCH
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/icons/hicolor/scalable/apps/dev.rockorager.monstar.svg
export DESKTOP=/usr/share/applications/dev.rockorager.monstar.desktop
export MAIN_BIN=monstar
export STRACE_BINARY=monstar

# Monstar needs a Wayland display even before the AppImage hooks run, so
# provide one through Xvfb and 12to11 while tracing its dependencies.
XDG_RUNTIME_DIR=$(mktemp -d)
export XDG_RUNTIME_DIR
trap 'rm -rf "$XDG_RUNTIME_DIR"' EXIT

xvfb-run -a sh -ec '
	unset WAYLAND_DISPLAY
	RENDERER=picture 12to11 &
	_12to11_pid=$!
	_kill_12to11() {
		kill "$_12to11_pid" 2>/dev/null || true
		wait "$_12to11_pid" 2>/dev/null || true
	}
	trap _kill_12to11 EXIT
	n=0
	while :; do
		for s in "$XDG_RUNTIME_DIR"/wayland-*; do
			[ -S "$s" ] || continue
			export WAYLAND_DISPLAY="${s##*/}"
			break
		done
		if [ -n "${WAYLAND_DISPLAY-}" ]; then
			break
		elif [ "$n" -ge 10 ]; then
			echo "12to11 did not start" >&2
			exit 1
		fi
		n=$((n + 1))
		sleep 0.1
	done
	"$@"
' sh quick-sharun \
	/usr/bin/monstar \
	/usr/bin/12to11 \
	/usr/share/monstar \
	/usr/share/terminfo/m \
	/usr/share/licenses/monstar

# Desktop menus may hide the entry when monstar is absent from the host PATH.
sed -i '/^TryExec=/d' ./AppDir/dev.rockorager.monstar.desktop
test -s ./AppDir/share/terminfo/m/monstar
test -s ./AppDir/share/licenses/monstar/LICENSE
test -d ./AppDir/share/monstar/themes
quick-sharun --make-appimage

# Verify a real PTY and the bundled terminal database in the child shell.
# Unset Wayland variables so the AppImage test uses its 12to11 X11 fallback.
unset TERMINFO WAYLAND_DISPLAY XDG_SESSION_TYPE
DISABLE_AUTO_UPDATES=1 quick-sharun --test ./dist/*.AppImage -e /bin/sh -ec '
	test -t 0
	test "$TERM" = monstar
	test -s "$TERMINFO/m/monstar"
	infocmp -A "$TERMINFO" "$TERM" > "$XDG_RUNTIME_DIR/monstar.info"
	exec sleep 30
'
test -s "$XDG_RUNTIME_DIR/monstar.info"
