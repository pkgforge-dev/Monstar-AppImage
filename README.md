<div align="center">

# Monstar-AppImage

[![GitHub Downloads](https://img.shields.io/github/downloads/sorubedo/Monstar-AppImage/total?logo=github&label=Downloads)](https://github.com/sorubedo/Monstar-AppImage/releases/latest)
[![Build](https://github.com/sorubedo/Monstar-AppImage/actions/workflows/appimage.yml/badge.svg)](https://github.com/sorubedo/Monstar-AppImage/actions/workflows/appimage.yml)
[![Latest Release](https://img.shields.io/github/v/release/sorubedo/Monstar-AppImage)](https://github.com/sorubedo/Monstar-AppImage/releases/latest)

<img src="https://raw.githubusercontent.com/rockorager/monstar/v1.5.0/dist/dev.rockorager.monstar.svg" alt="Monstar" width="128">

[Download for x86_64](https://github.com/sorubedo/Monstar-AppImage/releases/latest) · [Upstream](https://github.com/rockorager/monstar) · [Configuration](https://github.com/rockorager/monstar#configuration)

</div>

Unofficial AppImage of Monstar, a Wayland terminal emulator built on libghostty.
**A Wayland session is required.** Monstar uses CPU rendering by default.

This package uses the upstream-maintained [monstar-bin](https://aur.archlinux.org/packages/monstar-bin)
AUR package and [quick-sharun](https://github.com/pkgforge-dev/Anylinux-AppImages/blob/main/useful-tools/quick-sharun.sh).
It includes the runtime libraries, color schemes and `monstar` terminfo entry.
[uruntime](https://github.com/VHSgunzo/uruntime) lets it run without FUSE.

Monstar reads `$XDG_CONFIG_HOME/monstar/config`, normally `~/.config/monstar/config`.
Use `-e` to launch a command, for example `./Monstar*.AppImage -e fish --login`.

GitHub Actions builds the stable package on Mondays at 07:00 UTC and on demand.
The built-in updater asks before enabling update checks and uses
[AppImageUpdate](https://github.com/pkgforge-dev/AppImageUpdate) for delta updates.
Set `DISABLE_AUTO_UPDATES=1` to skip the updater.
