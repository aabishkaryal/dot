-- Lean Neovim for reading and quick edits. Editing-heavy work happens in agent tools,
-- so there is no LSP, completion or debugger here: just a good-looking viewer.

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Options ---------------------------------------------------------------------
local o = vim.opt
o.autoread = true -- pick up files changed on disk (e.g. by an agent)
o.clipboard = "unnamedplus"
o.cursorline = true
o.ignorecase = true
o.smartcase = true
o.hlsearch = false
o.laststatus = 3
o.mouse = ""
o.number = true
o.relativenumber = true
o.scrolloff = 8
o.sidescrolloff = 8
o.signcolumn = "yes"
o.showmode = false
o.splitbelow = true
o.splitright = true
o.swapfile = false
o.termguicolors = true
o.undofile = true
o.updatetime = 300
o.wrap = false
o.linebreak = true
o.tabstop = 2
o.shiftwidth = 2
o.smartindent = true

-- Plugins (lazy.nvim) ------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath })
end
vim.opt.rtp:prepend(lazypath)

local ts_languages = {
  "bash", "comment", "css", "diff", "dockerfile", "git_rebase", "gitcommit", "gitignore",
  "go", "gomod", "html", "javascript", "json", "lua", "make", "markdown", "markdown_inline",
  "python", "regex", "rust", "sql", "toml", "tsx", "typescript", "vim", "vimdoc", "yaml", "zig",
}

require("lazy").setup({
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function() vim.cmd.colorscheme("tokyonight-night") end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function() require("nvim-treesitter").install(ts_languages) end,
  },
  { "nvim-tree/nvim-web-devicons", lazy = true },
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {
      options = { globalstatus = true, component_separators = "", section_separators = "" },
    },
  },
  { "lewis6991/gitsigns.nvim", event = { "BufReadPre", "BufNewFile" }, opts = {} },
  { "lukas-reineke/indent-blankline.nvim", main = "ibl", event = { "BufReadPost", "BufNewFile" }, opts = {} },
  { "MeanderingProgrammer/render-markdown.nvim", ft = "markdown", opts = {} },
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files hidden=true<cr>", desc = "Find files" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Grep" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Buffers" },
      { "<leader>fr", "<cmd>Telescope oldfiles<cr>", desc = "Recent files" },
    },
    config = function()
      require("telescope").setup({
        defaults = { path_display = { "smart" }, file_ignore_patterns = { "%.git/", "node_modules" } },
      })
      require("telescope").load_extension("fzf")
    end,
  },
}, {
  install = { colorscheme = { "tokyonight" } },
  checker = { enabled = false },
  change_detection = { notify = false },
})

-- Keymaps -----------------------------------------------------------------------
local map = vim.keymap.set
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
map("n", "<S-l>", "<cmd>bnext<cr>")
map("n", "<S-h>", "<cmd>bprevious<cr>")
map("v", "<", "<gv")
map("v", ">", ">gv")
map("v", "p", '"_dP')

-- Autocommands ------------------------------------------------------------------
local group = vim.api.nvim_create_augroup("user", { clear = true })

-- Treesitter highlighting for any filetype with an installed parser.
vim.treesitter.language.register("bash", "zsh")
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function() pcall(vim.treesitter.start) end,
})

-- Reload buffers changed on disk.
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  group = group,
  callback = function()
    if vim.fn.mode() ~= "c" and vim.fn.getcmdwintype() == "" then vim.cmd.checktime() end
  end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function() vim.hl.on_yank({ timeout = 100 }) end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "gitcommit", "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "help", "qf", "man" },
  callback = function(ev) map("n", "q", "<cmd>close<cr>", { buffer = ev.buf }) end,
})
