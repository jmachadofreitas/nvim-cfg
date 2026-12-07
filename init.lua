--[[

Neovim Configuration

Quick start:
  - Learn the basics with `:Tutor`
  - Read `:help`
  - Search the help tags with `<space>sh`

Package management:
  - Inspect plugin state and pending updates:
      :ConfigStatus or vim.pack.update(nil, { offline = true })
  - Update plugins:
      :ConfigUpdate or :lua vim.pack.update()

Troubleshooting:
  - Run `:checkhealth` if startup, providers, or plugins misbehave

Navigation notes:
  - Folding:
      za  toggle fold under cursor
      zj  next fold
      zk  previous fold
      zR  open all folds
      zM  close all folds

Learning Lua:
  - https://learnxinyminutes.com/docs/lua/
  - `:help lua-guide`
  - https://neovim.io/doc/user/lua-guide.html

--]]

-- ============================================================
-- OPTIONS
-- Core Neovim settings, leaders, options
-- ============================================================
-- {{{ OPTIONS
do
  -- Enable faster startup by caching compiled Lua modules
  vim.loader.enable()

  -- Set <space> as the leader key
  -- See `:help mapleader`
  --  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
  vim.g.mapleader = ' '
  vim.g.maplocalleader = ' '

  -- Set to true if you have a Nerd Font installed and selected in the terminal
  vim.g.have_nerd_font = true

  -- [[ Setting options ]]
  --  See `:help vim.o`
  -- NOTE: For more options, you can see `:help option-list`

  -- Make line numbers default
  vim.o.number = true
  -- You can also add relative line numbers, to help with jumping.
  --  Experiment for yourself to see if you like it!
  vim.o.relativenumber = true

  -- Enable mouse mode, can be useful for resizing splits for example!
  vim.o.mouse = 'a'

  -- Don't show the mode, since it's already in the status line
  vim.o.showmode = false

  -- Sync clipboard between OS and Neovim.
  --  Schedule the setting after `UiEnter` because it can increase startup-time.
  --  Remove this option if you want your OS clipboard to remain independent.
  --  See `:help 'clipboard'`
  vim.schedule(function() vim.o.clipboard = 'unnamedplus' end)

  -- Enable break indent
  vim.o.breakindent = true

  -- Enable undo/redo changes even after closing and reopening a file
  vim.o.undofile = true

  -- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
  vim.o.ignorecase = true
  vim.o.smartcase = true

  -- Keep signcolumn on by default
  vim.o.signcolumn = 'yes'

  -- Decrease update time
  vim.o.updatetime = 250

  -- Decrease mapped sequence wait time
  vim.o.timeoutlen = 300

  -- Configure how new splits should be opened
  vim.o.splitright = true
  vim.o.splitbelow = true

  -- Make `:find` recurse under the working directory and improve command-line completion.
  vim.opt.path:append '**'
  vim.opt.wildmode = { 'longest:full', 'full' }
  vim.opt.wildoptions = 'pum,fuzzy'

  -- Sets how neovim will display certain whitespace characters in the editor.
  --  See `:help 'list'`
  --  and `:help 'listchars'`
  --
  --  Notice listchars is set using `vim.opt` instead of `vim.o`.
  --  It is very similar to `vim.o` but offers an interface for conveniently interacting with tables.
  --   See `:help lua-options`
  --   and `:help lua-guide-options`
  vim.o.list = true
  vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

  -- Preview substitutions live, as you type!
  vim.o.inccommand = 'split'

  -- Show which line your cursor is on
  vim.o.cursorline = true

  -- Minimal number of screen lines to keep above and below the cursor.
  vim.o.scrolloff = 10

  -- if performing an operation that would fail due to unsaved changes in the buffer (like `:q`),
  -- instead raise a dialog asking if you wish to save the current file(s)
  -- See `:help 'confirm'`
  vim.o.confirm = true
end -- }}}

