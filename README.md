# Zen Lock (`zen.lock`)

[![Omarchy Plugin Marketplace](https://img.shields.io/badge/Omarchy_Marketplace-zen.lock-blue)](https://omarchyplugins.com/plugin.html?id=zen.lock)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A clean, customizable lock screen plugin for [Omarchy Linux](https://omarchy.org). Listed on the [Omarchy Plugin Marketplace](https://omarchyplugins.com/plugin.html?id=zen.lock).

Cloned and enhanced from `omarchy.lock`, Zen Lock gives you full control over your lock screen aesthetics — including custom wallpapers, customizable display username, profile avatars, configurable backdrop blur/dimming, and display blanking controls.

---

## Preview

![Zen Lock Preview](preview.png)

---

## Features

- 🖼️ **Dedicated Lock Wallpaper**: Set a custom wallpaper distinct from your desktop wallpaper.
- 🏷️ **Custom Display Username**: Show your name or handle under the avatar independently of the UNIX user.
- 👤 **Profile Picture Support**: Display your custom avatar or user photo (`~/Pictures/pfp.jpg` supported by default).
- ✨ **Aesthetic Backdrop Effects**: Toggle background blur and fine-tune wallpaper dimming (0.0 to 1.0).
- ⏱️ **Display Blanking Control**: Choose how fast the lock screen dims or blanks (with `dim` or `off` display power modes).
- ⚡ **Seamless Hot-Reloading**: Changes apply immediately without restarting your session.
- 🔒 **Full Authentication Support**: Smooth PAM password and fingerprint authentication.
- ⚡ **Corner System Actions**: Quick access to sleep, hibernate, restart, and power off controls.

---

## Installation

Install directly through the Omarchy CLI:

```bash
omarchy plugin add https://github.com/rover-001/zen-lock.git --enable
```

To enable it manually if not enabled automatically:

```bash
omarchy plugin enable zen.lock
```

---

## Configuration & Usage

Zen Lock includes a convenient helper script (`bin/zen-lock`) to adjust settings instantly from your terminal.

You can symlink or copy `bin/zen-lock` into your PATH (e.g. `~/.local/bin/`):

```bash
ln -sf ~/.config/omarchy/plugins/zen.lock/bin/zen-lock ~/.local/bin/zen-lock
```

### CLI Commands

```bash
# Set a custom lock wallpaper
zen-lock wallpaper ~/Pictures/Wallpapers/scenery.jpg

# Set a custom display username (empty string resets to system default)
zen-lock username "Rover"

# Set a custom profile picture
zen-lock pfp ~/Pictures/avatar.png

# Toggle background blur
zen-lock blur on
zen-lock blur off

# Adjust dimming intensity (0 = full brightness, 1 = black)
zen-lock darken 0.35

# Adjust blanking delay in seconds
zen-lock blank 30

# Adjust blanking behavior ('dim' fades display, 'off' powers off display)
zen-lock blank-mode dim

# View current configuration
zen-lock status
```

### Manual Configuration

Configuration is stored in `~/.config/omarchy/zen-lock.json`:

```json
{
  "wallpaper": "~/Pictures/lock.jpg",
  "username": "Rover",
  "avatar": "~/Pictures/pfp.jpg",
  "blur": false,
  "darken": 0.25,
  "blankDelaySeconds": 30,
  "blank": "dim"
}
```

---

## Removal

To disable or remove the plugin from Omarchy:

```bash
# Disable the plugin
omarchy plugin disable zen.lock

# Remove the plugin
omarchy plugin remove zen.lock
```

---

## Requirements

- [Omarchy Linux](https://omarchy.org)
- Quickshell
- Hyprland

---

## Marketplace

- **Listing**: [https://omarchyplugins.com/plugin.html?id=zen.lock](https://omarchyplugins.com/plugin.html?id=zen.lock)
- **Submission Issue**: [#6458](https://github.com/omacom/omarchy-plugin-marketplace/issues/6458)

---

## License

This project is licensed under the [MIT License](LICENSE).
