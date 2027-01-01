local switch = {}

-- "systemctl is-active" returns this when the host does not have the service.
local service_missing = 4

function switch.create(options)
  local active = false

  local function refresh()
    noctalia.runAsync(options.check, function(result)
      active = options.is_active(result)
      local look = if active then options.on else options.off
      barWidget.setVisible(result.exitCode ~= service_missing)
      barWidget.setGlyph(look.glyph)
      barWidget.setGlyphColor(if active then "tertiary" else "on_surface")
      barWidget.setTooltip(look.tooltip)
    end)
  end

  local function toggle()
    local command = if active then options.stop else options.start
    noctalia.runAsync(command, function(result)
      if result.exitCode ~= 0 then
        noctalia.notifyError(options.name, result.stderr)
      end
      refresh()
    end)
  end

  return { refresh = refresh, toggle = toggle }
end

return switch