-- ============================================================
-- KEYMAPS & AUTOCMDS
-- basic keymaps, basic autocmds
-- ============================================================
-- {{{ KEYMAPS & AUTOCMDS
do
  -- [[ Basic Keymaps ]]
  --  See `:help vim.keymap.set()`
  -- Clear highlights on search when pressing <Esc> in normal mode
  --  See `:help hlsearch`
  vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

  local function close_auxiliary_windows()
    local closed = false

    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      local buf = vim.api.nvim_win_get_buf(win)
      local filetype = vim.bo[buf].filetype
      local buftype = vim.bo[buf].buftype

      local is_auxiliary = buftype == 'quickfix' -- quickfix and location lists
        or filetype == 'help' -- :help buffers
        or filetype == 'man' -- :Man buffers
        or filetype == 'trouble' -- optional Trouble panel

      if is_auxiliary and #vim.api.nvim_tabpage_list_wins(0) > 1 then
        vim.api.nvim_win_close(win, true)
        closed = true
      end
    end

    return closed
  end

  vim.keymap.set('i', '<C-c>', '<Esc>', { desc = 'Exit insert mode' })

  vim.keymap.set('n', '<C-c>', function()
    if not close_auxiliary_windows() then vim.cmd 'nohlsearch' end
  end, { desc = 'Close lists/docs or clear search highlight' })

  -- Diagnostic Config & Keymaps
  --  See `:help vim.diagnostic.Opts`
  vim.diagnostic.config {
    update_in_insert = false,
    severity_sort = true,
    float = { border = 'rounded', source = 'if_many' },
    underline = { severity = { min = vim.diagnostic.severity.WARN } },

    -- Can switch between these as you prefer
    virtual_text = true, -- Text shows up at the end of the line
    virtual_lines = false, -- Text shows up underneath the line, with virtual lines

    -- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
    jump = {
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float {
          bufnr = bufnr,
          scope = 'cursor',
          focus = false,
        }
      end,
    },
  }

  vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

  -- Hide or show diagnostics (LSP, markdownlint, ...) in the current buffer.
  vim.keymap.set('n', '<leader>td', function()
    vim.diagnostic.enable(not vim.diagnostic.is_enabled { bufnr = 0 }, { bufnr = 0 })
  end, { desc = '[T]oggle [D]iagnostics in buffer' })

  -- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
  -- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
  -- is not what someone will guess without a bit more experience.
  --
  -- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
  -- or just use <C-\><C-n> to exit terminal mode
  vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

  -- TIP: Disable arrow keys in normal mode
  -- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
  -- vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
  -- vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
  -- vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

  -- Keybinds to make split navigation easier.
  --  Use CTRL+<hl> to switch between left/right windows
  --  (CTRL+<jk> walk the quickfix list, see below; use <C-w>j / <C-w>k for vertical moves)
  --
  --  See `:help wincmd` for a list of all window commands
  vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
  vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })

  -- NOTE: Some terminals have colliding keymaps or are not able to send distinct keycodes
  -- vim.keymap.set("n", "<C-S-h>", "<C-w>H", { desc = "Move window to the left" })
  -- vim.keymap.set("n", "<C-S-l>", "<C-w>L", { desc = "Move window to the right" })
  -- vim.keymap.set("n", "<C-S-j>", "<C-w>J", { desc = "Move window to the lower" })
  -- vim.keymap.set("n", "<C-S-k>", "<C-w>K", { desc = "Move window to the upper" })

  -- File and buffer actions
  vim.keymap.set({ 'n', 'i', 'v' }, '<C-s>', '<cmd>write<CR>', { desc = 'Save buffer' })
  vim.keymap.set('n', '<C-x><C-f>', ':find ', { desc = 'Find file' })
  vim.keymap.set('n', '<C-x>k', '<cmd>confirm bdelete<CR>', { desc = 'Kill buffer' })
  vim.keymap.set('n', '<C-x><C-s>', '<cmd>wall<CR>', { desc = 'Write all buffers' })

  -- highlights under cursor
  vim.keymap.set('n', '<leader>ui', vim.show_pos, { desc = 'Inspect Pos' })

  -- leave insert mode (<C-c> is mapped above)
  vim.keymap.set('i', 'jk', '<Esc>', { desc = 'Exit insert mode' })
  -- vim.keymap.set("i", "kk", "<Esc>", { desc = "Exit insert mode" } )

  -- move lines
  vim.keymap.set('n', '<A-j>', '<cmd>m .+1<cr>==', { desc = 'Move down' })
  vim.keymap.set('n', '<A-k>', '<cmd>m .-2<cr>==', { desc = 'Move up' })
  vim.keymap.set('i', '<A-j>', '<esc><cmd>m .+1<cr>==gi', { desc = 'Move down' })
  vim.keymap.set('i', '<A-k>', '<esc><cmd>m .-2<cr>==gi', { desc = 'Move up' })
  vim.keymap.set('v', '<A-j>', ":m '>+1<cr>gv=gv", { desc = 'Move down' })
  vim.keymap.set('v', '<A-k>', ":m '<-2<cr>gv=gv", { desc = 'Move up' })

  -- buffers
  vim.keymap.set('n', '<leader>bl', '<cmd>buffers<cr>', { desc = 'List Buffers' })
  -- vim.keymap.set('n', '<space>p', '<cmd>bprevious<cr>', { desc = 'Prev buffer' })
  -- vim.keymap.set('n', '<space>n', '<cmd>bnext<cr>', { desc = 'Next buffer' })
  vim.keymap.set('n', '[b', '<cmd>bprevious<cr>', { desc = 'Prev buffer' })
  vim.keymap.set('n', ']b', '<cmd>bnext<cr>', { desc = 'Next buffer' })
  vim.keymap.set('n', '<leader>bb', '<cmd>e #<cr>', { desc = 'Switch to Other Buffer' })
  vim.keymap.set('n', '<leader>`', '<cmd>e #<cr>', { desc = 'Switch to Other Buffer' })
  vim.keymap.set('n', '<leader>bd', '<cmd>bd<cr>', { desc = 'Delete Buffers' })
  vim.keymap.set('n', '<leader>bn', '<cmd>enew<cr>', { desc = 'New Buffer' })

  -- delete to black hole register
  vim.keymap.set({ 'n', 'v' }, '<leader>d', [["_d]], { desc = 'Delete to Black-Hole register' })

  -- quickfix list (j = down = next)
  vim.keymap.set('n', '<leader>xq', '<cmd>copen<cr>', { desc = 'Quickfix List' })
  vim.keymap.set('n', '<C-j>', '<cmd>cnext<CR>zz', { desc = 'Next quickfix item' })
  vim.keymap.set('n', '<C-k>', '<cmd>cprev<CR>zz', { desc = 'Previous quickfix item' })

  -- location list (j = down = next)
  vim.keymap.set('n', '<leader>xl', '<cmd>lopen<cr>', { desc = 'Location List' })
  vim.keymap.set('n', '<leader>j', '<cmd>lnext<CR>zz', { desc = 'Next location item' })
  vim.keymap.set('n', '<leader>k', '<cmd>lprev<CR>zz', { desc = 'Previous location item' })

  -- tabs
  vim.keymap.set('n', '<leader><tab><tab>', '<cmd>tabnew %<cr>', { desc = 'Open current buffer in new Tab' })
  vim.keymap.set('n', '<leader><tab>n', '<cmd>tabnew<cr>', { desc = 'Open new Tab' })
  vim.keymap.set('n', '<leader><tab>l', '<cmd>tablast<cr>', { desc = 'Last Tab' })
  vim.keymap.set('n', '<leader><tab>f', '<cmd>tabfirst<cr>', { desc = 'First Tab' })
  vim.keymap.set('n', '<leader><tab>]', '<cmd>tabnext<cr>', { desc = 'Next Tab' })
  vim.keymap.set('n', '<leader><tab>d', '<cmd>tabclose<cr>', { desc = 'Close Tab' })
  vim.keymap.set('n', '<leader><tab>[', '<cmd>tabprevious<cr>', { desc = 'Previous Tab' })

  -- shortcuts
  vim.keymap.set('n', '<leader>i', 'gg=G<C-o>', { desc = 'Autoindent file' }) -- autoindent
  vim.keymap.set('n', '<leader><cr>', '<cmd>source %<cr>', { desc = 'Source current file' })
  vim.keymap.set('n', '<leader>xx', '<cmd>!chmod +x %<cr>', { desc = 'Make current file executable' })

  -- auto-closing brackets
  -- vim.keymap.set("i", '"', '""<left>')
  -- vim.keymap.set("i", "'", "''<left>")
  vim.keymap.set('i', '(', '()<left>')
  vim.keymap.set('i', '[', '[]<left>')
  vim.keymap.set('i', '{', '{}<left>')
  vim.keymap.set('i', '{<CR>', '{<CR>}<ESC>O')
  vim.keymap.set('i', '{;<CR>', '{<CR>};<ESC>O')

  -- keywordprg
  vim.keymap.set('n', '<leader>K', '<cmd>norm! K<cr>', { desc = 'Keywordprg' })

  -- [[ Basic Autocommands ]]
  --  See `:help lua-guide-autocommands`

  -- Highlight when yanking (copying) text
  --  Try it with `yap` in normal mode
  --  See `:help vim.hl.on_yank()`
  vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight when yanking (copying) text',
    group = vim.api.nvim_create_augroup('cfg-highlight-yank', { clear = true }),
    callback = function() vim.hl.on_yank() end,
  })

  -- Make prose files comfortable to read and edit without affecting code buffers.
  vim.api.nvim_create_autocmd('FileType', {
    desc = 'Enable wrapping and spelling for prose',
    group = vim.api.nvim_create_augroup('cfg-prose', { clear = true }),
    pattern = { 'gitcommit', 'markdown', 'text' },
    callback = function()
      vim.opt_local.wrap = true
      vim.opt_local.spell = true
    end,
  })

  -- Remove whitespace on save
  vim.api.nvim_create_autocmd('BufWritePre', {
    desc = 'Remove whitespace on save',
    group = vim.api.nvim_create_augroup('cfg-trim-whitespace', { clear = true }),
    pattern = '*',
    command = ':%s/\\s\\+$//e',
  })

  -- Small maintenance commands for this config.
  vim.api.nvim_create_user_command('ConfigStatus', function() vim.pack.update(nil, { offline = true }) end, {
    desc = 'Inspect plugin state and pending updates',
  })
  vim.api.nvim_create_user_command('ConfigUpdate', function() vim.pack.update() end, {
    desc = 'Fetch plugin updates for this config',
  })
end -- }}}

