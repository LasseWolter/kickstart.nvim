-- Set <space> as the leader key
-- See `:help mapleader`
--  NOTE: Must happen before plugins are loaded (otherwise wrong leader will be used)
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Treat _ as a word separator so you can easily jump inside snake case variables
vim.opt.iskeyword:remove '_'

-- browser to use by nvim
vim.g.netrw_browsex_viewer = 'zen'

-- Set to true if you have a Nerd Font installed
vim.g.have_nerd_font = true

-- code folding
vim.opt.foldmethod = 'expr'
vim.opt.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.opt.foldlevel = 99
vim.opt.foldnestmax = 4
-- Toggle current fold (zm is easier to hit and close to c-m which was my IDE mapping)
vim.keymap.set('n', 'zm', 'za')

-- [[ Setting options ]]
-- See `:help vim.opt`
-- NOTE: You can change these options as you wish!
--  For more options, you can see `:help option-list`

-- Make line numbers default
vim.opt.number = true
vim.opt.relativenumber = true
vim.o.cpoptions = vim.o.cpoptions .. 'x' -- stay at serach item when <esc>
vim.keymap.set('n', '<C-k>l', ':set rnu!<cr>')

-- Default tabwidth 4
vim.opt.tabstop = 4

-- Enable mouse mode, can be useful for resizing splits for example!
vim.opt.mouse = 'a'

-- Don't show the mode, since it's already in the status line
vim.opt.showmode = false

-- Enable break indent
vim.opt.breakindent = true

--Don't change EOL at the end of the file
vim.opt.fixeol = false

-- Save undo history
vim.opt.undofile = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.opt.ignorecase = true
vim.opt.smartcase = true
-- Note: incremental search is on by default

-- Keep signcolumn on by default
vim.opt.signcolumn = 'yes'

-- Decrease update time
vim.opt.updatetime = 250

-- Rounded border around floating windows (hover, signature help, diagnostics)
vim.o.winborder = 'rounded'

-- Reload files changed outside Neovim (buffers with unsaved edits are left alone)
vim.opt.autoread = true
vim.api.nvim_create_autocmd({ 'FocusGained', 'BufEnter', 'CursorHold', 'CursorHoldI' }, {
  group = vim.api.nvim_create_augroup('auto-reload', { clear = true }),
  callback = function()
    if vim.fn.mode() ~= 'c' and vim.fn.getcmdwintype() == '' then
      vim.cmd 'checktime'
    end
  end,
})

-- Auto-save modified file buffers when Neovim loses focus (needs tmux
-- focus-events on) and every 30 seconds. Unnamed, special and read-only
-- buffers are skipped.
local function auto_save()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local bo = vim.bo[buf]
    if
      vim.api.nvim_buf_is_loaded(buf)
      and bo.modified
      and bo.buftype == ''
      and bo.modifiable
      and not bo.readonly
      and vim.api.nvim_buf_get_name(buf) ~= ''
    then
      vim.api.nvim_buf_call(buf, function()
        vim.cmd 'silent! update'
      end)
    end
  end
end
vim.api.nvim_create_autocmd('FocusLost', {
  group = vim.api.nvim_create_augroup('auto-save', { clear = true }),
  callback = auto_save,
})
vim.fn.timer_start(30000, function()
  -- Saving mid-insert would fire write hooks (e.g. linting) while typing
  if not vim.fn.mode():match '^[ic]' then
    auto_save()
  end
end, { ['repeat'] = -1 })

-- Decrease mapped sequence wait time
-- Displays which-key popup sooner
vim.opt.timeoutlen = 300

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Sets how neovim will display certain whitespace characters in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
vim.opt.list = true
vim.opt.listchars = { tab = '  ', trail = '·', nbsp = '␣' }

-- Preview substitutions live, as you type!
vim.opt.inccommand = 'split'

-- Show which line your cursor is on
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
vim.opt.scrolloff = 10

-- [[ Basic Keymaps ]]
--  See `:help vim.keymap.set()`

-- Set highlight on search, but clear on pressing <Esc> in normal mode
vim.opt.hlsearch = true
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Diagnostic keymaps
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, { desc = 'Go to previous [D]iagnostic message' })
vim.keymap.set('n', ']d', vim.diagnostic.goto_next, { desc = 'Go to next [D]iagnostic message' })
vim.keymap.set('n', '<leader>d', vim.diagnostic.open_float, { desc = 'Show [D]iagnostic Error messages' }) -- <leader>e is already used for explorer
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, { desc = 'Open diagnostic [Q]uickfix list' })

-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
-- is not what someone will guess without a bit more experience.
--
-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
-- or just use <C-\><C-n> to exit terminal mode
vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- [[ Basic Autocommands ]]
--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.highlight.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

-- [[ Install `lazy.nvim` plugin manager ]]
--    See `:help lazy.nvim.txt` or https://github.com/folke/lazy.nvim for more info
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.loop.fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath }
end ---@diagnostic disable-next-line: undefined-field
vim.opt.rtp:prepend(lazypath)

-- [[ TELESCOPE CUSTOM PICKER ]]
-- shorten path to last N segments, add ellipsis if cut
local function shorten_path(path, keep)
  local parts = {}
  for seg in string.gmatch(path, '[^/]+') do
    table.insert(parts, seg)
  end
  local n = #parts
  if n > keep then
    local start_idx = math.max(n - keep + 1, 1)
    local result = '…'
    for i = start_idx, n do
      result = result .. '/' .. parts[i]
    end
    return result
  else
    return path
  end
end

-- factory for custom entry makers that increases size of the file path column
local function custom_lsp_entry_maker()
  local telescope = require 'telescope'
  local entry_display = require 'telescope.pickers.entry_display'
  local make_entry = require 'telescope.make_entry'
  local displayer = entry_display.create {
    separator = ' | ',
    items = {
      { width = 80 }, -- path+filename column
      { remaining = true },
    },
  }

  local make_display = function(entry)
    return displayer {
      shorten_path(entry.filename, 3) .. ':' .. entry.lnum,
      entry.text,
    }
  end

  return function(entry)
    return make_entry.set_default_entry_mt {
      value = entry,
      ordinal = entry.filename .. ' ' .. entry.text,
      display = make_display,
      filename = entry.filename,
      lnum = entry.lnum,
      col = entry.col,
      text = entry.text,
    }
  end
