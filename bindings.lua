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
--
-- Left Alt held alone dictates. Left Alt with any other key (ALT + TAB,
-- ALT + SPACE, an app shortcut) is a shortcut, not speech: the recording is
-- thrown away instead of being transcribed and pasted. Without this, every
-- such shortcut pasted whatever the microphone heard ("Thank you.").
if o.dictation_installed() then
  hl.unbind("ALT + Alt_R")

  local LEFT_ALT = 64 -- xkb keycode of Left Alt (evdev 56 + 8)
  local dictating, discarded = false, false

  local function discard()
    hl.exec_cmd("superwhisper cancel")
  end

  -- Key events arrive as (keycode, _, state); state 1 is a press.
  hl.on("input.keyboard.key", function(keycode, _, state)
    if dictating and state == 1 and keycode ~= LEFT_ALT then
      dictating, discarded = false, true
      discard()
    end
  end)

  o.bind_hold("ALT + Alt_L", "Start dictation (push-to-talk)", function()
    dictating, discarded = true, false
    hl.exec_cmd("omarchy-dictation start")
  end, "Stop dictation (push-to-talk)", function()
    if dictating then
      dictating = false
      hl.exec_cmd("omarchy-dictation stop")
    elseif discarded then
      -- Again on release, and once more shortly after: the first discard can
      -- reach Superwhisper before the recording has started.
      discarded = false
      discard()
      hl.timer(discard, { timeout = 400, type = "oneshot" })
    end
  end, { ignore_mods = true })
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
