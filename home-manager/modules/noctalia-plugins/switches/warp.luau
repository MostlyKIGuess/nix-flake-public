local switch = require("./switch.luau")

local warp = switch.create({
  name = "WARP",
  check = { "warp-cli", "--accept-tos", "status" },
  start = { "warp-cli", "--accept-tos", "connect" },
  stop = { "warp-cli", "--accept-tos", "disconnect" },
  is_active = function(result)
    return string.find(result.stdout, "Status update: Connected", 1, true) ~= nil
  end,
  is_loading = function(result)
    return string.find(result.stdout, "Status update: Connecting", 1, true) ~= nil
  end,
  loading = { glyph = "loader-2", text = "connecting", tooltip = "WARP is connecting, click to stop" },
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
