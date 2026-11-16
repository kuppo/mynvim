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

    config = function()
      -- keymaps
      vim.keymap.set(
        "n",
        "<F5>",
        ":DapContinue<cr>",
        { desc = "Start/Continue", silent = true, buffer = true }
      )
      vim.keymap.set(
        "n",
        "<F6>",
        ":DapRestartFrame<cr>",
        { desc = "Restart", silent = true, buffer = true }
      )
      vim.keymap.set(
        "n",
        "<F7>",
        ":DapTerminate<cr>",
        { desc = "Terminate", silent = true, buffer = true }
      )
      vim.keymap.set(
        "n",
        "<F9>",
        ":DapStepBack<cr>",
        { desc = "Step back", silent = true, buffer = true }
      )
      vim.keymap.set(
        "n",
        "<F10>",
        ":DapStepOver<cr>",
        { desc = "Step over", silent = true, buffer = true }
      )
      vim.keymap.set(
        "n",
        "<F11>",
        ":DapStepInto<cr>",
        { desc = "Step into", silent = true, buffer = true }
      )
      vim.keymap.set(
        "n",
        "<F12>",
        ":DapStepOut<cr>",
        { desc = "Step out", silent = true, buffer = true }
      )
      vim.keymap.set(
        "n",
        "<leader>de",
        ":DapEval<cr>",
        { desc = "Eval", silent = true, buffer = true }
      )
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
        buffer = true,
      })
      vim.keymap.set("n", "<Leader>dC", ":DapClearBreakpoints<cr>", {
        desc = "Clear all breakpoints",
        silent = true,
        buffer = true,
      })
      vim.keymap.set("n", "<Leader>dh", function()
        require("dap.ui.widgets").hover()
      end, { desc = "Hover", buffer = true })
      vim.keymap.set({ "n", "v" }, "<Leader>dp", function()
        require("dap.ui.widgets").preview()
      end, {
        desc = "Preview widget",
        buffer = true,
      })
      vim.keymap.set("n", "<Leader>df", function()
        local widgets = require("dap.ui.widgets")
        widgets.centered_float(widgets.frames)
      end, {
        desc = "Center frame",
        buffer = true,
      })
      vim.keymap.set("n", "<Leader>ds", function()
        local widgets = require("dap.ui.widgets")
        widgets.centered_float(widgets.scopes)
      end, {
        desc = "Center widget",
        buffer = true,
      })

      local dap = require("dap")

      local openocd_job_id = nil
      local function start_openocd()
        if openocd_job_id then
          vim.fn.jobstop(openocd_job_id)
          openocd_job_id = nil
        end
        openocd_job_id = vim.fn.jobstart({
          "openocd",
          "-f",
          "interface/stlink-v2.cfg",
          "-f",
          "target/stm32f1x.cfg",
        }, {
          on_stderr = function(_, data)
            for _, line in ipairs(data) do
              -- Print errors if OpenOCD fails to connect to the ST-LINK or chip
              if line:match("Error") then
                vim.schedule(function()
                  vim.notify("OpenOCD: " .. line, vim.log.levels.ERROR)
                end)
              end
            end
          end,
        })
        vim.wait(500)
      end
      local function stop_openocd()
        if openocd_job_id then
          vim.fn.jobstop(openocd_job_id)
          openocd_job_id = nil
        end
      end

      -- Automatically clean up OpenOCD when debugging ends or crashes
      dap.listeners.before.event_terminated["openocd_cleanup"] = stop_openocd
      dap.listeners.before.event_exited["openocd_cleanup"] = stop_openocd
      dap.listeners.before.disconnect["openocd_cleanup"] = stop_openocd

      dap.adapters = {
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
      }

      dap.configurations.cpp = {
        {
          name = "Choose executable ...",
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
          name = "Launch executable",
          type = "codelldb",
          request = "launch",
          program = function()
            return vim.fn.input(
              "Path to executable: ",
              vim.fn.getcwd() .. "/build/debug/bin/",
              "file"
            )
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
          args = {},
        },
        {
          name = "Launch tests ...",
          type = "codelldb",
          request = "launch",
          program = function()
            return vim.fn.input("Path to test: ", vim.fn.getcwd() .. "/build/tests/", "file")
          end,
          cwd = "${workspaceFolder}",
          stopOnEntry = false,
          args = {},
        },
        {
          name = "Flash & Debug STM32 (OpenOCD + codelldb)",
          type = "codelldb",
          request = "launch",
          program = function()
            local path = vim.fn.input(
              "Path to ELF: ",
              vim.fn.getcwd() .. "/build/debug/bin/firmware.elf",
              "file"
            )
            if path == "" then return dap.ABORT end

            -- TODO: add logic to handler openocd error here
            start_openocd()
            return path
          end,
          -- targetCreateCommands = {
          --   "target create ${program}",
          -- },
          processCreateCommands = {
            "gdb-remote localhost:3333",
            "process plugin packet monitor reset halt",
            "process plugin packet monitor program ${workspaceFolder}/build/debug/bin/firmware.elf verify",
            "process plugin packet monitor reset init",
          },
        },
      }
      dap.configurations.c = dap.configurations.cpp
    end,

    dependencies = {
      {
        "thehamsta/nvim-dap-virtual-text",

        lazy = true,

        enabled = true,

        opts = {},
      },

      {
        "rcarriga/nvim-dap-ui",

        lazy = true,

        dependencies = { "nvim-neotest/nvim-nio" },

        config = function()
          local dap, dapui = require("dap"), require("dapui")

          -- setup
          dapui.setup({
            element_mappings = {
              scopes = {
                watch = "w",
              },
            },
            controls = {
              icons = {
                disconnect = "",
                pause = "",
                play = " F5",
                run_last = " F6",
                step_back = " F9",
                step_into = " F11",
                step_out = " F12",
                step_over = " F10",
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
            buffer = true,
            desc = "Dap UI Toggle",
          })
          vim.keymap.set("n", "<leader>dw", function()
            dapui.elements.watches.add()
          end, {
            buffer = true,
            desc = "Add expression to Watch",
          })
          vim.keymap.set("n", "<leader>dK", function()
            dapui.eval()
          end, {
            buffer = true,
            desc = "Hover eval",
          })
        end,
      },

      {
        "igorlfs/nvim-dap-view",

        enabled = false,

        lazy = true,

        keys = {
          {
            "<leader>dv",
            ":DapViewToggle<cr>",
            buffer = true,
            desc = "Dap View Toggle",
          },
          {
            "<leader>dw",
            function()
              require("dap-view").add_expr()
            end,
            buffer = true,
            desc = "Add expression to Watch",
          },
          {
            "<leader>dt",
            ":DapViewVirtualTextToggle<cr>",
            buffer = true,
            desc = "Dap Virtual text toggle",
          },
          {
            "<leader>dK",
            ":DapViewHover<cr>",
            buffer = true,
            desc = "Dap View Hover",
          },
        },

        opts = {
          winbar = {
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
      },

      {
        "Jorenar/nvim-dap-disasm",

        lazy = true,

        opts = {
          dapview_register = true,
          dapui_register = true,
          columns = {
            "address",
            "instruction",
          },
        },
      },

      {
        "mfussenegger/nvim-dap-python",

        lazy = true,

        config = function()
          local dpy = require("dap-python")
          dpy.setup("uv")
          dpy.test_runner = "pytest"
        end,
      },
    },
  },
}