end

-- [[ Configure and install plugins ]]
--
--  To check the current status of your plugins, run
--    :Lazy
--
--  You can press `?` in this menu for help. Use `:q` to close the window
--
--  To update plugins you can run
--    :Lazy update
--
-- NOTE: Here is where you install your plugins.
require('lazy').setup({
  -- NOTE: Plugins can be added with a link (or for a github repo: 'owner/repo' link).
  {
    'preservim/nerdtree',
    -- NERDTree reads its map variables when the plugin is sourced, so they must be set in init
    init = function()
      vim.g.NERDTreeMapOpenVSplit = 'v'
      vim.g.NERDTreeMapOpenSplit = 's'
    end,
  },
  'tpope/vim-sleuth', -- Detect tabstop and shiftwidth automatically
  'tpope/vim-fugitive',
  'tpope/vim-rhubarb',
  'szw/vim-maximizer',
  -- s{char}{char} jumps to the next match, S to the previous; ; and , repeat
  'justinmk/vim-sneak',
  {
    'ThePrimeagen/harpoon',
    branch = 'harpoon2',
    dependencies = { 'nvim-lua/plenary.nvim' },
  },

  -- NOTE: Plugins can also be added by using a table,
  -- with the first argument being the link and the following
  -- keys can be used to configure plugin behavior/loading/etc.
  --
  -- Use `opts = {}` to force a plugin to be loaded.
  --
  --  This is equivalent to:
  --    require('Comment').setup({})

  -- "gc" to comment visual regions/lines
  { 'numToStr/Comment.nvim', opts = {} },

  -- Here is a more advanced example where we pass configuration
  -- options to `gitsigns.nvim`. This is equivalent to the following Lua:
  --    require('gitsigns').setup({ ... })
  --
  -- See `:help gitsigns` to understand what the configuration keys do
  { -- Adds git related signs to the gutter, as well as utilities for managing changes
    'lewis6991/gitsigns.nvim',
    opts = {
      signs = {
        add = { text = '┃' },
        change = { text = '┃' },
        delete = { text = '_' },
        topdelete = { text = '‾' },
        changedelete = { text = '~' },
        untracked = { text = '┆' },
      },
      on_attach = function(bufnr)
        local gitsigns = require 'gitsigns'

        local function map(mode, l, r, opts)
          opts = opts or {}
          opts.buffer = bufnr
          vim.keymap.set(mode, l, r, opts)
        end

        -- Navigation
        map('n', ']c', function()
          if vim.wo.diff then
            vim.cmd.normal { ']c', bang = true }
          else
            gitsigns.nav_hunk 'next'
          end
        end)

        map('n', '[c', function()
          if vim.wo.diff then
            vim.cmd.normal { '[c', bang = true }
          else
            gitsigns.nav_hunk 'prev'
          end
        end)

        -- Actions
        map('n', '<leader>hs', gitsigns.stage_hunk)
        map('n', '<leader>hr', gitsigns.reset_hunk)
        map('v', '<leader>hs', function()
          gitsigns.stage_hunk { vim.fn.line '.', vim.fn.line 'v' }
        end)
        map('v', '<leader>hr', function()
          gitsigns.reset_hunk { vim.fn.line '.', vim.fn.line 'v' }
        end)
        map('n', '<leader>hS', gitsigns.stage_buffer)
        map('n', '<leader>hu', gitsigns.undo_stage_hunk)
        map('n', '<leader>hR', gitsigns.reset_buffer)
        map('n', '<leader>hp', gitsigns.preview_hunk)
        map('n', '<leader>hb', function()
          gitsigns.blame_line { full = true }
        end)
        map('n', '<leader>ga', gitsigns.blame)
        map('n', '<leader>tb', gitsigns.toggle_current_line_blame)
        map('n', '<leader>hd', gitsigns.diffthis)
        map('n', '<leader>hD', function()
          gitsigns.diffthis '~'
        end)
        map('n', '<leader>td', gitsigns.toggle_deleted)

        -- Text object
        map({ 'o', 'x' }, 'ih', ':<C-U>Gitsigns select_hunk<CR>')
      end,
    },
  },

  -- NOTE: Plugins can specify dependencies.
  --
  -- The dependencies are proper plugin specifications as well - anything
  -- you do for a plugin at the top level, you can do for a dependency.
  --
  -- Use the `dependencies` key to specify the dependencies of a particular plugin

  { -- Fuzzy Finder (files, lsp, etc)
    'nvim-telescope/telescope.nvim',
    branch = 'master', -- 0.1.x still calls the deprecated vim.lsp.util.jump_to_location
    event = 'VimEnter',
    dependencies = {
      'nvim-lua/plenary.nvim',
      { -- If encountering errors, see telescope-fzf-native README for installation instructions
        'nvim-telescope/telescope-fzf-native.nvim',

        -- `build` is used to run some command when the plugin is installed/updated.
        -- This is only run then, not every time Neovim starts up.
        build = 'make',

        -- `cond` is a condition used to determine whether this plugin should be
        -- installed and loaded.
        cond = function()
          return vim.fn.executable 'make' == 1
        end,
      },
      { 'nvim-telescope/telescope-ui-select.nvim' },

      -- Useful for getting pretty icons, but requires a Nerd Font.
      { 'nvim-tree/nvim-web-devicons', enabled = vim.g.have_nerd_font },
    },
    config = function()
      -- Telescope is a fuzzy finder that comes with a lot of different things that
      -- it can fuzzy find! It's more than just a "file finder", it can search
      -- many different aspects of Neovim, your workspace, LSP, and more!
      --
      -- The easiest way to use Telescope, is to start by doing something like:
      --  :Telescope help_tags
      --
      -- After running this command, a window will open up and you're able to
      -- type in the prompt window. You'll see a list of `help_tags` options and
      -- a corresponding preview of the help.
      --
      -- Two important keymaps to use while in Telescope are:
      --  - Insert mode: <c-/>
      --  - Normal mode: ?
      --
      -- This opens a window that shows you all of the keymaps for the current
      -- Telescope picker. This is really useful to discover what Telescope can
      -- do as well as how to actually do it!

      -- [[ Configure Telescope ]]
      -- See `:help telescope` and `:help telescope.setup()`
      require('telescope').setup {
        -- You can put your default mappings / updates / etc. in here
        --  All the info you're looking for is in `:help telescope.setup()`
        --
        defaults = {
          layout_strategy = 'vertical',
          layout_config = {
            vertical = {
              height = 0.95,
              preview_height = 0.65,
            },
          },
          -- <C-s> opens in a horizontal split, matching NERDTree's 's'
          mappings = {
            i = { ['<C-s>'] = 'select_horizontal' },
            n = { ['<C-s>'] = 'select_horizontal' },
          },
        },
        pickers = {
          lsp_references = { entry_maker = custom_lsp_entry_maker() },
          lsp_definitions = { entry_maker = custom_lsp_entry_maker() },
          lsp_implementations = { entry_maker = custom_lsp_entry_maker() },
          lsp_type_definitions = { entry_maker = custom_lsp_entry_maker() },
        },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
        },
      }

      -- Enable Telescope extensions if they are installed
      pcall(require('telescope').load_extension, 'fzf')
      pcall(require('telescope').load_extension, 'ui-select')

      -- See `:help telescope.builtin`
      local builtin = require 'telescope.builtin'
      vim.keymap.set('n', '<leader>sh', builtin.help_tags, { desc = '[S]earch [H]elp' })
      vim.keymap.set('n', '<leader>sk', builtin.keymaps, { desc = '[S]earch [K]eymaps' })
      vim.keymap.set('n', '<leader>sf', builtin.find_files, { desc = '[S]earch [F]iles' })
      vim.keymap.set('n', '<leader>sa', function()
        builtin.find_files { hidden = true, no_ignore = true, no_ignore_parent = true }
      end, { desc = '[S]earch [All] files' })
      vim.keymap.set('n', '<leader>sw', builtin.grep_string, { desc = '[S]earch current [W]ord' })
      vim.keymap.set('n', '<leader>sv', builtin.git_files, { desc = '[S]earch [V]ersion control' })
      vim.keymap.set('n', '<leader>sd', builtin.diagnostics, { desc = '[S]earch [D]iagnostics' })
      vim.keymap.set('n', '<leader>sr', builtin.resume, { desc = '[S]earch [R]esume' })
      vim.keymap.set('n', '<leader>s.', builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
      vim.keymap.set('n', '<leader><leader>', builtin.buffers, { desc = '[ ] Find existing buffers' })
      vim.keymap.set('n', '<leader>gb', builtin.git_branches)
      vim.keymap.set('n', '<leader>sg', builtin.live_grep, { desc = '[S]earch by [G]rep' })

      -- Slightly advanced example of overriding default behavior and theme
      vim.keymap.set('n', '<leader>/', function()
        -- You can pass additional configuration to Telescope to change the theme, layout, etc.
        builtin.current_buffer_fuzzy_find(require('telescope.themes').get_dropdown {
          winblend = 10,
          previewer = false,
        })
      end, { desc = '[/] Fuzzily search in current buffer' })

      -- It's also possible to pass additional configuration options.
      --  See `:help telescope.builtin.live_grep()` for information about particular keys
      vim.keymap.set('n', '<leader>s/', function()
        builtin.grep_string {
          only_sort_text = true,
          path_display = { 'smart' },
          word_match = '-w',
          search = '',
        }
      end, { desc = '[S]earch by [G]rep (fuzzy)' })

      -- Shortcut for searching your Neovim configuration files
      vim.keymap.set('n', '<leader>sn', function()
        builtin.find_files { cwd = vim.fn.stdpath 'config' }
      end, { desc = '[S]earch [N]eovim files' })
    end,
  },

  { -- LSP Configuration & Plugins
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Automatically install LSPs and related tools to stdpath for Neovim
      'williamboman/mason.nvim',
      'williamboman/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Useful status updates for LSP.
      -- NOTE: `opts = {}` is the same as calling `require('fidget').setup({})`
      { 'j-hui/fidget.nvim', opts = {} },

      -- `neodev` configures Lua LSP for your Neovim config, runtime and plugins
      -- used for completion, annotations and signatures of Neovim apis
      { 'folke/neodev.nvim', opts = {} },
    },
    config = function()
      -- Brief aside: **What is LSP?**
      --
      -- LSP is an initialism you've probably heard, but might not understand what it is.
      --
      -- LSP stands for Language Server Protocol. It's a protocol that helps editors
      -- and language tooling communicate in a standardized fashion.
      --
      -- In general, you have a "server" which is some tool built to understand a particular
      -- language (such as `gopls`, `lua_ls`, `rust_analyzer`, etc.). These Language Servers
      -- (sometimes called LSP servers, but that's kind of like ATM Machine) are standalone
      -- processes that communicate with some "client" - in this case, Neovim!
      --
      -- LSP provides Neovim with features like:
      --  - Go to definition
      --  - Find references
      --  - Autocompletion
      --  - Symbol Search
      --  - and more!
      --
      -- Thus, Language Servers are external tools that must be installed separately from
      -- Neovim. This is where `mason` and related plugins come into play.
      --
      -- If you're wondering about lsp vs treesitter, you can check out the wonderfully
      -- and elegantly composed help section, `:help lsp-vs-treesitter`

      --  This function gets run when an LSP attaches to a particular buffer.
      --    That is to say, every time a new file is opened that is associated with
      --    an lsp (for example, opening `main.rs` is associated with `rust_analyzer`) this
      --    function will be executed to configure the current buffer
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
        callback = function(event)
          -- NOTE: Remember that Lua is a real programming language, and as such it is possible
          -- to define small helper and utility functions so you don't have to repeat yourself.
          --
          -- In this case, we create a function that lets us more easily define mappings specific
          -- for LSP related items. It sets the mode, buffer and description for us each time.
          local map = function(keys, func, desc)
            vim.keymap.set('n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          -- Jump to the definition of the word under your cursor.
          --  This is where a variable was first declared, or where a function is defined, etc.
          --  To jump back, press <C-t>.
          map('gd', require('telescope.builtin').lsp_definitions, '[G]oto [D]efinition')

          -- Find references for the word under your cursor.
          map('gr', require('telescope.builtin').lsp_references, '[G]oto [R]eferences')

          -- Jump to the implementation of the word under your cursor.
          --  Useful when your language has ways of declaring types without an actual implementation.
          map('gi', require('telescope.builtin').lsp_implementations, '[G]oto [I]mplementation')

          -- Jump to the type of the word under your cursor.
          --  Useful when you're not sure what type a variable is and you want to see
          --  the definition of its *type*, not where it was *defined*.
          map('<leader>D', require('telescope.builtin').lsp_type_definitions, 'Type [D]efinition')

          -- Fuzzy find all the symbols in your current document.
          --  Symbols are things like variables, functions, types, etc.
          local builtin = require 'telescope.builtin'
          map('<leader>o', function()
            builtin.lsp_document_symbols { ignore_symbols = { 'property', 'constant' } }
          end, '[O]utline (search document symbols')

          -- Fuzzy find all the symbols in your current workspace.
          --  Similar to document symbols, except searches over your entire project.
          map('<leader>ss', require('telescope.builtin').lsp_dynamic_workspace_symbols, '[S]earch [S]ymbols')

          -- Rename the variable under your cursor.
          --  Most Language Servers support renaming across files, etc.
          map('<leader>rn', vim.lsp.buf.rename, '[R]e[n]ame')

          -- Execute a code action, usually your cursor needs to be on top of an error
          -- or a suggestion from your LSP for this to activate.
          map('<leader>ca', vim.lsp.buf.code_action, '[C]ode [A]ction')
          map('<M-CR>', vim.lsp.buf.code_action, '[C]ode [A]ction')

          -- Opens a popup that displays documentation about the word under your cursor
          --  See `:help K` for why this keymap.
          map('K', vim.lsp.buf.hover, 'Hover Documentation')

          -- WARN: This is not Goto Definition, this is Goto Declaration.
          --  For example, in C this would take you to the header.
          map('gD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

          -- The following two autocommands are used to highlight references of the
          -- word under your cursor when your cursor rests there for a little while.
          --    See `:help CursorHold` for information about when this is executed
          --
          -- When you move your cursor, the highlights will be cleared (the second autocommand).
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client.server_capabilities.documentHighlightProvider then
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
              buffer = event.buf,
              callback = vim.lsp.buf.document_highlight,
            })

            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
              buffer = event.buf,
              callback = vim.lsp.buf.clear_references,
            })
          end
        end,
      })

      -- LSP servers and clients are able to communicate to each other what features they support.
      --  By default, Neovim doesn't support everything that is in the LSP specification.
      --  When you add nvim-cmp, luasnip, etc. Neovim now has *more* capabilities.
      --  So, we create new capabilities with nvim cmp, and then broadcast that to the servers.
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      capabilities = vim.tbl_deep_extend('force', capabilities, require('cmp_nvim_lsp').default_capabilities())

      -- Enable the following language servers
      --  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
      --
      --  Add any additional override configuration in the following tables. Available keys are:
      --  - cmd (table): Override the default command used to start the server
      --  - filetypes (table): Override the default list of associated filetypes for the server
      --  - capabilities (table): Override fields in capabilities. Can be used to disable certain LSP features.
      --  - settings (table): Override the default settings passed when initializing the server.
      --        For example, to see the options for `lua_ls`, you could go to: https://luals.github.io/wiki/settings/
      local servers = {
        -- clangd = {},
        -- gopls = {},
        pyright = {
          settings = {
            python = {
              pythonPath = { '.venv/bin/python', 'venv/bin/python' },
            },
          },
        },
        -- rust_analyzer = {},
        -- ... etc. See `:help lspconfig-all` for a list of all the pre-configured LSPs
        --
        -- Some languages (like typescript) have entire language plugins that can be useful:
        --    https://github.com/pmizio/typescript-tools.nvim
        --
        -- But for many setups, the LSP (`tsserver`) will work just fine
        -- tsserver = {},
        --

        ts_ls = {},
        -- csharp_ls = {}, -- requires .NET 9 or higher
        lua_ls = {
          -- cmd = {...},
          -- filetypes = { ...},
          -- capabilities = {},
          settings = {
            Lua = {
              completion = {
                callSnippet = 'Replace',
              },
              -- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
              -- diagnostics = { disable = { 'missing-fields' } },
            },
          },
        },
      }

      -- Ensure the servers and tools above are installed
      --  To check the current status of installed tools and/or manually install
      --  other tools, you can run
      --    :Mason
      --
      --  You can press `g?` for help in this menu.
      require('mason').setup()

      -- You can add other tools here that you want Mason to install
      -- for you, so that they are available from within Neovim.
      local ensure_installed = vim.tbl_keys(servers or {})
      vim.list_extend(ensure_installed, {
        'stylua',
        'prettierd',
        'markdownlint',
      })
      require('mason-tool-installer').setup { ensure_installed = ensure_installed }

      require('mason-lspconfig').setup {
        handlers = {
          function(server_name)
            local server = servers[server_name] or {}
            -- This handles overriding only values explicitly passed
            -- by the server configuration above. Useful when disabling
            -- certain features of an LSP (for example, turning off formatting for tsserver)
            server.capabilities = vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
            require('lspconfig')[server_name].setup(server)
          end,
        },
      }
    end,
  },

  { -- Show function parameters in a popup while typing a call
    'ray-x/lsp_signature.nvim',
    event = 'LspAttach',
    opts = {
      hint_enable = false, -- no virtual-text hint, just the popup
      handler_opts = { border = 'rounded' },
    },
  },

  { -- Autoformat
    'stevearc/conform.nvim',
    lazy = false,
    keys = {
      {
        '<leader>f',
        function()
          require('conform').format { async = true, lsp_fallback = true }
        end,
        mode = '',
        desc = '[F]ormat buffer',
      },
    },
    opts = {
      notify_on_error = false,
      -- Disable format on save for now - not setting it means disable
      -- format_on_save = function(bufnr)
      --   -- Disable "format_on_save lsp_fallback" for languages that on't
      --   -- have a well standardized coding style. You can add additional
      --   -- languages here or re-enable it for the disabled ones.
      --   local disable_filetypes = { c = true, cpp = true, javascript = true }
      --   return {
      --     timeout_ms = 500,
      --     lsp_fallback = not disable_filetypes[vim.bo[bufnr].filetype],
      --   }
      -- end,
      formatters_by_ft = {
        lua = { 'stylua' },
        sql = { 'sql_formatter' },
        go = { 'gofmt' },
        -- Conform can also run multiple formatters sequentially
        -- python = { "isort", "black" },
        --
        -- You can use a sub-list to tell conform to run *until* a formatter
        -- is found.
        javascript = { 'prettierd', 'prettier', stop_after_first = true },
        typescript = { 'prettierd', 'prettier', stop_after_first = true },
        jsx = { 'prettierd', 'prettier', stop_after_first = true },
        tsx = { 'prettierd', 'prettier', stop_after_first = true },
        json = { 'prettierd', 'prettier', stop_after_first = true },
        yaml = { 'prettierd', 'prettier', stop_after_first = true },
        markdown = { 'markdownlint' },
      },
      formatters = {
        sql_formatter = {
          prepend_args = { '-l', 'transactsql' }, -- use ms-sql dialect
        },
      },
    },
  },

  { -- Autocompletion
    'hrsh7th/nvim-cmp',
    event = 'InsertEnter',
    dependencies = {
      -- Snippet Engine & its associated nvim-cmp source
      {
        'L3MON4D3/LuaSnip',
        build = (function()
          -- Build Step is needed for regex support in snippets.
          -- This step is not supported in many windows environments.
          -- Remove the below condition to re-enable on windows.
          if vim.fn.has 'win32' == 1 or vim.fn.executable 'make' == 0 then
            return
          end
          return 'make install_jsregexp'
        end)(),
        dependencies = {
          -- `friendly-snippets` contains a variety of premade snippets.
          --    See the README about individual language/framework/plugin snippets:
          --    https://github.com/rafamadriz/friendly-snippets
          -- {
          --   'rafamadriz/friendly-snippets',
          --   config = function()
          --     require('luasnip.loaders.from_vscode').lazy_load()
          --   end,
          -- },
        },
      },
      'saadparwaiz1/cmp_luasnip',

      -- Adds other completion capabilities.
      --  nvim-cmp does not ship with all sources by default. They are split
      --  into multiple repos for maintenance purposes.
      'hrsh7th/cmp-nvim-lsp',
      'hrsh7th/cmp-path',
    },
    config = function()
      -- See `:help cmp`
      local cmp = require 'cmp'
      local luasnip = require 'luasnip'
      luasnip.config.setup {}

      local s, i = luasnip.snippet, luasnip.insert_node
      local fmt = require('luasnip.extras.fmt').fmt

      luasnip.add_snippets('go', {
        s(
          'iferr',
          fmt(
            [[
              if err != nil {{
                  return {}
              }}
            ]],
            { i(1, 'err') }
          )
        ),
      })

      cmp.setup {
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        completion = { completeopt = 'menu,menuone,noinsert' },

        -- For an understanding of why these mappings were
        -- chosen, you will need to read `:help ins-completion`
        --
        -- No, but seriously. Please read `:help ins-completion`, it is really good!
        mapping = cmp.mapping.preset.insert {
          -- Select the [n]ext item
          ['<C-n>'] = cmp.mapping.select_next_item(),
          -- Select the [p]revious item
          ['<C-p>'] = cmp.mapping.select_prev_item(),

          -- Scroll the documentation window [b]ack / [f]orward
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),

          -- Accept ([y]es) the completion.
          --  This will auto-import if your LSP supports it.
          --  This will expand snippets if the LSP sent a snippet.
          ['<C-y>'] = cmp.mapping.confirm { select = true },
          ['<CR>'] = cmp.mapping.confirm {
            behavior = cmp.ConfirmBehavior.Replace,
            select = true,
          },
          ['<Tab>'] = cmp.mapping.confirm {
            behavior = cmp.ConfirmBehavior.Replace,
            select = true,
          },

          -- Manually trigger a completion from nvim-cmp.
          --  Generally you don't need this, because nvim-cmp will display
          --  completions whenever it has completion options available.
          ['<C-Space>'] = cmp.mapping.complete {},

          -- Think of <c-l> as moving to the right of your snippet expansion.
          --  So if you have a snippet that's like:
          --  function $name($args)
          --    $body
          --  end
          --
          -- <c-l> will move you to the right of each of the expansion locations.
          -- <c-h> is similar, except moving you backwards.
          ['<C-l>'] = cmp.mapping(function()
            if luasnip.expand_or_locally_jumpable() then
              luasnip.expand_or_jump()
            end
          end, { 'i', 's' }),
          ['<C-h>'] = cmp.mapping(function()
            if luasnip.locally_jumpable(-1) then
              luasnip.jump(-1)
            end
          end, { 'i', 's' }),

          -- For more advanced Luasnip keymaps (e.g. selecting choice nodes, expansion) see:
          --    https://github.com/L3MON4D3/LuaSnip?tab=readme-ov-file#keymaps
        },
        sources = {
          { name = 'nvim_lsp' },
          { name = 'luasnip' },
          { name = 'path' },
        },
      }
    end,
  },

  { -- You can easily change to a different colorscheme.
    -- Change the name of the colorscheme plugin below, and then
    -- change the command in the config to whatever the name of that colorscheme is.
    --
    -- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.
    'folke/tokyonight.nvim',
    priority = 1000, -- Make sure to load this before all the other start plugins.
    init = function()
      -- Make the line between splits visible (themes often draw it near the bg colour)
      vim.api.nvim_create_autocmd('ColorScheme', {
        group = vim.api.nvim_create_augroup('visible-win-separator', { clear = true }),
        callback = function()
          vim.api.nvim_set_hl(0, 'WinSeparator', { fg = '#565f89' })
          -- Set floats (hover, diagnostics) apart from the buffer behind them
          vim.api.nvim_set_hl(0, 'NormalFloat', { bg = '#1a1b26' })
          vim.api.nvim_set_hl(0, 'FloatBorder', { fg = '#565f89', bg = '#1a1b26' })
          -- Filename bar at the top of each split: shaded band, brighter in the active one
          vim.api.nvim_set_hl(0, 'WinBar', { fg = '#c0caf5', bg = '#292e42', bold = true })
          vim.api.nvim_set_hl(0, 'WinBarNC', { fg = '#737aa2', bg = '#292e42' })
        end,
      })

      -- Load the colorscheme here.
      -- Like many other themes, this one has different styles, and you could load
      -- any other, such as 'tokyonight-storm', 'tokyonight-moon', or 'tokyonight-day'.
      vim.cmd.colorscheme 'tokyonight-night'

      -- You can configure highlights by doing something like:
      vim.cmd.hi 'Comment gui=none'
    end,
  },

  -- Highlight todo, notes, etc in comments
  { 'folke/todo-comments.nvim', event = 'VimEnter', dependencies = { 'nvim-lua/plenary.nvim' }, opts = { signs = false } },

  { -- Collection of various small independent plugins/modules
    'echasnovski/mini.nvim',
    config = function()
      -- Better Around/Inside textobjects
      --
      -- Examples:
      --  - va)  - [V]isually select [A]round [)]paren
      --  - yinq - [Y]ank [I]nside [N]ext [']quote
      --  - ci'  - [C]hange [I]nside [']quote
      require('mini.ai').setup { n_lines = 500 }

      -- Add/delete/replace surroundings (brackets, quotes, etc.)
      --
      -- - gsaiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
      -- - gsd'   - [S]urround [D]elete [']quotes
      -- - gsr)'  - [S]urround [R]eplace [)] [']
      -- Prefixed with gs so that a bare s stays free for vim-sneak.
      require('mini.surround').setup {
        mappings = {
          add = 'gsa',
          delete = 'gsd',
          find = 'gsf',
          find_left = 'gsF',
          highlight = 'gsh',
          replace = 'gsr',
          update_n_lines = 'gsn',
        },
      }

      -- Simple and easy statusline.
      --  You could remove this setup call if you don't like it,
      --  and try some other statusline plugin
      local statusline = require 'mini.statusline'
      -- set use_icons to true if you have a Nerd Font
      statusline.setup { use_icons = vim.g.have_nerd_font }

      -- You can configure sections in the statusline by overriding their
      -- default behavior. For example, here we set the section for
      -- cursor location to LINE:COLUMN
      ---@diagnostic disable-next-line: duplicate-set-field
      statusline.section_location = function()
        return '%2l:%-2v'
      end

      -- One global statusline at the bottom; each split shows its filename
      -- in a winbar at the top instead.
      vim.o.laststatus = 3
      vim.api.nvim_create_autocmd({ 'BufWinEnter', 'FileType' }, {
        group = vim.api.nvim_create_augroup('filename-winbar', { clear = true }),
        callback = function(args)
          local win = vim.api.nvim_get_current_win()
          if vim.api.nvim_win_get_buf(win) ~= args.buf or vim.api.nvim_win_get_config(win).relative ~= '' then
            return
          end
          local special = vim.bo[args.buf].buftype ~= '' or vim.bo[args.buf].filetype == 'nerdtree'
          vim.wo[win].winbar = special and '' or ' %f %m%='
        end,
      })

      -- ... and there is more!
      --  Check out: https://github.com/echasnovski/mini.nvim
    end,
  },
  { -- Highlight, edit, and navigate code
    'nvim-treesitter/nvim-treesitter',
    branch = 'master', -- frozen legacy branch; `main` is a rewrite without `nvim-treesitter.configs`
    build = ':TSUpdate',
    opts = {
      ensure_installed = { 'bash', 'c', 'html', 'lua', 'luadoc', 'markdown', 'vim', 'vimdoc', 'c_sharp', 'typescript', 'go', 'gomod' },
      -- Autoinstall languages that are not installed
      auto_install = true,
      highlight = {
        enable = true,
        -- Some languages depend on vim's regex highlighting system (such as Ruby) for indent rules.
        --  If you are experiencing weird indenting issues, add the language to
        --  the list of additional_vim_regex_highlighting and disabled languages for indent.
        additional_vim_regex_highlighting = { 'ruby' },
      },
      indent = { enable = true, disable = { 'ruby' } },
    },
    config = function(_, opts)
      -- [[ Configure Treesitter ]] See `:help nvim-treesitter`
      require('nvim-treesitter.configs').setup(opts)

      -- There are additional nvim-treesitter modules that you can use to interact
      -- with nvim-treesitter. You should go explore a few and see what interests you:
      --
      --    - Incremental selection: Included, see `:help nvim-treesitter-incremental-selection-mod`
      --    - Show your current context: https://github.com/nvim-treesitter/nvim-treesitter-context
      --    - Treesitter + textobjects: https://github.com/nvim-treesitter/nvim-treesitter-textobjects
    end,
  },

  -- The following two comments only work if you have downloaded the kickstart repo, not just copy pasted the
  -- init.lua. If you want these files, they are in the repository, so you can just download them and
  -- place them in the correct locations.

  -- NOTE: Next step on your Neovim journey: Add/Configure additional plugins for Kickstart
  --
  --  Here are some example plugins that I've included in the Kickstart repository.
  --  Uncomment any of the lines below to enable them (you will need to restart nvim).
  --
  -- require 'kickstart.plugins.debug',
  -- require 'kickstart.plugins.indent_line',
  -- require 'kickstart.plugins.lint',

  -- NOTE: The import below can automatically add your own plugins, configuration, etc from `lua/custom/plugins/*.lua`
  --    This is the easiest way to modularize your config.
  --
  --  Uncomment the following line and add your plugins to `lua/custom/plugins/*.lua` to get going.
  --    For additional information, see `:help lazy.nvim-lazy.nvim-structuring-your-plugins`
  -- { import = 'custom.plugins' },
  -- ========== PLUGINS ADDED BY ME ==========
  -- MARKDOWN PREVIEW
  -- -> install without yarn or npm - first time after installation you have to run `:Lazy build markdown-preview.nvim`
  {
    'iamcco/markdown-preview.nvim',
    cmd = { 'MarkdownPreviewToggle', 'MarkdownPreview', 'MarkdownPreviewStop' },
    ft = { 'markdown' },
    build = function()
      -- This loads the plugin so that 'mkdp#util#install' exists
      require('lazy').load { plugins = { 'markdown-preview.nvim' } }
      vim.fn['mkdp#util#install']()
    end,
  },
  {
    'kylechui/nvim-surround',
    version = '*', -- Use for stability; omit to use `main` branch for the latest features
    event = 'VeryLazy',
    config = function()
      require('nvim-surround').setup {
        -- Configuration here, or leave empty to use defaults
      }
    end,
  },
  {
    'mg979/vim-visual-multi',
    branch = 'master',
    init = function()
      vim.g.VM_maps = {
        ['Add Cursor Down'] = '<M-j>',
        ['Add Cursor Up'] = '<M-k>',
        ['Find Under'] = '<M-n>',
        ['Find Subword Under'] = '<M-n>',
        ['Find Next'] = '<M-n>',
        ['Find Prev'] = '<M-p>',
        ['Select All'] = '<M-u>',
        ['Skip Region'] = '<M-x>',
        ['Remove Region'] = '<M-X>',
      }
    end,
  },
  -- NOTE: Uncommented for now due to annoying error message I don't want to deal with
  --  {
  --    'windwp/nvim-ts-autotag',
  --    opts = {
  --      -- Defaults
  --      enable_close = true, -- Auto close tags
  --      enable_rename = true, -- Auto rename pairs of tags
  --      enable_close_on_slash = false, -- Auto close on trailing </
  --    },
  --    -- Also override individual filetype configs, these take priority.
  --    -- Empty by default, useful if one of the "opts" global settings
  --    -- doesn't work well in a specific filetype
  --    -- per_filetype = {
  --    --   ['html'] = {
  --    --     enable_close = false,
  --    --   },
  --    -- },
  --  },
}, {
  ui = {
    -- If you are using a Nerd Font: set icons to an empty table which will use the
    -- default lazy.nvim defined Nerd Font icons, otherwise define a unicode icons table
    icons = vim.g.have_nerd_font and {} or {
      cmd = '⌘',
      config = '🛠',
      event = '📅',
      ft = '📂',
      init = '⚙',
      keys = '🗝',
      plugin = '🔌',
      runtime = '💻',
      require = '🌙',
      source = '📄',
      start = '🚀',
      task = '📌',
      lazy = '💤 ',
    },
  },
})

