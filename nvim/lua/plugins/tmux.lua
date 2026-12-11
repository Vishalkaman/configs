return {
  {
    "christoomey/vim-tmux-navigator",
    init = function()
      -- Prevent vim-tmux-navigator from binding <C-h/j/k/l> so <C-h>/<C-l> remain dedicated to folding
      vim.g.tmux_navigator_no_mappings = 1
    end,
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
    },
    keys = {
      { "<C-M-h>", "<cmd>TmuxNavigateLeft<cr>", desc = "Navigate window left (tmux/nvim)" },
      { "<C-M-j>", "<cmd>TmuxNavigateDown<cr>", desc = "Navigate window down (tmux/nvim)" },
      { "<C-M-k>", "<cmd>TmuxNavigateUp<cr>", desc = "Navigate window up (tmux/nvim)" },
      { "<C-M-l>", "<cmd>TmuxNavigateRight<cr>", desc = "Navigate window right (tmux/nvim)" },
    },
  },
}