-- ============================================================
-- PLUGIN MANAGER
-- vim.pack intro, build hooks
-- ============================================================
-- {{{  PLUGIN MANAGER
do
  --  [[ Intro to `vim.pack` ]]
  -- `vim.pack` is a new plugin manager built into Neovim,
  --  which provides a Lua interface for installing and managing plugins.
  --
  --  See `:help vim.pack`, `:help vim.pack-examples` or the
  --  excellent blog post from the creator of vim.pack and mini.nvim:
  --  https://echasnovski.com/blog/2026-03-13-a-guide-to-vim-pack
  --
  --  Throughout the rest of the config there will be examples
  --  of how to install and configure plugins using `vim.pack`.
  --
  --  In this section we set up some autocommands to run build
  --  steps for certain plugins after they are installed or updated.

  -- [[ Installing and Configuring Plugins ]]
  --
  -- To install a plugin simply call `vim.pack.add` with its git url.
  -- This will download the default branch of the plugin, which will usually be `main` or `master`
  -- You can also have more advanced specs, which we will talk about later.
  --
  -- For most plugins its not enough to install them, you also need to call their `.setup()` to start them.

  local function run_build(name, cmd, cwd)
    local result = vim.system(cmd, { cwd = cwd }):wait()
    if result.code ~= 0 then
      local stderr = result.stderr or ''
      local stdout = result.stdout or ''
      local output = stderr ~= '' and stderr or stdout
      if output == '' then output = 'No output from build command.' end
      vim.notify(('Build failed for %s:\n%s'):format(name, output), vim.log.levels.ERROR)
    end
  end

  -- This autocommand runs after a plugin is installed or updated and
  --  runs the appropriate build command for that plugin if necessary.
  --
  -- See `:help vim.pack-events`
  vim.api.nvim_create_autocmd('PackChanged', {
    group = vim.api.nvim_create_augroup('cfg-pack-build', { clear = true }),
    callback = function(ev)
      local name = ev.data.spec.name
      local kind = ev.data.kind
      if kind ~= 'install' and kind ~= 'update' then return end

      if name == 'telescope-fzf-native.nvim' and vim.fn.executable 'make' == 1 then
        run_build(name, { 'make' }, ev.data.path)
        return
      end

      if name == 'LuaSnip' then
        if vim.fn.has 'win32' ~= 1 and vim.fn.executable 'make' == 1 then run_build(name, { 'make', 'install_jsregexp' }, ev.data.path) end
        return
      end

      if name == 'nvim-treesitter' then
        if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
        vim.cmd 'TSUpdate'
        return
      end
    end,
  })
end

---Because most plugins are hosted on GitHub, you can use the helper
---function to have less repetition in the following sections.
---@param repo string
---@return string
function GH(repo) return 'https://github.com/' .. repo end
_G.gh = GH -- Make the GitHub URL helper available to all configuration modules.

-- }}}

