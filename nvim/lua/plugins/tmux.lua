return {
  {
    "christoomey/vim-tmux-navigator",
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
    },
    keys = {
      { "<c-j>", "<cmd>TmuxNavigateDown<cr>", desc = "Navigate window down (tmux/nvim)" },
      { "<c-k>", "<cmd>TmuxNavigateUp<cr>", desc = "Navigate window up (tmux/nvim)" },
    },
  },
}
