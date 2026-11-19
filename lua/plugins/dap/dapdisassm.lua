return {
  "Jorenar/nvim-dap-disasm",

  dependencies = {
    "rcarriga/nvim-dap-ui",
    "igorlfs/nvim-dap-view",
    -- "mfussenegger/nvim-dap",
  },

  lazy = true,

  opts = {
    dapview_register = true,
    dapui_register = true,
    columns = {
      "address",
      "instruction",
    },
  },
}
