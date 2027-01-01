local switch = require("./switch.luau")

local warp = switch.create({
  name = "WARP",
  check = { "warp-cli", "--accept-tos", "status" },
  start = { "warp-cli", "--accept-tos", "connect" },
  stop = { "warp-cli", "--accept-tos", "disconnect" },
  is_active = function(result)
    return string.find(result.stdout, "Status update: Connected", 1, true) ~= nil
  end,
  on = { glyph = "cloud-lock", tooltip = "WARP connected" },
  off = { glyph = "cloud-off", tooltip = "WARP not connected" },
})

function update()
  noctalia.setUpdateInterval(10000)
  warp.refresh()
end

function onClick()
  warp.toggle()
end
