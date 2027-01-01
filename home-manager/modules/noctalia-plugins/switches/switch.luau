local switch = {}

-- "systemctl is-active" returns this when the host does not have the service.
local service_missing = 4

function switch.create(options)
  local active = false
  local loading = false

  local function show()
    local look = if loading then options.loading elseif active then options.on else options.off
    barWidget.setGlyph(look.glyph)
    barWidget.setGlyphColor(if active then "tertiary" else "on_surface")
    barWidget.setText(look.text or "")
    barWidget.setTooltip(look.tooltip)
    noctalia.setUpdateInterval(if loading then 1000 else 10000)
  end

  local function refresh()
    noctalia.runAsync(options.check, function(result)
      active = options.is_active(result)
      loading = options.is_loading ~= nil and options.is_loading(result)
      barWidget.setVisible(result.exitCode ~= service_missing)
      show()
    end)
  end

  local function toggle()
    local starting = not (active or loading)
    loading = starting and options.loading ~= nil
    show()
    noctalia.runAsync(if starting then options.start else options.stop, function(result)
      if result.exitCode ~= 0 then
        noctalia.notifyError(options.name, result.stderr)
      elseif loading then
        -- The start command returns before the connecting begins, so the next update checks it.
        return
      end
      refresh()
    end)
  end

  return { refresh = refresh, toggle = toggle }
end

return switch
