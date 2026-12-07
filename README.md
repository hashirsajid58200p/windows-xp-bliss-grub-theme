# Windows XP Bliss

A GRUB2 bootloader theme for Linux. Supports `1080p`, `2K`, `4K`, and `auto` displays with automatic `/etc/default/grub` backup and rollback.

[![Downloads](https://img.shields.io/endpoint?url=https%3A%2F%2Fraw.githubusercontent.com%2Fhashirsajid58200p%2Fgrub-themes%2Fstats%2Fbadges%2Fwindows-xp-bliss-grub-theme.json&style=flat-square)](https://www.gnome-look.org/p/2321018/)
[![Patreon](https://img.shields.io/badge/Patreon-Support%20My%20Work-FF424D?style=flat-square&logo=patreon&logoColor=white)](https://www.patreon.com/c/HashirSajid)
[![Discord](https://img.shields.io/badge/Discord-hashirsajid58200p-5865F2?style=flat-square&logo=discord&logoColor=white)](https://discord.com/users/1348037205976940547)
[![X](https://img.shields.io/badge/X-%40hs58200p-000000?style=flat-square&logo=x&logoColor=white)](https://x.com/hs58200p)
[![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-3B82F6?style=flat-square)](./LICENSE)

![Windows XP Bliss GRUB Theme Preview](preview.jpg)

> Part of the **[GRUB Themes Collection](https://github.com/hashirsajid58200p/grub-themes)** (11 themes). Like this theme? Leave a star or [support my work on Patreon](https://www.patreon.com/c/HashirSajid).

## Install

```bash
git clone https://github.com/hashirsajid58200p/windows-xp-bliss-grub-theme.git
cd windows-xp-bliss-grub-theme
sudo ./install.sh
```

Works on Debian/Ubuntu, Arch, Fedora/RHEL, and openSUSE (auto-detects `grub` and `grub2`).

### Options

```text
sudo ./install.sh -r 1080p      # Non-interactive install (1080p | 2k | 4k | auto)
sudo ./install.sh --uninstall   # Remove theme and clean GRUB_THEME entry
sudo ./install.sh --restore     # Restore latest /etc/default/grub backup
./install.sh --help             # Show all flags
```

<details>
<summary>Use the watermark-free background</summary>

```bash
cp "No watermark version – rename and place in assets folder.jpg" assets/background.jpg
sudo ./install.sh
```

</details>

## License

[GPL-3.0](./LICENSE) — applies to the theme layout and installer scripts. Third-party artwork and trademarks belong to their respective owners and are included for personal, non-commercial use.
