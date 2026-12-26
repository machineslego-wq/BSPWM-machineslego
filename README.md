# BSPWM-machineslego

**English** | [Русский](./README.ru.md)

Dotfiles for Debian 13 (Trixie): BSPWM/X11 (the base session) and Sway/Wayland in the Tokyo Night palette.

> This is my personal setup, not a universal config. Monitor names, hostnames, wallpaper paths and some packages are tailored to my machines. You can fork it, but adapting it to your setup is on you.

## Screenshots

| BSPWM/X11 | Sway/Wayland |
|---|---|
| ![BSPWM](screenshots/bspwm.webp) | ![Sway](screenshots/sway.webp) |

## What's inside

- **Sessions:** BSPWM/X11 is the base one. Sway/Wayland is good, but it takes too many workarounds, so it stays secondary and should move to its own dotfiles.
- **Shared dotfiles:** bash, fish, nvim (AstroNvim), foot, alacritty, yazi, GTK, btop, cava, fastfetch.
- **On-demand commands:** `local/bin` — `powermenu`, `sway-clipboard`, `zapret`, `sway-*` and others.
- **Installers:** `scripts/install-*.sh` for Wine, Yazi, zram, Cockpit, the printer, npm and the display-manager sessions.
- **One theme:** Tokyo Night for the tiling configs, plus GIMP and CopyQ themes; GTK/Qt use system themes.

## Requirements

Debian 13, `git`, `sudo`, internet access for the first install.

## Installation

```bash
git clone https://github.com/machineslego-wq/BSPWM-machineslego ~/BSPWM-machineslego
cd ~/BSPWM-machineslego
./scripts/install.sh            # всё; или --bspwm, --sway, --common
```

- No flags — installs everything: BSPWM + Sway packages, both sessions, system configs.
- `--common` — shared packages (shell, editors, apps, GTK), no window manager.
- `--bspwm` / `--sway` — common + packages/session for one WM; configs are always linked in full.
- Interactive menu: `./dotfiles-manager.sh` — pick a link or install action from one screen.
- `install.sh` runs `link.sh` first (all configs), then installs packages with one `sudo apt` command.
- Configs only: `./scripts/link.sh` — links everything from `config/`, `local/` and home files.
- Sway/BSPWM sessions: `./scripts/additional/install-session.sh --sway|--bspwm|--both` adds an entry to the display manager (LightDM, GDM3, SDDM); pick the `(…-session)` item. `startx` uses the same wrapper.
- Update: `git pull && ./scripts/link.sh`.
- Migrate an old layout: `./scripts/migrate.sh` (or `--dry-run` first); it keeps Fish/Tide state and local GIMP/CopyQ data.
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
| `Super + Escape` | reload config (Sway/SXHKD) |

Full lists: `Super + /`, `cheatsheet-bspwm`, `sway-cheatsheet`.

## Commands and docs

Every command lives in `local/bin` and runs on demand; details are in `docs/`.

## Wallpapers

Static, no picker: `~/.local/share/dotfiles/wallpapers/` — landscape and portrait. Change by replacing a file or editing the path in `bspwmrc` / `sway-display`.

## Known issues

- Picom 12.5 + Dunst: the second and later notifications appear without animation.
- Telegram and Firefox: context-menu shadows are disabled in `picom.conf`.
- AMD Ryzen 7000: a laptop may power off instead of sleeping; `mem_sleep_default=s2idle` helps.
- Dunst shows notifications only on monitor `0`.
- Celeron N4120: the `performance` PPD profile is unavailable.
- Vim has no plugins; LSP, file tree and completion live in Neovim.
- cliphist can cut UTF-8; `sway-clipboard` fixes it with `iconv`.

## License

MIT — see [LICENSE](./LICENSE).
