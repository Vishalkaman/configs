return {
  {
    "janecodelife/cursor-colors.nvim",
    config = function()
      require("cursor-colors").setup({
        normal = {
          bg = "#7E9CD8",
          fg = "#1F1F28",
          shape = "block",
        },
        insert = {
          bg = "#98BB6C",
          fg = "#1F1F28",
          shape = "ver25",
        },
        visual = {
          bg = "#D27E99",
          fg = "#1F1F28",
          shape = "block",
        },
        replace = {
          bg = "#FFA066",
          fg = "#1F1F28",
          shape = "hor20",
        },
      })
    end,
  }
}
