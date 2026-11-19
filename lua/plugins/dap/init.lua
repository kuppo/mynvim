local dap_adapters = {
  -- lldb-dap
  lldb = {
    type = "executable",
    command = vim.fn.exepath("lldb-dap"),
  },
  -- codelldb
  codelldb = {
    type = "executable",
    command = vim.fn.exepath("codelldb"),
    detached = (vim.fn.has("win32") or vim.fn.has("win64")) == 0,
  },
  gdb = {
    type = "executable",
    command = vim.fn.exepath("gdb"),
    args = {
      "--interpreter=dap",
      "--eval-command",
      "set style enabled on",
      "--eval-command",
      "set print pretty on",
    },
  },
  cppdbg = {
    id = "cppdbg",
    type = "executable",
    command = vim.fn.exepath("OpenDebugAD7"),
  },
}

local dap_configurations_gdb = {
  {
    name = "Choose and run executable ... (GDB)",
    type = "gdb",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
    args = {},
  },
  {
    name = "Launch debug bin (GDB)",
    type = "gdb",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/build/debug/bin/", "file")
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
    args = {},
  },
  {
    name = "Arm STM32F1 flash and debug ... (OpenOCD + ArmGDB)",
    type = "cppdbg",
    request = "launch",
    -- Path to your compiled ELF binary
    program = function()
      return vim.fn.input(
        "Path to executable: ",
        vim.fn.getcwd() .. "/build/debug/bin/firmware.elf",
        "file"
      )
    end,
    cwd = "${workspaceFolder}",
    stopAtEntry = true,
    MIMode = "gdb",
    miDebuggerPath = vim.fn.exepath("arm-none-eabi-gdb"),
    setupCommands = {
      {
        text = "target extended-remote localhost:3333",
        description = "Connect to GDB server",
        ignoreFailures = false,
      },
      {
        text = "monitor reset halt",
        description = "Reset and halt target",
        ignoreFailures = false,
      },
      {
        text = "file ${workspaceFolder}/build/debug/bin/firmware.elf",
        description = "Load debug symbols",
        ignoreFailures = false,
      },
      {
        text = "load",
        description = "Flash firmware to target chip",
        ignoreFailures = false,
      },
      {
        text = "monitor reset init",
        description = "Re-initialize target post-flash",
        ignoreFailures = false,
      },
    },
    externalConsole = false,
  },
}

local dap_configurations_codelldb = {
  {
    name = "Choose and run executable ... (CodeLLDB)",
    type = "codelldb",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
    args = {},
  },
  {
    name = "Launch debug bin (CodeLLDB)",
    type = "codelldb",
    request = "launch",
    program = function()
      return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/build/debug/bin/", "file")
    end,
    cwd = "${workspaceFolder}",
    stopOnEntry = false,
    args = {},
  },
}

return {
  {
    "mfussenegger/nvim-dap",

    cmd = {
      "DapContinue",
      "DapDisconnect",
      "DapNew",
      "DapTerminate",
      "DapRestartFrame",
      "DapStepInto",
      "DapStepOut",
      "DapStepOver",
      "DapPause",
      "DapEval",
      "DapToggleRepl",
      "DapClearBreakpoints",
      "DapToggleBreakpoint",
      "DapSetLogLevel",
      "DapShowLog",
    },

    keys = {
      {
        "<leader>dd",
        ":DapContinue<cr>",
        desc = "Dap Continue",
        silent = true,
      },
      {
        "<Leader>dn",
        ":DapNew<cr>",
        desc = "New session",
        silent = true,
      },
      {
        "<Leader>db",
        ":DapToggleBreakpoint<cr>",
        desc = "Toggle breakpoint",
        silent = true,
      },
      {
        "<Leader>dB",
        function()
          require("dap").set_breakpoint(vim.fn.input("Condition: "))
        end,
        desc = "Conditional breakpoint",
      },
      {
        "<Leader>dp",
        function()
          require("dap").set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
        end,
        desc = "breakpoint with message: ",
      },
    },

    dependencies = {
      "Jorenar/nvim-dap-disasm",
      "igorlfs/nvim-dap-view",
      "rcarriga/nvim-dap-ui",
    },

    config = function()
      local dap = require("dap")
      vim.keymap.set("n", "<F5>", ":DapContinue<cr>", { desc = "Start/Continue", silent = true })
      vim.keymap.set("n", "<F6>", ":DapRestartFrame<cr>", { desc = "Restart", silent = true })
      vim.keymap.set("n", "<F7>", ":DapTerminate<cr>", { desc = "Terminate", silent = true })
      vim.keymap.set("n", "<F9>", ":DapStepBack<cr>", { desc = "Step back", silent = true })
      vim.keymap.set("n", "<F10>", ":DapStepOver<cr>", { desc = "Step over", silent = true })
      vim.keymap.set("n", "<F11>", ":DapStepInto<cr>", { desc = "Step into", silent = true })
      vim.keymap.set("n", "<F12>", ":DapStepOut<cr>", { desc = "Step out", silent = true })
      vim.keymap.set("n", "<leader>de", ":DapEval<cr>", { desc = "Eval", silent = true })
      vim.keymap.set(
        "n",
        "<Leader>dr",
        ":DapToggleRepl<cr>",
        { desc = "Toggle REPL", silent = true }
      )
      vim.keymap.set("n", "<Leader>dl", function()
        require("dap").run_last()
      end, { desc = "Run last" })
      vim.keymap.set("n", "<Leader>dq", ":DapTerminate<cr>", {
        desc = "Dap terminate",
        silent = true,
      })
      vim.keymap.set("n", "<Leader>dC", ":DapClearBreakpoints<cr>", {
        desc = "Clear all breakpoints",
        silent = true,
      })
      vim.keymap.set("n", "<Leader>dh", function()
        require("dap.ui.widgets").hover()
      end, { desc = "Hover" })
      vim.keymap.set({ "n", "v" }, "<Leader>dp", function()
        require("dap.ui.widgets").preview()
      end, {
        desc = "Preview widget",
      })
      vim.keymap.set("n", "<Leader>df", function()
        local widgets = require("dap.ui.widgets")
        widgets.centered_float(widgets.frames)
      end, {
        desc = "Center frame",
      })
      vim.keymap.set("n", "<Leader>ds", function()
        local widgets = require("dap.ui.widgets")
        widgets.centered_float(widgets.scopes)
      end, {
        desc = "Center widget",
      })

      dap.adapters = dap_adapters
      dap.configurations.c = vim.list_extend(dap_configurations_gdb, dap_configurations_codelldb)
      dap.configurations.cpp = dap.configurations.c
    end,
  },
  { import = "plugins.dap.dapui" },
  { import = "plugins.dap.dapview" },
  { import = "plugins.dap.dapdisassm" },
}
