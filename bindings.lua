-- Alternative keybindings, layered on top of Omarchy's defaults.
--
-- Loaded from ~/.config/hypr/bindings.lua, after the defaults, so:
--   o.bind(keys, description, action)    adds a binding
--   o.rebind(keys, description, action)  replaces a default
--   hl.unbind(keys)                      removes a default
--
-- Before taking a key, check what holds it: omarchy menu keybindings --print
-- Note in a comment what each rebind or unbind replaced.

-- Right Alt is a second Super; the Win key stays Super.
-- The stock option swaps Right Alt with Right Win, and this keyboard has no
-- Right Win, so nothing takes Right Alt's old place.
-- Replaces: grp:alts_toggle (both Alts switched layout). Switch layout with
-- SUPER + I instead.
hl.config({
  input = {
    kb_options = "omarchy:shift_caps_compose,altwin:swap_ralt_rwin",
  },
})

-- Push-to-talk dictation moves from holding Right Alt to holding Left Alt.
-- Replaces: ALT + Alt_R (hold) → Start/Stop dictation.
if o.dictation_installed() then
  hl.unbind("ALT + Alt_R")
  o.bind_hold("ALT + Alt_L", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop", { ignore_mods = true })
end

-- Cycle windows inside the workspace on Super, since Left Alt now starts
-- dictation and ALT + TAB cannot be pressed without it. With a fullscreen
-- window, the next one takes over fullscreen. Adds to the defaults (ALT + TAB
-- and ALT + SHIFT + TAB stay); SUPER + D and SUPER + E were free.
-- Touch typing: Right Alt is held by the right thumb, so the keys are on the
-- left hand. D is on the home row (next), E is right above it (previous).
-- Same pairs as the defaults: forward raises the window it lands on, backward
-- lowers the one it leaves.
o.bind("SUPER + D", "Focus on next window", hl.dsp.window.cycle_next())
o.bind("SUPER + D", "Reveal active window on top", hl.dsp.window.bring_to_top())
o.bind("SUPER + E", "Reveal active window on top", hl.dsp.window.alter_zorder({ mode = "bottom" }))
o.bind("SUPER + E", "Focus on previous window", hl.dsp.window.cycle_next({ next = false }))
