local switch = require("./switch.luau")

local keep_awake = switch.create({
  name = "Keep awake",
  check = { "systemctl", "--user", "is-active", "keep-awake.service" },
  start = { "systemctl", "--user", "start", "keep-awake.service" },
  stop = { "systemctl", "--user", "stop", "keep-awake.service" },
  is_active = function(result)
    return result.exitCode == 0
  end,
  on = { glyph = "device-laptop", tooltip = "Lid closed: keeps running" },
  off = { glyph = "device-laptop-off", tooltip = "Lid closed: goes to sleep" },
})

function update()
  noctalia.setUpdateInterval(10000)
  keep_awake.refresh()
end

function onClick()
  keep_awake.toggle()
end
