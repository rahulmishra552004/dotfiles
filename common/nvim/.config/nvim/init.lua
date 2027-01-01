-- Syntax and language-specific indentation, with four-space defaults.
vim.cmd("syntax enable")
vim.cmd("filetype plugin indent on")
vim.opt.autoindent = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true
-- Python: a closing ")" on its own line stays at the def's indent (Black style).
vim.g.python_indent = { closed_paren_align_last_line = false }

-- Ctrl+h/j/k/l navigation is provided by vim-tmux-navigator below.
vim.g.mapleader = " "
-- Prefer LF for source files while continuing to recognize Windows CRLF files.
vim.opt.fileformats = { "unix", "dos" }
vim.opt.fileformat = "unix"
vim.opt.fixendofline = true
vim.opt.endofline = true


vim.keymap.set("i", "jk", "<Esc>")
-- Ctrl+Backspace (sent as Ctrl+H) deletes the previous word
vim.keymap.set("i", "<C-h>", "<C-w>", { desc = "Delete previous word" })
vim.keymap.set("c", "<C-h>", "<C-w>", { desc = "Delete previous word" })
vim.keymap.set({ "i", "c" }, "<C-BS>", "<C-w>", { desc = "Delete previous word" })
vim.keymap.set("n", "L", "$", { desc = "End of line" })
vim.keymap.set("n", "H", "^", { desc = "Start of text" })
vim.keymap.set("n", "J", "5j", { desc = "Down 5 lines" })
vim.keymap.set("n", "K", "5k", { desc = "Up 5 lines" })
vim.keymap.set("n", "n", "nzzzv", { desc = "Next search match and center" })
vim.keymap.set("n", "N", "Nzzzv", { desc = "Previous search match and center" })
vim.keymap.set("n", "<leader>w", "<cmd>write<cr>", { desc = "Save" })
vim.keymap.set("n", "<leader>wq", "<cmd>wq<cr>", { desc = "Save and quit" })
vim.keymap.set("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit" })
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlighting" })
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.wrap = true
vim.opt.breakindent = true

