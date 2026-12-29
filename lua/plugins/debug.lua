-- One codelldb (Rust, C, C++) debug adapter for every OS. LazyVim's extras define it in several
-- places, and its Rust one looks for a macOS library on Windows. Running Mason's codelldb
-- directly avoids that: it finds its own library.
local windows = vim.fn.has("win32") == 1

local adapter = {
  type = "server",
  host = "127.0.0.1",
  port = "${port}",
  executable = {
    command = vim.fs.joinpath(
      vim.fn.stdpath("data"),
      "mason/packages/codelldb/extension/adapter",
      windows and "codelldb.exe" or "codelldb"
    ),
    args = { "--port", "${port}" },
    detached = not windows,
  },
}

if windows then
  -- Show program output in the debug console instead of a Neovim terminal, which codelldb
  -- attaches to on Windows
  adapter.enrich_config = function(config, on_config)
    on_config(vim.tbl_extend("keep", config, { terminal = "console" }))
  end
end

return {
  {
    "mfussenegger/nvim-dap",
    optional = true,
    opts = function()
      require("dap").adapters.codelldb = adapter
    end,
  },
  {
    "jay-babu/mason-nvim-dap.nvim",
    optional = true,
    opts = {
      handlers = {
        codelldb = function(config)
          config.adapters = adapter
          require("mason-nvim-dap").default_setup(config)
        end,
      },
    },
  },
  {
    "mrcjkb/rustaceanvim",
    optional = true,
    init = function()
      vim.g.rustaceanvim = { dap = { adapter = adapter } }
    end,
  },
}
