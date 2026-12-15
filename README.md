# BSPWM-machineslego

**English** | [Русский](./README.ru.md)

Dotfiles for Debian 13 (Trixie): BSPWM/X11 and Sway/Wayland in the Tokyo Night palette.

> This is my personal setup, not a universal config. Monitor names, hostnames, wallpaper paths and some packages are tailored to my machines. You can fork it, but adapting it to your setup is on you.

## Screenshots

| BSPWM/X11 | Sway/Wayland |
|---|---|
| ![BSPWM](screenshots/bspwm.webp) | ![Sway](screenshots/sway.webp) |

## What's inside

- **Two sessions:** Sway is the main one, BSPWM is the working fallback.
- **Shared dotfiles:** bash, fish, nvim (AstroNvim), foot, alacritty, yazi, GTK, btop, cava, fastfetch.
- **On-demand commands:** `local/bin` — `wifi`, `battery`, `powermenu`, `theme`, `clipboard`, `zapret`, `sway-*`, `wpctl-volume` and others.
- **Installers:** `scripts/install-*.sh` for Wine, Yazi, zram, Cockpit, the printer, npm and the display-manager sessions.
- **Two themes:** Tokyo Night and Tokyo Night Day via `theme`; GTK and Qt stay stock (`Adwaita` / `Adwaita-dark`) and switch through native settings, with no custom CSS or palettes.

## Requirements

Debian 13, `git`, `sudo`, internet access for the first install.

## Installation

```bash
git clone https://github.com/machineslego-wq/BSPWM-machineslego ~/BSPWM-machineslego
cd ~/BSPWM-machineslego
./scripts/install.sh --sway     # or --bspwm, or --common
```

- `--common` — shell, editors, apps, GTK, no window manager.
- `--bspwm` / `--sway` — common + the configs for that session.
- Interactive menu: `./dotfiles-manager.sh` — pick a link or install action from one screen.
- `install.sh` links configs first, then installs packages with one `sudo apt` command.
- Configs only: `./scripts/link.sh [common|bspwm|sway|all]`.
- Sway/BSPWM sessions: `./scripts/install-session.sh --sway|--bspwm|--both` adds an entry to the display manager (LightDM, GDM3, SDDM); pick the `(…-session)` item. `startx` uses the same wrapper.
- Update: `git pull && ./scripts/link.sh all`.
- Migrate an old layout: `./scripts/migrate.sh` (or `--dry-run` first); it keeps Fish/Tide state and local GIMP/qt6ct data.
- Rollback: `./scripts/unlink.sh`; old files go to `~/.dotfiles-backup-*`.

## Keybindings

| Keys | Action |
|---|---|
| `Super + Return` | terminal (foot on Sway, alacritty on BSPWM) |
| `Super + Alt + Return` | second terminal: kitty (nvim/Yazi with images) |
| `Super + D` | launcher (wofi/rofi) |
| `Super + /` | full cheatsheet |
| `Super + W` | close window |
| `Super + Shift + W` | kill focused process |
| `Super + 1…0` | workspace |
| `Super + Shift + Q` | power menu |
| `Super + Alt + L` | lock screen |
| `Super + F1` | full-screen screenshot |
| `Super + Shift + S` | region screenshot |
| `Super + Shift + V` | clipboard history (Sway) |
| `Super + Shift + R` | screen recording (Sway) |
| `Super + Escape` | reload config (Sway/SXHKD) |

Full lists: `Super + /`, `cheatsheet-bspwm`, `sway-cheatsheet`.

## Commands and docs

Every command lives in `local/bin` and runs on demand. List them with `rice-help`, read about one with `rice-doc <name>`; details are in `docs/`.

## Wallpapers

Static, no picker: `~/.local/share/dotfiles/wallpapers/` — landscape and portrait. Change by replacing a file or editing the path in `bspwmrc` / `sway-display`.

## Known issues

- Picom 12.5 + Dunst: the second and later notifications appear without animation.
- Telegram and Firefox: context-menu shadows are disabled in `picom.conf`.
- AMD Ryzen 7000: a laptop may power off instead of sleeping; `mem_sleep_default=s2idle` helps.
- Dunst shows notifications only on monitor `0`.
- Celeron N4120: the `performance` PPD profile is unavailable.
- Vim has no plugins; LSP, file tree and completion live in Neovim.
- cliphist can cut UTF-8; `clipboard` fixes it with `iconv`.

## License

MIT — see [LICENSE](./LICENSE).
