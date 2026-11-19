return {
  "igorlfs/nvim-dap-view",

  enabled = true,

  -- dependencies = "mfussenegger/nvim-dap",

  keys = {
    {
      "<leader>dv",
      ":DapViewToggle<cr>",
      desc = "Dap View Toggle",
    },
    {
      "<leader>dw",
      function()
        require("dap-view").add_expr()
      end,
      desc = "Add expression to Watch",
    },
    {
      "<leader>dt",
      ":DapViewVirtualTextToggle<cr>",
      desc = "Dap Virtual text toggle",
    },
    {
      "<leader>dK",
      ":DapViewHover<cr>",
      desc = "Dap View Hover",
    },
  },

  opts = {
    winbar = {
      default_section = "scopes",
      sections = {
        "watches",
        "scopes",
        "exceptions",
        "breakpoints",
        "threads",
        "repl",
        "sessions",
        "console",
        "disassembly",
      },
      controls = {
        buttons = {
          "play",
          "step_into",
          "step_over",
          "step_out",
          "step_back",
          "run_last",
          "terminate",
          "disconnect",
        },
        enabled = true,
      },
    },
    virtual_text = {
      enabled = true,
    },
    auto_toggle = true,
    icons = {
      step_into = " F11",
      step_out = " F12",
      step_over = " F10",
      collapsed = "󰅂 ",
      disabled = "",
      disconnect = "",
      enabled = "",
      expanded = "󰅀 ",
      filter = "󰈲",
      negate = " ",
      pause = "",
      play = " F5",
      run_last = " F6",
      step_back = " F9",
      terminate = " F7",
    },
  },
}