-- ============================================================
-- PLUGIN CONFIGURATION
-- non-optional plugin setup modules
-- ============================================================
-- Plugin setup is loaded explicitly below from `lua/config/*.lua`.
-- NOTE: Use `gf` on a `require 'config.*'` line to open that module.
require 'config.ui'
require 'config.telescope'
require 'config.treesitter'
require 'config.lsp'
require 'config.formatting'
require 'config.autocomplete'
require 'config.oil'

-- Auto-load modules in lua/config
-- require('config.utils').require_all {
--   exclude = { 'utils.lua' },
-- }

-- ============================================================
-- OPTIONALS
-- optional.plugins.* examples
-- ============================================================
-- {{{ OPTIONALS
do
  --  Uncomment any of the lines below to enable them (you will need to restart nvim).
  require 'optional.plugins.debug'
  require 'optional.plugins.lint'
  require 'optional.plugins.lazygit' -- floating LazyGit terminal (<leader>gg)
  -- require 'optional.plugins.neogit' -- Magit-style Git interface (<leader>gg, replaces lazygit)
  -- require 'optional.plugins.trouble' -- diagnostics and quickfix panel (overrides <leader>xx/xq/xl)
  -- require 'optional.plugins.spectre' -- project-wide search and replace
  -- require 'optional.plugins.neo-tree' -- alternative file explorer (\ shadows oil's \\)
  -- require 'optional.plugins.indent_line'
  -- require 'optional.plugins.autopairs' -- remove the auto-closing bracket keymaps above first
  require('optional.plugins.c_pair').setup() -- pair C/C++ source files and headers
  require('optional.plugins.marquee').setup() -- better UX around native marks
  -- require 'optional.plugins.marks_nvim'
end -- }}}

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: set foldmethod=marker foldlevelstart=99 ts=2 sts=2 sw=2 et:
