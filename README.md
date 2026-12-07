# Windows XP Bliss — GRUB2 Bootloader Theme

> A nostalgic Windows XP Bliss hills GRUB bootloader theme for Linux dual-boot setups, featuring 87 OS icons, multi-resolution presets, and full GRUB/GRUB2 support.

[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fhashirsajid58200p%2Fgrub-themes%2Fstats%2Fbadges%2Fwindows-xp-bliss-grub-theme.json&style=flat-square)](https://www.gnome-look.org/p/2321018/)
[![GRUB / GRUB2](https://img.shields.io/badge/GRUB-GRUB%20%26%20GRUB2-111827?style=flat-square&logo=linux&logoColor=white)](#supported-distributions)
[![Resolutions](https://img.shields.io/badge/Resolutions-1080p%20%7C%202K%20%7C%204K%20%7C%20Auto-2563EB?style=flat-square)](#installation)
[![OS Icons](https://img.shields.io/badge/OS%20Icons-87%20Included-10B981?style=flat-square)](#highlights)
[![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-3B82F6?style=flat-square)](./LICENSE)

---

## Preview

![Windows XP Bliss GRUB Theme Preview](preview.jpg)

---

## Highlights

- **Multi-Resolution Presets:** Supports `1080p`, `2K`, `4K`, and `auto` (`GRUB_GFXMODE` with safe `,auto` UEFI fallback).
- **GRUB & GRUB2 Auto-Detection:** Detects `/boot/grub` and `/boot/grub2`, handles Fedora/RHEL `GRUB_TERMINAL_OUTPUT="console"`, and regenerates your bootloader config automatically.
- **Automatic Config Backup & Rollback:** Saves a timestamped `/etc/default/grub.bak.<timestamp>` backup before any change, with built-in `--restore` and `--uninstall`.
- **87 OS & Action Icons:** Includes icons for Ubuntu, Debian, Arch, Fedora, openSUSE, Manjaro, Kali, Mint, Pop!_OS, Zorin, Windows, UEFI/firmware, restart, and shutdown.
- **Clean Runtime Install:** Copies only required runtime files (`theme.txt`, `assets/`, `icons/`, fonts, and selection sprites) to `/boot`.

---

## Installation

```bash
git clone https://github.com/hashirsajid58200p/windows-xp-bliss-grub-theme.git
cd windows-xp-bliss-grub-theme
sudo ./install.sh
```

Select your display resolution (`1080p`, `2K`, `4K`, or `Auto`) when prompted. The installer automatically backs up `/etc/default/grub`, installs the theme, and updates your GRUB configuration.

### CLI Options

| Command | Description |
| --- | --- |
| `sudo ./install.sh -r 1080p` | Install non-interactively (`1080p`, `2k`, `4k`, or `auto`) |
| `sudo ./install.sh --uninstall` | Remove the theme directory and clean the active `GRUB_THEME` entry |
| `sudo ./install.sh --restore` | Restore `/etc/default/grub` from the latest backup (or pass a specific backup file) |
| `./install.sh --help` | Show usage and available flags |

---

## Supported Distributions

| Distribution Family | GRUB Path | Config Generator |
| --- | --- | --- |
| Ubuntu, Debian, Linux Mint, Pop!_OS, Zorin OS, Kali | `/boot/grub` | `update-grub` |
| Arch Linux, Manjaro, EndeavourOS, Garuda, Void, Gentoo | `/boot/grub` | `grub-mkconfig` |
| Fedora, RHEL, CentOS, Rocky Linux, AlmaLinux | `/boot/grub2` | `grub2-mkconfig` |
| openSUSE Leap / Tumbleweed | `/boot/grub2` | `grub2-mkconfig` |

---

## Watermark-Free Background (Optional)

A clean version of the background without the corner watermark is included in this repository. To use it, replace `assets/background.jpg` before running the installer:

```bash
cp "No watermark version – rename and place in assets folder.jpg" assets/background.jpg
sudo ./install.sh
```

---

## More GRUB Themes

This theme is part of the **[GRUB Themes Collection](https://github.com/hashirsajid58200p/grub-themes)** — 11 custom Linux bootloader themes with a unified installer.

---

## Support & Connect

If this theme made your Linux setup cleaner, you can support my open-source work or follow along for future themes and tools:

[![Patreon](https://img.shields.io/badge/Patreon-Support%20My%20Work-FF424D?style=flat-square&logo=patreon&logoColor=white)](https://www.patreon.com/c/HashirSajid)
[![GitHub](https://img.shields.io/badge/GitHub-hashirsajid58200p-181717?style=flat-square&logo=github&logoColor=white)](https://github.com/hashirsajid58200p)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-Hashir%20Sajid-0A66C2?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/hashirsajid)
[![X](https://img.shields.io/badge/X-%40hs58200p-000000?style=flat-square&logo=x&logoColor=white)](https://x.com/hs58200p)

---

## License

Released under the [GNU General Public License v3.0](./LICENSE).

> **Note:** GPL-3.0 applies to the theme configuration, layout, and installer scripts. Any third-party artwork or trademarks belong to their respective owners and are included for personal, non-commercial use.
