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
-- dictation and ALT + TAB cannot be pressed without it. Adds to the defaults
-- (ALT + TAB and ALT + SHIFT + TAB stay); SUPER + D and SUPER + E were free.
-- Touch typing: Right Alt is held by the right thumb, so the keys are on the
-- left hand. D is on the home row (next), E is right above it (previous).
--
-- From a fullscreen window, the next one takes over fullscreen at once. Left
-- to Hyprland (misc:on_focus_under_fullscreen), the old window visibly shrinks
-- to its tile and the new one grows out of its tile; the app that left
-- fullscreen is not told so, the one that took over is told "maximized", and
-- on a scrolling workspace fullscreen does not move at all. So the switch is
-- done here: animations are off for the moment of the switch and both windows
-- get their fullscreen state set outright.

-- Animations stay off this long after a switch, in milliseconds: long enough
-- for the switch and anything that reacts to it to be laid out.
local ANIMATIONS_OFF_MS = 120

local animations_off = 0
local animations_before = nil

local function without_animations(action)
  if animations_off == 0 then
    animations_before = hl.get_config("animations.enabled")
  end
  if animations_before == false then
    action()
    return
  end

  animations_off = animations_off + 1
  hl.config({ animations = { enabled = false } })
  local ok, err = pcall(action)
  hl.timer(function()
    animations_off = animations_off - 1
    if animations_off == 0 then
      hl.config({ animations = { enabled = animations_before } })
    end
  end, { type = "oneshot", timeout = ANIMATIONS_OFF_MS })
  if not ok then
    error(err, 0)
  end
end

function o.cycle_window(next)
  local function cycle()
    local from = hl.get_active_window()
    if not from or from.fullscreen == 0 then
      hl.dispatch(hl.dsp.window.cycle_next({ next = next }))
      return
    end

    local internal, client = from.fullscreen, from.fullscreen_client
    without_animations(function()
      hl.dispatch(hl.dsp.window.cycle_next({ next = next }))
      local to = hl.get_active_window()
      if to and to.address ~= from.address then
        hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 0, client = 0, window = from }))
        hl.dispatch(hl.dsp.window.fullscreen_state({ internal = internal, client = client, window = to }))
      end
    end)
  end

  -- Lets the keybindings menu run the binding: hyprctl dispatch <expression>.
  o.bind_expressions[cycle] = "o.cycle_window(" .. tostring(next) .. ")"
  return cycle
end

-- Same pairs as the defaults: forward raises the window it lands on, backward
-- lowers the one it leaves.
o.bind("SUPER + D", "Focus on next window", o.cycle_window(true))
o.bind("SUPER + D", "Reveal active window on top", hl.dsp.window.bring_to_top())
o.bind("SUPER + E", "Reveal active window on top", hl.dsp.window.alter_zorder({ mode = "bottom" }))
o.bind("SUPER + E", "Focus on previous window", o.cycle_window(false))

-- Lock the screen with one key; SUPER + H was free. SUPER + L, the Windows
-- habit, cycles the workspace layout.
-- Touch typing: H is on the home row of the right hand, so Super is the Win key.
-- Replaces: SUPER + CTRL + L → Lock system.
hl.unbind("SUPER + CTRL + L")
o.bind("SUPER + H", "Lock system", "omarchy-system-lock")
