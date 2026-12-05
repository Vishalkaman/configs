-- lua/plugins/tailwind.lua
return {
  "luckasRanarison/tailwind-tools.nvim",
  name = "tailwind-tools",
  build = ":UpdateRemotePlugins",
  dependencies = { "nvim-treesitter/nvim-treesitter" },
  opts = {
    server = { override = false }, -- keep your existing LSP setup
    conceal = { enabled = false }, -- toggle on demand instead of always on
  },
  keys = {
    { "<leader>ts", "<cmd>TailwindSortSelection<cr>", mode = "v", desc = "Sort selected Tailwind classes" },
    { "<leader>tS", "<cmd>TailwindSort<cr>",          mode = "n", desc = "Sort buffer Tailwind classes" },
    { "<leader>tc", "<cmd>TailwindConcealToggle<cr>", mode = "n", desc = "Toggle Tailwind conceal" },
    { "]t",         "<cmd>TailwindNextClass<cr>",     mode = "n", desc = "Next Tailwind class" },
    { "[t",         "<cmd>TailwindPrevClass<cr>",     mode = "n", desc = "Prev Tailwind class" },
  },
}