-- ========== NEW REMAPS ADDED BY ME ==========
-- Plugin Remaps
vim.keymap.set('n', '<leader>om', ':MarkdownPreviewToggle<CR>', { silent = true })

-- Tab movement with vim binds
vim.keymap.set('n', 'gh', 'gT')
vim.keymap.set('n', 'gl', 'gt')

-- General Remaps
vim.keymap.set('v', 'J', ":m '>+1<CR>gv=gv")
vim.keymap.set('v', 'K', ":m '<-2<CR>gv=gv")
vim.keymap.set('n', '<Esc>', ':noh<return><esc>')
-- increment number under cursor (use [m]ore instead of [a] because <C-a> is my tmux prefix)
vim.keymap.set({ 'n', 'v' }, '<C-m>', '<C-a>', { remap = true })
vim.keymap.set('v', 'gm', 'g<C-a>') -- remap 'gm' because 'g<C-m>' doesn't work

-- quickfix jumping
vim.keymap.set('n', '<leader>j', ':cnext<CR>')
vim.keymap.set('n', '<leader>k', ':cprevious<CR>')

vim.keymap.set('n', 'J', 'mzJ`z')
vim.keymap.set('n', '<c-d>', '<c-d>zz')
vim.keymap.set('n', '<c-u>', '<c-u>zz')
vim.keymap.set('n', 'n', 'nzzzv')
vim.keymap.set('n', 'N', 'Nzzzv')
vim.keymap.set('n', '<leader>l', '<c-^>')

