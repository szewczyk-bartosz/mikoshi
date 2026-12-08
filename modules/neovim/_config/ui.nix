{lib, ...}: let
  inherit (lib.nixvim) mkRaw;
  header = [
    "███████████████████████████████████████████████████████████████████████████████████"
    "█▌                                                                               ▐█"
    "█▌ ███╗   ███╗██╗██╗  ██╗ ██████╗ ███████╗██╗  ██╗██╗    ██╗   ██╗██╗███╗   ███╗ ▐█"
    "█▌ ████╗ ████║██║██║ ██╔╝██╔═══██╗██╔════╝██║  ██║██║    ██║   ██║██║████╗ ████║ ▐█"
    "█▌ ██╔████╔██║██║█████╔╝ ██║   ██║███████╗███████║██║    ██║   ██║██║██╔████╔██║ ▐█"
    "█▌ ██║╚██╔╝██║██║██╔═██╗ ██║   ██║╚════██║██╔══██║██║    ╚██╗ ██╔╝██║██║╚██╔╝██║ ▐█"
    "█▌ ██║ ╚═╝ ██║██║██║  ██╗╚██████╔╝███████║██║  ██║██║     ╚████╔╝ ██║██║ ╚═╝ ██║ ▐█"
    "█▌ ╚═╝     ╚═╝╚═╝╚═╝  ╚═╝ ╚═════╝ ╚══════╝╚═╝  ╚═╝╚═╝      ╚═══╝  ╚═╝╚═╝     ╚═╝ ▐█"
    "█▌                                                                               ▐█"
    "███████████████████████████████████████████████████████████████████████████████████"
    "                    Wake up, Samurai. We've got a city to burn.                    "
    "                                                                                   "
    "                                                                                   "
    "                                                                                   "
  ];
  bind = mode: key: action: desc: {
    inherit mode key action;
    options.desc = desc;
  };
  lua = mode: key: code: bind mode key (mkRaw "function() ${code} end");
