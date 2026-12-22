# Plasma Mobile WireGuard Quick Settings

A lightweight, native Quick Settings widget (plasmoid) for KDE Plasma Mobile to easily manage and toggle WireGuard VPN connections.

## ✨ Features

* **One-Tap Toggle:** Quickly connect or disconnect your active WireGuard profile directly from the dropdown menu.
* **Multiple Profiles Support:** If you have several VPN configurations, the widget provides a convenient menu to choose which one to activate.
* **Easy Import:** Seamlessly import `.conf` files via GUI.
* **Native Integration:** Built for Plasma 6. Uses `nmcli` under the hood for robust NetworkManager integration without extra dependencies.
* **Fully Localized:** Supports multiple languages out of the box.

## 📦 Installation

Since this is a standard Plasma Applet, you can install it directly using the `kpackagetool6` utility.

Clone the repository and install the widget:

```bash
git clone https://github.com/comradeFreeman/plasma-mobile-wireguard.git
cd plasma-mobile-wireguard
kpackagetool6 -t Plasma/Applet -i .
```

*To update an already installed widget, run `kpackagetool6 -t Plasma/Applet -u .` instead.*

**Take a look at my AUR [package](https://aur.archlinux.org/packages/plasma-wireguard-vpn) for Arch Linux**

## 🛠 Usage

1. **Add a Profile:** Tap the widget. If no profiles exist, it will prompt you to import a `.conf` file from your device.
2. **Toggle:** Tap the icon to connect. Tap again to disconnect all active WireGuard sessions.
3. **Switch:** If you have multiple profiles configured, tapping the widget will show a selection dialog.

## 🌍 Translations

This widget uses simple bash scripts for localization. It currently supports Arabic, English, Russian, German, Spanish, French, Italian, Brazilian Portuguese, Japanese, Korean and Simplified Chinese.

Dialogs use the first non-empty value of `LC_ALL`, `LC_MESSAGES` and `LANG`.
The widget looks for a matching locale first (for example, `fr_CA.sh`), then the language (`fr.sh`), and finally falls back to English.

**Want to add your language?**
1. Fork the repository.
2. Copy `contents/translations/en.sh` and rename it to your locale code (e.g., `tr.sh` for Turkish).
3. Translate the string variables inside the file.
4. Submit a Pull Request!