vim.g.NERDTreeShowHidden = 1
vim.g.NERDTreeMinimalUI = 1

-- Opens NERDTree (or focuses it if already open) and reveals the current file.
-- Never closes the tree. If the buffer isn't backed by a file on disk
-- (NERDTreeFind errors otherwise), it just focuses or opens the tree.
vim.keymap.set('n', '<leader>e', function()
  if vim.bo.filetype == 'nerdtree' then
    return
  end

  if vim.fn.filereadable(vim.fn.expand '%:p') == 1 then
    vim.cmd 'NERDTreeFind'
    return
  end

  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == 'nerdtree' then
      vim.api.nvim_set_current_win(win)
      return
    end
  end
  vim.cmd 'NERDTree'
end, { desc = 'Reveal current file in NERDTree' })

vim.keymap.set('n', '<leader>z', '<cmd>NERDTreeClose<CR>', { desc = 'Close NERDTree' })

-- <Left> collapses the folder under the cursor, or the folder containing the file under the cursor
vim.cmd [[
  function! NERDTreeArrowLeft()
    let l:node = g:NERDTreeFileNode.GetSelected()
    if empty(l:node)
      return
    endif
    if l:node.path.isDirectory
      call feedkeys('o', 'i')
    else
      call feedkeys('x', 'i')
    endif
  endfunction

  " t on a file opens it in a new tab that mirrors the current tree on the left,
  " IDE-style, and focuses the file. Directories keep the default t behaviour.
  function! NERDTreeOpenInTabMirrored(node)
    execute 'tabedit ' . fnameescape(a:node.path.str())
    NERDTreeMirror
    wincmd p
  endfunction

  call NERDTreeAddKeyMap({
    \ 'key': 't',
    \ 'scope': 'FileNode',
    \ 'callback': 'NERDTreeOpenInTabMirrored',
    \ 'quickhelpText': 'open in new tab with tree mirrored' })
]]

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'nerdtree',
  callback = function()
    vim.keymap.set('n', '<Right>', 'o', { buffer = true, remap = true })
    vim.keymap.set('n', '<Left>', ':call NERDTreeArrowLeft()<CR>', { buffer = true, silent = true })
    -- <Esc> jumps back to the previously focused (editor) window
    vim.keymap.set('n', '<Esc>', '<cmd>wincmd p<CR>', { buffer = true })
  end,
})