in {
  # the picker searches with rg/fd, Snacks.lazygit runs lazygit
  dependencies = {
    ripgrep.enable = true;
    fd.enable = true;
    lazygit.enable = true;
  };

  plugins.snacks = {
    enable = true;
    settings = {
      dashboard = {
        enabled = true;
        preset = {
          header = lib.concatStringsSep "\n" header;
          keys = [
            {
              icon = " ";
              key = "f";
              desc = "Find file";
              action = ":lua Snacks.picker.files()";
            }
            {
              icon = " ";
              key = "r";
              desc = "Recent files";
              action = ":lua Snacks.picker.recent()";
            }
            {
              icon = " ";
              key = "g";
              desc = "Find text";
              action = ":lua Snacks.picker.grep()";
            }
          ];
        };
        # no "startup" section: it counts lazy.nvim plugins
        sections = [
          {section = "header";}
          {
            section = "keys";
            gap = 1;
          }
        ];
      };
      picker.enabled = true;
      indent.enabled = true;
      notifier.enabled = true;
      # highlights other uses of the symbol under the cursor
      words.enabled = true;
      lazygit.enabled = true;
      terminal = {
        enabled = true;
        win.position = "float";
      };
      # one <Esc> leaves terminal mode (the global mapping), not snacks' double tap
      styles.terminal.keys.term_normal = false;
    };
  };

  # lazygit needs its own <Esc>, so don't let the terminal-mode mapping take it
  autoCmd = [
    {
      event = "TermOpen";
      pattern = "*lazygit*";
      callback = mkRaw ''
        function(args)
          vim.keymap.set("t", "<Esc>", "<Esc>", { buffer = args.buf, nowait = true })
        end
      '';
    }
    # moving or renaming files in oil asks the language servers for edits
    # (updated imports, Rust's mod lines); they're left unsaved, :wa saves them
    {
      event = "User";
      pattern = "OilActionsPost";
      callback = mkRaw ''
        function(args)
          for _, action in ipairs(args.data.actions) do
            if action.type == "move" then
              local from = action.src_url:gsub("^oil://", "")
              local to = action.dest_url:gsub("^oil://", "")
              Snacks.rename.on_rename_file(from, to)
            end
          end
        end
      '';
    }
  ];

  plugins.oil = {
    enable = true;
    settings = {
      default_file_explorer = true;
      # snacks sends these instead (above), so they don't get applied twice
      lsp_file_methods.enabled = false;
    };
  };

  plugins.mini-icons = {
    enable = true;
    mockDevIcons = true;
  };
  plugins.mini-ai.enable = true;
  plugins.mini-statusline.enable = true;
  plugins.mini-surround = {
    enable = true;
    # gs*, because s belongs to flash
    settings.mappings = {
      add = "gsa";
      delete = "gsd";
      find = "gsf";
      find_left = "gsF";
      highlight = "gsh";
      replace = "gsr";
      update_n_lines = "gsn";
    };
  };

  # breadcrumbs in the winbar
  plugins.dropbar.enable = true;

  plugins.flash.enable = true;
  plugins.nvim-autopairs.enable = true;
  plugins.ts-comments.enable = true;
  plugins.aerial.enable = true;

  plugins.colorizer = {
    enable = true;
    settings.filetypes = {
      __unkeyed-1 = "*";
      javascript.AARRGGBB = false;
    };
  };

  plugins.which-key = {
    enable = true;
    settings.spec =
      lib.mapAttrsToList (key: group: {
        __unkeyed-1 = "<leader>${key}";
        inherit group;
      }) {
        b = "buffer";
        c = "code";
        d = "debug";
        f = "file/find";
        g = "git";
        gh = "hunks";
        s = "search";
        t = "test";
        u = "ui";
        w = "windows";
        x = "diagnostics/quickfix";
      };
  };

  keymaps = [
    (lua ["n" "x" "o"] "s" "require('flash').jump()" "Flash jump")
    (lua ["n" "x" "o"] "S" "require('flash').treesitter()" "Flash treesitter")
    (lua "o" "r" "require('flash').remote()" "Remote flash")
    (lua ["o" "x"] "R" "require('flash').treesitter_search()" "Treesitter search")
    (lua "c" "<C-s>" "require('flash').toggle()" "Toggle flash search")

    (lua "n" "<leader><space>" "Snacks.picker.files()" "Find files")
    (lua "n" "<leader>ff" "Snacks.picker.files()" "Find files")
    (lua "n" "<leader>fr" "Snacks.picker.recent()" "Recent files")
    (lua "n" "<leader>," "Snacks.picker.buffers()" "Buffers")
    (lua "n" "<leader>fb" "Snacks.picker.buffers()" "Buffers")
    (lua "n" "<leader>/" "Snacks.picker.grep()" "Grep")
    (lua "n" "<leader>sg" "Snacks.picker.grep()" "Grep")
    (lua ["n" "x"] "<leader>sw" "Snacks.picker.grep_word()" "Grep word or selection")
    (lua "n" "<leader>sh" "Snacks.picker.help()" "Help pages")
    (lua "n" "<leader>sk" "Snacks.picker.keymaps()" "Keymaps")
    (lua "n" "<leader>sR" "Snacks.picker.resume()" "Resume last picker")
    (lua "n" "<leader>su" "Snacks.picker.undo()" "Undo history")
    (lua "n" "<leader>ss" "Snacks.picker.lsp_symbols()" "Document symbols")
    (lua "n" "<leader>sS" "Snacks.picker.lsp_workspace_symbols()" "Workspace symbols")
    (lua "n" "<leader>sd" "Snacks.picker.diagnostics()" "Workspace diagnostics")
    (lua "n" "<leader>sD" "Snacks.picker.diagnostics_buffer()" "Buffer diagnostics")
    (lua "n" "<leader>bd" "Snacks.bufdelete()" "Delete buffer")
    (lua "n" "]]" "Snacks.words.jump(vim.v.count1)" "Next reference")
    (lua "n" "[[" "Snacks.words.jump(-vim.v.count1)" "Previous reference")

    (bind "n" "-" "<Cmd>Oil<CR>" "Open parent directory")
    (lua "n" "<leader>e" "require('oil').toggle_float()" "Explorer (oil)")
    (bind "n" "<leader>cs" "<Cmd>AerialToggle<CR>" "Symbol outline")
    # dropbar's own suggested keys
    (lua "n" "<leader>;" "require('dropbar.api').pick()" "Pick symbol in winbar")
    (lua "n" "[;" "require('dropbar.api').goto_context_start()" "Start of current context")
    (lua "n" "];" "require('dropbar.api').select_next_context()" "Select next context")

    # terminals send <C-/> as <C-_>
    (lua ["n" "t"] "<C-/>" "Snacks.terminal.toggle()" "Terminal")
    (lua ["n" "t"] "<C-_>" "Snacks.terminal.toggle()" "which_key_ignore")
    (lua "n" "<leader>ft" "Snacks.terminal.toggle()" "Terminal")
    # snacks writes lazygit's theme into the cache dir but doesn't create it
    (lua "n" "<leader>gg" "vim.fn.mkdir(vim.fn.stdpath('cache'), 'p'); Snacks.lazygit()" "Lazygit")
  ];
}
