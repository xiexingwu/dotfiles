return {
  -- Markdown rendering (kitty graphics for images/mermaid; icons via mini.icons)
  {
    "delphinus/md-render.nvim",
    version = "*",
    ft = "markdown",
    cmd = "MdRender",
    -- stylua: ignore
    keys = {
      { "<leader>ms", function() require("md-render").preview.split({ mods = { vertical = true, split = "belowright" } }) end,       desc = "Markdown: [S]plit" },
      { "<leader>mm", "<Plug>(md-render-toggle)",      desc = "Markdown: toggle in place" },
      { "<leader>mf", "<Plug>(md-render-preview)",     desc = "Markdown: [F]loat" },
      { "<leader>mt", "<Plug>(md-render-preview-tab)", desc = "Markdown: [T]ab" },
      { "<leader>ma", "<Plug>(md-render-auto)",        desc = "Markdown: [A]uto (render outside insert)" },
      { "<leader>mp", "<Cmd>MdRender pager<CR>",       desc = "Markdown: [P]ager" },
    },
  },

  -- Zigdown: render markdown into a terminal preview pane (re-renders on save).
  -- The build also compiles the `zigdown` CLI and links it into ~/.local/bin,
  -- so `:Lazy update` keeps the plugin and the CLI on the same version.
  {
    "jacobcrabill/zigdown",
    build = {
      "zig build zigdown-lua -Dlua -Doptimize=ReleaseFast",
      'zig build -Doptimize=ReleaseSafe && mkdir -p ~/.local/bin && ln -sf "$PWD/zig-out/bin/zigdown" ~/.local/bin/zigdown',
    },
    cmd = { "Zigdown", "ZigdownCancel", "ZigdownFormat", "ZigdownRebuild" },
    opts = { format_width = 100 },
    -- stylua: ignore
    keys = {
      { "<leader>mz", "<Cmd>Zigdown<CR>",       ft = "markdown", desc = "Markdown: [Z]igdown preview" },
      { "<leader>mZ", "<Cmd>ZigdownCancel<CR>", ft = "markdown", desc = "Markdown: stop [Z]igdown auto-render" },
    },
  },
}
