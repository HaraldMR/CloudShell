# CloudShell

Personal desktop setup: Hyprland + **cloudshell** (a Quickshell config), themed from the wallpaper.
Managed with GNU stow, so every folder at the top level is a "package" that gets symlinked into `~`.

The Quickshell config is modified and stripped down modules from https://github.com/end-4/dots-hyprland .

| Package | What it links |
|---|---|
| `cloudshell` | `~/.config/quickshell/cloudshell` – the shell |
| `theming` | `~/.config/cloudshell/matugen` – matugen config + templates (shell, Hyprland, hyprlock, GTK, KDE/Qt, fuzzel, Luciole) |
| `fonts` | Google Sans Flex (OFL, bundled so no package is needed) |
| `hypr` | `~/.config/hypr`: `hyprland.lua` loads one file per area from `hyprland/` (variables, env, execs, general, animations, rules, keybinds). Generated files stay local: `colors.lua` (matugen, default in `hypr-defaults/`) and `hyprmoncfg-monitors.lua` (monitors + workspace placement) |
| | `~/.config/hypr/local.lua`: this device's overrides (app variables, autostart, input devices, extra binds). Not in the repo; `install.sh` creates it from `local.example.lua` |
| `kitty`, `fish` | terminal + shell config |
| `scripts` | `~/.local/bin`: `switch2-mode`, `switch2-pad` (Switch 2 Pro Controller over Bluetooth via [switch2-controllers-linux](https://github.com/trevlars/switch2-controllers-linux) in `~/Tools/nso-gc-bazzite`) |
| `packages/` | package lists (`arch-repo.txt`, `aur.txt`, `debian.txt`, `flatpak.txt`) |

## New machine

```sh
git clone <this repo> ~/.config/dotfiles
~/.config/dotfiles/install.sh           # packages, links, skwd-wall setup, hyprlock keyring unlock
```

`./install.sh --links` only (re)creates the symlinks.

## How cloudshell is put together

```
cloudshell/
├─ shell.qml            loads each module if enabled ("auto" = only when its programs are installed)
├─ Shortcuts.qml        global shortcuts used by the Hyprland keybinds
├─ settings.qml         `qs -p settings.qml` forwards to the in-shell settings window
├─ core/                Config (~/.config/cloudshell/config.json), Appearance (Material 3 tokens), Persistent state
├─ services/            Audio, Network, Notifications, Theme, Deps (program detection), Wallpaper (skwd-wall), ...
├─ widgets/             Material 3 widgets (ported from end-4's ii)
├─ modules/             bar, calendar, dropdown, notificationPopup, overview, osd, sessionScreen, polkit,
│                       mediaControls, regionSelector, gameBar, settings
└─ scripts/             record.sh (gpu-screen-recorder), theme/apply.sh (matugen), audio/line-in.sh, hue/, migrate-from-ii.sh
```

Every module and quick toggle checks for the programs it needs (`services/Deps.qml`). On a system without, say,
skwd-wall or matugen, those parts switch themselves off and the rest keeps working. Settings > Modules shows what
is missing and which package provides it.

### Colours

skwd-wall applies the wallpaper and runs matugen with `~/.config/cloudshell/matugen/config.toml`.
Matugen writes `~/.local/state/cloudshell/colors.json` (the shell reloads it live) and themes Hyprland borders,
hyprlock, GTK 3/4 (adw-gtk3), Qt/KDE apps (`plasma-apply-colorscheme`) and Luciole (`~/.config/luciole/colors.toml`). If skwd-wall is installed but its daemon
isn't running, the shell starts it. Without skwd-wall, pick an image in Settings > Wallpaper & style: the shell
draws it on every monitor itself and generates the colours from it.

### Liquid glass

Settings > Wallpaper & style > Liquid glass makes the shell's panels fully clear over a blurred backdrop with a
light edge. The Transparency slider sets the blur strength (services/Glass.qml writes it to Hyprland's
`decoration.blur` size/passes, re-applied after every Hyprland reload). The blur is requested by the shell through the `ext-background-effect` Wayland protocol (Hyprland
supports it), so no Hyprland blur rules are needed for it.

### Machine-specific settings

`~/.config/cloudshell/config.json` is not in the repo. It holds per-machine things like the line-in device names, quick-toggle layout and notification rules.

## Formatting

Lua files are formatted with [stylua](https://github.com/JohnnyMorganz/StyLua) using `.stylua.toml`:
`stylua hypr/`