vim.keymap.set('n', 'yaf', 'va{o{jy')
vim.keymap.set('n', 'vaf', 'va{o{j')

-- replace all instances text selected in visual mode
vim.keymap.set('v', '<leader>s', [["hy:%s/<C-r>h/<C-r>h/g<left><left>]])

vim.keymap.set('i', 'jj', '<Esc>')
vim.keymap.set('n', 'tn', ':tabnew')

-- use VScode toggle comment bindings
vim.cmd [[nmap <C-_> gcc]]
vim.cmd [[vmap <C-_> gc]]

-- ========== COPY-PASTE-BINDINGS ==========
-- F3 to toggle paste-mode on and off (in insert mode you can only turn ON, not OFF)
vim.keymap.set('n', '<F3>', ':set invpaste<CR>', {})
vim.keymap.set('i', '<F3>', '<C-o>:set invpaste<CR>', { remap = true })

-- copy next yank into sys clipboard (credit to asbjornHaland)
vim.keymap.set({ 'n', 'v' }, '<leader>y', [["+y]])
vim.keymap.set('n', '<leader>Y', [["+Y]])
-- Paste from sysClipboard
vim.keymap.set('n', '<leader>p', '<F3>a<C-r>+<esc><F3>', { remap = true })
-- Paste formatted with <C-v> in insert mode (using paste mode)
vim.keymap.set('i', '<C-v>', '<C-o><F3><C-r>+<C-o><F3>', { remap = true })

-- Copy with <C-c> in normal and visual mode
vim.keymap.set('v', '<C-c>', '"+y')
vim.keymap.set('n', '<C-c>', '"+y')

-- Increase/Decrease number under cursor
vim.keymap.set('n', '<C-.>', '<C-m>', { remap = true })
vim.keymap.set('n', '<C-,>', '<C-x>', { remap = true })

-- Change indentation with single key
vim.keymap.set('n', '<', '<<')
vim.keymap.set('n', '>', '>>')
vim.keymap.set('v', '>', '> gv')
vim.keymap.set('v', '<', '< gv')

-- ========== NAVIGATION MAPS ==========
vim.keymap.set('n', '<leader>wm', ':MaximizerToggle<CR>', { silent = true })

-- Keybinds to make split navigation easier.
--  Use CTRL/<leader>+<hjkl> to switch between windows
vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

vim.keymap.set('n', '<leader>wh', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<leader>wl', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<leader>wj', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<leader>wk', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- ========== GIT MAPS ==========
vim.keymap.set('n', '<leader>gg', ':Git<CR>', { silent = true })

-- git browse keymaps
vim.keymap.set('n', '<leader>go', ':GBrowse<CR>', { silent = true })
vim.keymap.set('v', '<leader>go', ':GBrowse<CR>', { silent = true })

-- copy permalink to current line/selected lines
vim.keymap.set('n', '<leader>gl', ':GBrowse!<CR>', { silent = true })
vim.keymap.set('v', '<leader>gl', ':GBrowse!<CR>', { silent = true })

-- ========== SYNTAX HIGHLIGHT ==========
-- Define the parenthesis highlight attributes
vim.cmd [[highlight MatchParen gui=underline guibg=transparent guifg=orange]]

-- ========== CURSOR OPTIONS ==========
vim.opt.guicursor = {
  'n-v-c:block-Cursor/lCursor-blinkwait1000-blinkon100-blinkoff100',
  'i-ci:ver25-Cursor/lCursor-blinkwait1000-blinkon100-blinkoff100',
  'r:hor50-Cursor/lCursor-blinkwait100-blinkon100-blinkoff100',
}

-- ========== Custom Lua stuff==========
-- create function to open todo.md by recursing up the file tree
local function file_exists(name)
  local f = io.open(name, 'r')
  return f ~= nil and io.close(f)
end

local function get_parent_dir(path)
  local raw_path = path
  vim.cmd('cd ' .. raw_path .. '/../')
  local result = vim.fn.getcwd() -- normalized.
  vim.cmd 'cd -' -- restore.
  return result
end

local function find_todo_md()
  local current_dir = vim.fn.getcwd()
  local home_dir = os.getenv 'HOME'
  print(home_dir)

  while current_dir ~= home_dir do
    local path = current_dir .. '/todo.md'

    if file_exists(path) then
      vim.api.nvim_command(':tabnew' .. path)
      return
    end

    current_dir = get_parent_dir(current_dir)
  end

  print 'No todo.md file found.'
end

vim.api.nvim_create_user_command('TodoFind', find_todo_md, {})

vim.keymap.set('n', '<leader>gt', ':TodoFind<cr>')

vim.opt.colorcolumn = '120'

-- harppon
local harpoon = require 'harpoon'
harpoon:setup()

vim.keymap.set('n', '<leader>ha', function()
  harpoon:list():add()
end)
vim.keymap.set('n', '<leader>hm', function()
  harpoon.ui:toggle_quick_menu(harpoon:list())
end)

vim.keymap.set('n', '<M-2>', function()
  harpoon:list():select(1)
end)
vim.keymap.set('n', '<M-3>', function()
  harpoon:list():select(2)
end)
vim.keymap.set('n', '<M-4>', function()
  harpoon:list():select(3)
end)

-- Replace word under cursor/selected word in whole file
vim.keymap.set('n', '<leader>rp', ':%s/<C-r><C-w>//g<Left><Left>')
vim.keymap.set('x', '<leader>rp', 'y:%s/<C-r>"//g<Left><Left>')

-- ========== CUSTOM COMMANDS ==========
vim.api.nvim_create_user_command('ReloadConfig', 'luafile $MYVIMRC', {})
vim.api.nvim_create_user_command('AddNewlineAfterTags', '%s/> *</>\r</g', {})

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
