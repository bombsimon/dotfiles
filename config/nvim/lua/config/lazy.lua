-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end

vim.opt.rtp:prepend(lazypath)

-- Make sure to setup `mapleader` and `maplocalleader` before
-- loading lazy.nvim so that mappings are correct.
-- This is also a good place to setup other settings (vim.opt)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    -- import your plugins
    { import = "plugins" },

    -- Opt out of releases for plugins whose latest tag is over a year behind
    -- an active default branch, these are tracked via the lockfile instead.
    -- Dependency-only plugins stay lazy so they still load with their parent.
    { "folke/which-key.nvim", version = false },
    { "hrsh7th/nvim-cmp", version = false },
    { "jay-babu/mason-null-ls.nvim", version = false },
    { "mfussenegger/nvim-dap", version = false },
    { "nvim-lua/plenary.nvim", version = false },
    { "nvim-tree/nvim-web-devicons", version = false },
    { "MunifTanjim/nui.nvim", version = false, lazy = true },
    { "nvim-neotest/nvim-nio", version = false, lazy = true },
    { "nvim-telescope/telescope-live-grep-args.nvim", version = false, lazy = true },
    { "rcarriga/nvim-dap-ui", version = false, lazy = true },
  },

  -- Follow tagged releases instead of every commit on the default branch to
  -- reduce exposure to compromised commits. Plugins without tags fall back to HEAD.
  defaults = {
    version = "*",
  },

  -- automatically check for plugin updates
  checker = { enabled = true },
})
