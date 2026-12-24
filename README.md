<div align="center">

# Monstar-AppImage 🐧

[![GitHub Downloads](https://img.shields.io/github/downloads/pkgforge-dev/Monstar-AppImage/total?logo=github&label=GitHub%20Downloads)](https://github.com/pkgforge-dev/Monstar-AppImage/releases/latest)
[![CI Build Status](https://github.com/pkgforge-dev/Monstar-AppImage/actions/workflows/appimage.yml/badge.svg)](https://github.com/pkgforge-dev/Monstar-AppImage/actions/workflows/appimage.yml)
[![Latest Stable Release](https://img.shields.io/github/v/release/pkgforge-dev/Monstar-AppImage)](https://github.com/pkgforge-dev/Monstar-AppImage/releases/latest)

<p align="center">
  <img src="https://raw.githubusercontent.com/rockorager/monstar/v1.5.0/dist/dev.rockorager.monstar.svg" width="128" />
</p>


| Latest Stable Release | Upstream URL |
| :---: | :---: |
| [Click here](https://github.com/pkgforge-dev/Monstar-AppImage/releases/latest) | [Click here](https://github.com/rockorager/monstar) |

</div>

---

Unofficial AppImage of Monstar for Linux, built from the [latest stable source release](https://github.com/rockorager/monstar/releases/latest) and packaged with [quick-sharun](https://github.com/pkgforge-dev/Anylinux-AppImages/blob/main/useful-tools/quick-sharun.sh).

Monstar is a terminal emulator built on libghostty. It runs natively on Wayland and automatically uses the bundled [12to11](https://github.com/pkgforge-dev/12to11) on X11.

This package targets Monstar’s default CPU renderer. It does not bundle Vulkan drivers.

**This AppImage bundles its dependencies and can run on older and musl-based Linux distributions.**

Thanks to [uruntime](https://github.com/VHSgunzo/uruntime), it can also run without FUSE.

The built-in self-updater asks for permission to check for updates and uses [AppImageUpdate](https://github.com/pkgforge-dev/AppImageUpdate) for delta updates.

Update checks are disabled by default when an AppImage manager such as [AM](https://github.com/ivan-hc/AM), [Soar](https://github.com/pkgforge/soar) or [dbin](https://github.com/xplshn/dbin) is present.

<details>
  <summary><b><i>raison d'être</i></b></summary>
    <img src="https://github.com/user-attachments/assets/d40067a6-37d2-4784-927c-2c7f7cc6104b" alt="Inspiration Image">
</details>

---

More at [AnyLinux-AppImages](https://pkgforge-dev.github.io/Anylinux-AppImages/)