-- Move selected lines and keep selections after indenting.
vim.keymap.set("x", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
vim.keymap.set("x", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
vim.keymap.set("x", "<", "<gv", { desc = "Indent selection left" })
vim.keymap.set("x", ">", ">gv", { desc = "Indent selection right" })
-- H / L select to the start of the text / end of the line, like in normal
-- mode. L uses g_ instead of $ so the selection stops before the line break
-- (with $, d or y would also take the newline and join the next line).
vim.keymap.set("x", "H", "^", { desc = "Start of text" })
vim.keymap.set("x", "L", "g_", { desc = "End of line (without line break)" })
vim.keymap.set("x", "q", "<Esc>", { desc = "Leave visual mode" })
vim.keymap.set("x", "<leader>p", '"_dP', { desc = "Paste and preserve copied text" })
vim.keymap.set("n", "<leader>a", "ggVG", { desc = "Select all" })
vim.keymap.set({ "n", "x" }, "<leader>d", '"_d', { desc = "Delete without changing clipboard" })
vim.keymap.set("n", "<leader>bn", "<cmd>bnext<cr>", { desc = "Next buffer" })
vim.keymap.set("n", "<leader>bp", "<cmd>bprevious<cr>", { desc = "Previous buffer" })
vim.keymap.set("n", "<leader>vs", "<cmd>vsplit<cr>", { desc = "Vertical split" })
vim.keymap.set("n", "<leader>sp", "<cmd>split<cr>", { desc = "Horizontal split" })

-- Plain j/k follow wrapped rows; counted motions follow actual lines.
vim.keymap.set("n", "j", function()
  return vim.v.count == 0 and "gj" or "j"
end, { expr = true, desc = "Down one visible row" })
vim.keymap.set("n", "k", function()
  return vim.v.count == 0 and "gk" or "k"
end, { expr = true, desc = "Up one visible row" })

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.scrolloff = 8
vim.opt.undofile = true
vim.opt.clipboard = "unnamedplus"

vim.opt.termguicolors = true
vim.cmd.colorscheme("custom")


----------------TELESCOPE-----------------------
local data = vim.fn.stdpath("data")
local pack = data .. "/site/pack/core/opt"

local plenary = pack .. "/plenary.nvim"
local telescope = pack .. "/telescope.nvim"

vim.opt.rtp:prepend(plenary)
vim.opt.rtp:append(telescope)

package.path = table.concat({
  telescope .. "/lua/?.lua",
  telescope .. "/lua/?/init.lua",
  plenary .. "/lua/?.lua",
  plenary .. "/lua/?/init.lua",
  package.path,
}, ";")

vim.loader.reset()

vim.cmd("runtime plugin/telescope.lua")

local actions = require("telescope.actions")

require("telescope").setup({
  defaults = {
    -- In the picker's normal mode (press <Esc> first): l opens the file, | opens it
    -- in a vertical split, - in a horizontal one, q closes the picker. Not in
    -- insert mode, so these can still be typed in the search. <C-v> / <C-x>
    -- split while typing.
    mappings = {
      n = {
        ["q"] = actions.close,
        ["l"] = actions.select_default,
        ["|"] = actions.select_vertical,
        ["-"] = actions.select_horizontal,
      },
    },
    -- Lua patterns, matched against each path: escape . and - with %.
    -- Applies to every picker (find_files and live_grep).
    -- Open a hidden file with :e path/to/file.
    file_ignore_patterns = {
      -- images, icons, fonts, documents, archives
      "%.png$", "%.jpe?g$", "%.gif$", "%.webp$", "%.ico$", "%.svg$",
      "%.ttf$", "%.otf$", "%.woff2?$",
      "%.pdf$", "%.zip$", "%.gz$",
      -- generated files and local data
      "package%-lock%.json$", "%.pyc$", "%.sqlite3$", "%.dump$",
      "migrations/",
      -- uploads, study notes, tutorial starter files
      "media/", "notes/", "starting%-code/",
    },
  },
})

local builtin = require("telescope.builtin")

vim.keymap.set("n", "<leader><leader>", builtin.find_files, { desc = "Find files" })
vim.keymap.set("n", "<leader>fp", builtin.find_files, { desc = "Find files" })
vim.keymap.set("n", "<leader>fg", builtin.live_grep)


-----------------NEOSCROLL--------------

vim.pack.add({
  "https://github.com/karb94/neoscroll.nvim",
})

require("neoscroll").setup({
  mappings = {
    "<C-d>", -- half-page down
    "<C-u>", -- half-page up
    "<C-f>", -- full-page down
    "<C-b>", -- full-page up
  },

  easing = "quadratic",
  duration_multiplier = 0.8,
  hide_cursor = true,
  stop_eof = true,
  post_hook = function(info)
    if info == "center_cursor" then
      vim.cmd("normal! zz")
    end
  end,
})

vim.keymap.set("n", "<C-d>", function()
  require("neoscroll").ctrl_d({ duration = 250, info = "center_cursor" })
end, { desc = "Scroll down half a page and center" })
vim.keymap.set("n", "<C-u>", function()
  require("neoscroll").ctrl_u({ duration = 250, info = "center_cursor" })
end, { desc = "Scroll up half a page and center" })


local line_endings = vim.api.nvim_create_augroup("normalize_line_endings", {
  clear = true,
})

-- Mixed files can leave literal carriage returns at the end of buffer lines,
-- which Neovim displays as ^M. Remove all trailing carriage returns.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = line_endings,
  callback = function(event)
    local buffer = event.buf

    if vim.bo[buffer].binary
        or not vim.bo[buffer].modifiable
        or vim.bo[buffer].buftype ~= "" then
      return
    end

    local lines = vim.api.nvim_buf_get_lines(buffer, 0, -1, false)
    local changed = false

    for index, line in ipairs(lines) do
      local normalized, replacements = line:gsub("\r+$", "")
      if replacements > 0 then
        lines[index] = normalized
        changed = true
      end
    end

    if changed then
      vim.api.nvim_buf_set_lines(buffer, 0, -1, false, lines)
      vim.bo[buffer].fileformat = "unix"
    end
  end,
})

