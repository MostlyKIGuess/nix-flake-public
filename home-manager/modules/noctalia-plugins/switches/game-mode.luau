local switch = require("./switch.luau")

local game_mode = switch.create({
  name = "Game mode",
  check = { "systemctl", "is-active", "game-mode.service" },
  start = { "systemctl", "--no-ask-password", "start", "game-mode.service" },
  stop = { "systemctl", "--no-ask-password", "stop", "game-mode.service" },
  is_active = function(result)
    return result.exitCode == 0
  end,
  on = { glyph = "device-gamepad-2", tooltip = "Game mode on: GPU awake, performance" },
  off = { glyph = "device-gamepad-2", tooltip = "Game mode off" },
})

function update()
  noctalia.setUpdateInterval(10000)
  game_mode.refresh()
end

function onClick()
  game_mode.toggle()
end
