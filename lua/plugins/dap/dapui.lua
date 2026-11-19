return {
  "rcarriga/nvim-dap-ui",

  lazy = true,

  enabled = false,

  -- dependencies = { "nvim-neotest/nvim-nio", "mfussenegger/nvim-dap" },

  config = function()
    local dap, dapui = require("dap"), require("dapui")
    dapui.setup({
      element_mappings = {
        scopes = {
          watch = "w",
        },
      },
      controls = {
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
      layouts = {
        {
          elements = {
            {
              id = "scopes",
              size = 0.25,
            },
            {
              id = "breakpoints",
              size = 0.25,
            },
            {
              id = "stacks",
              size = 0.25,
            },
            {
              id = "watches",
              size = 0.25,
            },
          },
          position = "right",
          size = 40,
        },
        {
          elements = {
            {
              id = "repl",
              size = 0.4,
            },
            {
              id = "console",
              size = 0.3,
            },
            {
              id = "disassembly",
              size = 0.3,
            },
          },
          position = "bottom",
          size = 15,
        },
      },
    })

    -- auto open ui
    dap.listeners.before.attach.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.launch.dapui_config = function()
      dapui.open()
    end
    dap.listeners.before.event_terminated.dapui_config = function()
      dapui.close()
    end
    dap.listeners.before.event_exited.dapui_config = function()
      dapui.close()
    end

    -- keymap for dapui
    vim.keymap.set("n", "<leader>dv", function()
      dapui.toggle()
    end, {
      desc = "Dap UI Toggle",
    })
    vim.keymap.set("n", "<leader>dw", function()
      dapui.elements.watches.add()
    end, {
      desc = "Add expression to Watch",
    })
    vim.keymap.set("n", "<leader>dK", function()
      dapui.eval()
    end, {
      desc = "Hover eval",
    })
  end,
}
