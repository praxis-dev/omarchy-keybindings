# omarchy-keybindings

Alternative keybindings for Omarchy, layered on top of the defaults.

## Target machine

Made for and tested on one laptop. Key positions and device names below are
specific to it.

- Lenovo ThinkPad E16 Gen 1, model 21JTS0BY00, BIOS R2CET47W (1.29)
- Built-in keyboard, seen by Hyprland as `at-translated-set-2-keyboard`
- Layouts `us,ru`, xkb options `omarchy:shift_caps_compose,grp:alts_toggle`
- Recorded 2026-11-29

## Install

Add this line to `~/.config/hypr/bindings.lua`:

```lua
dofile(os.getenv("HOME") .. "/Work/omarchy-tweaks/omarchy-keybindings/bindings.lua")
```

Then apply and check:

```bash
hyprctl reload && hyprctl configerrors
```

## Uninstall

Remove the line and run `hyprctl reload`.
