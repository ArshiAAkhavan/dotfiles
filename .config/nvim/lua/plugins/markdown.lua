local M = {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "echasnovski/mini.nvim",
    },
    ft = { "markdown", "Avante" },
    opts = {
      file_types = { "markdown", "Avante" },
    },
  },
  {
    "brianhuster/live-preview.nvim",
    cmd = "LivePreview",
    config = function()
      require("livepreview.config").set { dynamic_root = true }
    end,
  },
}

-- live-preview.nvim uses one fixed port (5500) and ignores bind errors, so a
-- second nvim session's preview silently lands on the first session's server
-- (404). Give each session its own free port, reused across restarts.
local preview_port -- port this nvim session last previewed on

local function port_is_free(address, port)
  local tcp = vim.uv.new_tcp()
  -- libuv may defer EADDRINUSE from bind() to listen(), so check both.
  local ok = tcp:bind(address, port) and tcp:listen(1, function() end)
  tcp:close()
  return ok == 0
end

local function start_preview()
  local lp_config = require "livepreview.config" -- loads the plugin via lazy
  -- Stop this session's own server first so its port counts as free again.
  require("livepreview").close()

  local address = lp_config.config.address
  local candidates = { preview_port }
  for p = 5500, 5599 do
    candidates[#candidates + 1] = p
  end
  for _, port in ipairs(candidates) do
    if port_is_free(address, port) then
      preview_port = port
      lp_config.set { port = port }
      vim.cmd "LivePreview start"
      return
    end
  end
  vim.notify("live-preview: no free port in 5500-5599", vim.log.levels.ERROR)
end

M.mapping = function()
  local map = vim.keymap.set
  map("n", "<Leader>rm", function()
    require("render-markdown").toggle()
  end, { desc = "  markdown render toggle" })
  map("n", "<Leader>mp", start_preview, { desc = "  markdown browser preview" })
  map("n", "<Leader>mc", "<cmd>LivePreview close<cr>", { desc = "  markdown browser preview close" })
end

return M
