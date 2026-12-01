# Omarchy keybindings

Alternative keybindings layered on top of Omarchy's defaults. The defaults stay
on; this project only adds, replaces, or removes individual bindings.

## Layout

- `bindings.lua` — all bindings; loaded by a `dofile` line in `~/.config/hypr/bindings.lua`

## Rules

- Before taking a key, check what holds it: `omarchy menu keybindings --print`.
- Replace a default with `o.rebind`, remove one with `hl.unbind`, add with `o.bind`.
  Note in a comment what each rebind or unbind replaced.
- Igor touch-types. A modifier and its key go on opposite hands: Right Alt (his
  Super, right thumb) pairs with left-hand keys, the Win key and Left Alt with
  right-hand keys. Prefer the home row, then the row above it.
- Prefer `{ launch = ... }`, `{ menu = ... }` and `{ panel = ... }` actions over shell commands.
- Never edit `/usr/share/omarchy`.
- Hyprland does not watch this file. Apply changes with `hyprctl reload`.

## Checks

```bash
hyprctl reload && hyprctl configerrors
```