-- Any text file saved through Neovim is written with LF endings.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = line_endings,
  callback = function(event)
    local buffer = event.buf

    if not vim.bo[buffer].binary and vim.bo[buffer].buftype == "" then
      vim.bo[buffer].fileformat = "unix"
    end
  end,
})

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  {
    "MaxMEllon/vim-jsx-pretty",
    lazy = false,
    init = function()
      vim.g.vim_jsx_pretty_disable_js = 1
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    dir = pack .. "/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({ "python", "html", "javascript", "typescript", "tsx" })
      vim.treesitter.language.register("javascript", "javascriptreact")
      vim.treesitter.language.register("tsx", "typescriptreact")
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter_languages", { clear = true }),
        pattern = { "python", "html", "javascript", "typescript" },
        callback = function()
          vim.treesitter.start()
          if vim.bo.filetype ~= "python" then
            vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
  {
    "christoomey/vim-tmux-navigator",
    lazy = false,
  },
  {
    "mikavilpas/yazi.nvim",

    dependencies = {
      "nvim-lua/plenary.nvim",
    },

    keys = {
      {
        "<leader>y",
        "<cmd>Yazi<cr>",
        desc = "Open Yazi",
      },
    },

    opts = {
	  floating_window_scaling_factor = 0.80,
	  yazi_floating_window_border = "rounded",
	  yazi_floating_window_winblend = 0,

	  keymaps = {
	    open_file_in_vertical_split = "|",
	    open_file_in_horizontal_split = "-",
	    open_file_in_tab = "<C-t>",
	    show_help = "<F1>",
	  },

	  open_for_directories = true,
	}
  },
  -- LSP: mason installs the servers, nvim-lspconfig knows how to start them,
  -- mason-lspconfig enables every server mason has installed.
  -- :Mason opens the installer UI.
  {
    "mason-org/mason-lspconfig.nvim",
    lazy = false,
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = { "basedpyright", "ruff", "ts_ls", "eslint" },
    },
  },
  -- Markdown: headings, tables, checkboxes and code blocks are drawn in the
  -- buffer; the line under the cursor shows the raw text for editing.
  -- Uses the markdown parsers bundled with Neovim. <leader>m toggles it.
  -- Not lazy-loaded on ft: "syntax enable" at the top sets the filetype of a
  -- file given on the command line before lazy is set up, so `nvim x.md`
  -- would open unrendered.
  {
    "MeanderingProgrammer/render-markdown.nvim",
    lazy = false,
    keys = {
      { "<leader>m", "<cmd>RenderMarkdown toggle<cr>", desc = "Toggle markdown rendering" },
    },
    opts = {},
  },
}, { rocks = { enabled = false } })


---------------UNDOTREE----------------------
-- Built into Neovim 0.12, nothing to download. <leader>u opens the tree on the
-- right and closes it again (works from either window). Moving through the
-- tree with j/k undoes/redoes the file live, so stop on the version you want;
-- q closes it. undofile (above) keeps the history after the file is closed.
-- Must stay below require("lazy").setup: lazy resets the runtimepath and
-- would drop a packadd done before it.
vim.cmd.packadd("nvim.undotree")
vim.keymap.set("n", "<leader>u", "<cmd>Undotree<cr>", { desc = "Toggle undo tree" })
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("undotree_window", { clear = true }),
  pattern = "nvim-undotree",
  callback = function(event)
    -- The tree already shows change numbers, so hide the line numbers.
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, desc = "Close undo tree" })
  end,
})


---------------LSP----------------------------
-- Servers are installed by mason (see the lazy list above). This section sets
-- how errors look, Python's settings, autocomplete and the LSP keys.

