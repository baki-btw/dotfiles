# kkbar on NixOS + Hyprland

## 1. configuration.nix

```nix
environment.systemPackages = with pkgs; [ quickshell ];
fonts.packages = with pkgs; [ departure-mono ];
networking.networkmanager.enable = true;   # wifi status
services.upower.enable = true;             # battery
```

Then: `sudo nixos-rebuild switch`
(Flake setup: add your usual `--flake` argument.)

## 2. Copy the QML files

Put all the `.qml` files in `~/.config/quickshell/kkbar/`.

Test it from a terminal, so errors are visible:

    qs -c kkbar

## 3. Hyprland

Lua config (`hyprland.lua`):

```lua
hl.on("hyprland.start", function() hl.exec_cmd("qs -c kkbar") end)
hl.bind("SUPER + D", hl.dsp.exec_cmd("qs -c kkbar ipc call launcher toggle"))
```

Older `hyprland.conf`:

```
exec-once = qs -c kkbar
bind = SUPER, D, exec, qs -c kkbar ipc call launcher toggle
```

Change SUPER+D if you already use it. Stop any other bar (waybar etc.) first.

## Controls

- Launcher: type, Up/Down to cycle matches, Enter to launch, Esc to close
- REWIND: back 10 seconds
- SOURCE: switch between media players
