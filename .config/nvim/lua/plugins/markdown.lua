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
  },
}

M.mapping = function()
  local map = vim.keymap.set
  map("n", "<Leader>rm", function()
    require("render-markdown").toggle()
  end, { desc = "  markdown render toggle" })
  map("n", "<Leader>mp", "<cmd>LivePreview start<cr>", { desc = "  markdown browser preview" })
  map("n", "<Leader>mc", "<cmd>LivePreview close<cr>", { desc = "  markdown browser preview close" })
end

return M