-- Only errors are marked: one red box at the end of the line, no message,
-- no underline, no sign-column icons. ]d / [d jump between errors only
-- (mapped below); warnings are still listed by <leader>fd. ge (or <C-w>d)
-- shows the full message under the cursor.
vim.diagnostic.config({
  severity_sort = true,
  underline = false,
  signs = false,
  virtual_text = {
    severity = vim.diagnostic.severity.ERROR,
    spacing = 2,
    -- One box per line even when the line has several errors.
    prefix = function(_, index, total)
      return index == total and "■" or ""
    end,
    format = function()
      return ""
    end,
  },
  float = { border = "rounded", source = "if_many" }, -- ge / <C-w>d popup
})
-- The default error colour is a pale pink; make the box red.
vim.api.nvim_set_hl(0, "DiagnosticVirtualTextError", { fg = "#E06C75" })

-- Python: "basic" strictness, and use the project's .venv so `import django`
-- resolves. Install django-types / djangorestframework-types in the .venv too.
vim.lsp.config("basedpyright", {
  settings = {
    basedpyright = {
      analysis = {
        typeCheckingMode = "basic",
        -- Typo checks stay errors: misspelled attributes/methods
        -- (reportAttributeAccessIssue) and wrong or misspelled arguments
        -- (reportCallIssue, default error). Even with the stubs, Django's
        -- dynamic parts (test response.data, "could be None", redis results)
        -- give false errors in the checks below. As warnings they get no red
        -- box but are still listed by <leader>fd.
        diagnosticSeverityOverrides = {
          reportIndexIssue = "warning",
          reportOptionalMemberAccess = "warning",
          reportOptionalOperand = "warning",
          reportOptionalSubscript = "warning",
          reportArgumentType = "warning",
          reportGeneralTypeIssues = "warning",
          reportOperatorIssue = "warning",
          reportAssignmentType = "warning",
        },
      },
      disableOrganizeImports = true, -- ruff handles imports
    },
  },
  before_init = function(_, config)
    local python = config.root_dir and config.root_dir .. "/.venv/bin/python"
    if python and vim.uv.fs_stat(python) then
      config.settings.python = vim.tbl_extend("force", config.settings.python or {}, { pythonPath = python })
    end
  end,
})

-- Autocomplete: open the menu while typing words, not only after "." etc.
-- <C-n>/<C-p> move, <C-y> accepts (also adds missing imports), <C-e> closes.
vim.opt.completeopt = { "menuone", "noselect", "popup" }
local word_chars = {}
for char in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_"):gmatch(".") do
  table.insert(word_chars, char)
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("lsp_attach", { clear = true }),
  callback = function(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then
      return
    end
    local buf = event.buf

    -- K is "up 5 lines" in this config, so hover docs live on gh.
    -- Both documentation popups get a rounded outline.
    vim.keymap.set("n", "gh", function()
      vim.lsp.buf.hover({ border = "rounded" })
    end, { buffer = buf, desc = "LSP hover docs" })
    vim.keymap.set("i", "<C-s>", function()
      vim.lsp.buf.signature_help({ border = "rounded" })
    end, { buffer = buf, desc = "LSP function parameters" })
    -- gd opens the definition in a new split above the current window
    -- (splitbelow is on, so "aboveleft" is needed). gD opens it in the
    -- current window; m' puts it on the jumplist so <C-o> comes back.
    -- Nothing happens if no definition is found; if there are several,
    -- :cnext goes to the others.
    local function goto_definition(split)
      return function()
        vim.lsp.buf.definition({
          on_list = function(list)
            local item = list.items[1]
            local target = vim.fn.bufadd(item.filename)
            vim.bo[target].buflisted = true
            if split then
              vim.cmd("aboveleft split")
            else
              vim.cmd("normal! m'")
            end
            vim.api.nvim_win_set_buf(0, target)
            vim.api.nvim_win_set_cursor(0, { item.lnum, item.col - 1 })
            if #list.items > 1 then
              vim.fn.setqflist({}, " ", list)
              vim.notify(("%d definitions found, :cnext for the next one"):format(#list.items))
            end
          end,
        })
      end
    end
    vim.keymap.set("n", "gd", goto_definition(true), { buffer = buf, desc = "LSP definition in split above" })
    vim.keymap.set("n", "gD", goto_definition(false), { buffer = buf, desc = "LSP definition in this window" })

    -- basedpyright shows the Python docs; ruff is only for lint warnings.
    if client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end

    if client:supports_method("textDocument/completion") then
      local provider = client.server_capabilities.completionProvider
      provider.triggerCharacters = vim.list_extend(vim.deepcopy(word_chars), provider.triggerCharacters or {})
      vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
    end
  end,
})

-- List every error and warning in a Telescope picker.
vim.keymap.set("n", "<leader>fd", builtin.diagnostics, { desc = "List errors and warnings" })

-- ]d / [d skip warnings and hints and stop only on errors. A count works
-- (3]d jumps three errors ahead).
local function jump_error(direction)
  return function()
    vim.diagnostic.jump({ count = direction * vim.v.count1, severity = vim.diagnostic.severity.ERROR })
  end
end
vim.keymap.set("n", "]d", jump_error(1), { desc = "Next error" })
vim.keymap.set("n", "[d", jump_error(-1), { desc = "Previous error" })

-- ge shows the message of the error (or warning) on this line, like <C-w>d.
-- Sits next to gh (hover docs) and gd (definition).
vim.keymap.set("n", "ge", vim.diagnostic.open_float, { desc = "Show error message on this line" })

-- Let vim-tmux-navigator handle internal movement. Hand outer edges to Hyprland.
for key, spec in pairs({ h = {"Left","left"}, j = {"Down","bottom"},
                          k = {"Up","top"}, l = {"Right","right"} }) do
  vim.keymap.set("n", "<C-" .. key .. ">", function()
    if vim.fn.winnr(key) == vim.fn.winnr() and vim.env.HYPRLAND_INSTANCE_SIGNATURE then
      local edge = not vim.env.TMUX
      if vim.env.TMUX and vim.env.TMUX_PANE then
        local status = vim.fn.system({"tmux", "display-message", "-p", "-t", vim.env.TMUX_PANE,
          "#{pane_at_" .. spec[2] .. "} #{window_zoomed_flag}"})
        edge = status:match("^1") or status:match(" 1")
      end
      if edge then
        vim.system({vim.fn.expand("~/.local/bin/sora-focus"), key, "edge"})
        return
      end
    end
    vim.cmd("TmuxNavigate" .. spec[1])
  end, {silent = true, desc = "Focus " .. spec[2] .. " across splits, panes and windows"})
end
