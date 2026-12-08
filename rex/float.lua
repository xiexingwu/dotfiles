local util = require("util")

-- In a float, minimize every float. Otherwise bring back the front-most float,
-- which is the one used last, or open a new one in the focused block's directory.
rex.action{
  name  = "toggle_float",
  title = "Toggle Float",
  run   = function(ctx, args)
    local win = util.active_window()
    if not win then return end
    local mine = util.focused_layer(win)

    if mine and mine.kind == "floating" then
      -- Minimize the focused float last, so focus falls back to the tiled layout.
      for _, layer in ipairs(win.layers) do
        if layer.kind == "floating" and layer.state ~= "minimized" and layer ~= mine then
          rex.session.set_layer_state{ layer_id = layer.layer_id, state = "minimized" }
        end
      end
      rex.session.set_layer_state{ layer_id = mine.layer_id, state = "minimized" }
      return
    end

    local last_visible, last_minimized
    for _, layer in ipairs(win.layers) do -- back to front
      if layer.kind == "floating" then
        if layer.state == "minimized" then last_minimized = layer else last_visible = layer end
      end
    end
    local layer = last_visible or last_minimized
    if layer then
      rex.session.set_layer_state{ layer_id = layer.layer_id, state = "normal", focus = true }
      return
    end

    local fg = util.foreground(win.focused_block_id)
    local _, err = rex.session.new_layer{
      window_id = win.window_id,
      bounds    = { 0.225, 0.2, 0.55, 0.6 }, -- same as Rex's New Floating Pane
      focus     = true,
      layout    = rex.layout.block{ flavor = util.terminal .. ".shell", options = { cwd = fg and fg.cwd } },
    }
    if err ~= nil then error(err, 0) end
  end,
}
