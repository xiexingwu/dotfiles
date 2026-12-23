-- Layers: optional nvim config from ~/.config/{personal,work}/nvim/, whichever exist.
--   plugins/*.lua  each returns a lazy.nvim spec, like the files in lua/plugins/
--                  (loaded by config/lazy.lua; no auto-reload on change)
--   init.lua       options and keymaps, run after everything else (from init.lua)
--   lazy-lock.json plugin versions; see M.lockfile
local root = vim.fs.dirname(vim.fn.stdpath("config"))

local M = {}

M.dirs = {}
for _, layer in ipairs({ "personal", "work" }) do
  local dir = root .. "/" .. layer .. "/nvim"
  if vim.uv.fs_stat(dir) then table.insert(M.dirs, dir) end
end

function M.plugin_specs()
  local specs = {}
  for _, dir in ipairs(M.dirs) do
    for _, file in ipairs(vim.fn.glob(dir .. "/plugins/*.lua", false, true)) do
      table.insert(specs, dofile(file))
    end
  end
  return specs
end

-- Plugin versions are pinned per layer, since each layer adds its own plugins and
-- would otherwise keep rewriting a shared lock file. The lock is that of the layer
-- `make setup` uses: work if present, else personal.
function M.lockfile()
  for _, layer in ipairs({ "work", "personal" }) do
    local dir = root .. "/" .. layer
    if vim.uv.fs_stat(dir) then return dir .. "/nvim/lazy-lock.json" end
  end
  return vim.fn.stdpath("config") .. "/lazy-lock.json"
end

function M.run_init()
  for _, dir in ipairs(M.dirs) do
    local init = dir .. "/init.lua"
    if vim.uv.fs_stat(init) then dofile(init) end
  end
end

return M
