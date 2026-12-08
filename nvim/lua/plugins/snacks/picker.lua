-- Only overrides of snacks.picker defaults; see `:h snacks-picker-config` for the rest.

-- Zig document symbols carry no visibility: zls reports `pub const Pack` and
-- `const std` both as plain Constants, with no `detail` to tell them apart. The
-- only place `pub` survives is the source line itself, so that is what the
-- transform below reads. Words that can start a declaration -- anything that
-- could have carried a `pub` and didn't:
local zig_decl_keyword = {
  comptime = true,
  const = true,
  export = true,
  extern = true,
  fn = true,
  inline = true,
  test = true,
  threadlocal = true,
  usingnamespace = true,
  var = true,
}

---@param lines string[] whole buffer, 1-indexed like the symbol positions
---@param item snacks.picker.finder.Item
local function zig_symbol_is_pub(lines, item)
  local word = (lines[item.pos[1]] or ""):match("^%s*([%a_][%w_]*)")
  if not word or word == "pub" then
    return true
  end
  -- Struct fields and enum members cannot be marked `pub`; they are exactly as
  -- visible as the container holding them, which the caller checks separately.
  return not zig_decl_keyword[word]
end

-- Drops private Zig symbols from the document symbol picker. Toggle it off in
-- the picker with <a-v>.
---@param item snacks.picker.finder.Item
---@param ctx snacks.picker.finder.ctx
local function hide_private_zig_symbols(item, ctx)
  local buf = item.buf
  if not ctx.picker.opts.pub_only or not buf or not item.pos then
    return
  end
  if not vim.api.nvim_buf_is_loaded(buf) or vim.bo[buf].filetype ~= "zig" then
    return
  end
  ctx.meta.zig_lines = ctx.meta.zig_lines or {}
  local lines = ctx.meta.zig_lines[buf] or vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  ctx.meta.zig_lines[buf] = lines
  -- A `pub fn` inside a private struct is still unreachable from outside, so a
  -- symbol shows only when it and every symbol containing it is public.
  local node = item
  while node and node.pos and not node.root do
    if not zig_symbol_is_pub(lines, node) then
      return false
    end
    node = node.parent
  end
end

---@type snacks.picker.Config
return {
  matcher = {
    cwd_bonus = true, -- give bonus for matching files in the cwd
    frecency = true,  -- frecency bonus
  },
  sources = {
    lsp_symbols = {
      filter = {
        -- zls reports `const X = struct {...}` as a Constant, so the default
        -- filter (no Constant) hides every type declaration in a Zig file.
        zig = {
          "Class", "Constructor", "Enum", "Field", "Function", "Interface",
          "Method", "Module", "Namespace", "Package", "Property", "Struct",
          "Trait", "Constant",
        },
      },
      pub_only = true,
      transform = hide_private_zig_symbols,
      actions = {
        toggle_pub_only = function(picker)
          picker.opts.pub_only = not picker.opts.pub_only
          picker:refresh()
        end,
      },
      win = {
        -- The results list is a window of its own and is always in normal mode,
        -- so the toggle has to be bound there as well as in the prompt.
        input = {
          keys = {
            ["<a-v>"] = { "toggle_pub_only", mode = { "i", "n" } },
          },
        },
        list = {
          keys = {
            ["<a-v>"] = "toggle_pub_only",
          },
        },
      },
    },
  },
  win = {
    input = {
      keys = {
        ["q"] = "close",
        ["<a-i>"] = { { "toggle_ignored", "toggle_hidden" }, mode = { "i", "n" } },
        ["<c-l>"] = { "loclist", mode = { "i", "n" } },
      },
    },
  },
}
