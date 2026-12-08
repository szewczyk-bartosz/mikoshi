{
  config,
  lib,
  ...
}: {
  viAlias = true;
  vimAlias = true;

  globals.mapleader = " ";

  opts = {
    number = true;
    # always there, so git and diagnostic signs don't shift the text when they appear
    signcolumn = "yes";
    swapfile = false; # no more E325
    undofile = true;
    tabstop = 4;
    shiftwidth = 4;
    expandtab = true;
    ignorecase = true;
    smartcase = true;
    # folds from treesitter where there's a parser (below), else from indent;
    # all open to start with, and folded lines keep their colours
    foldmethod = "indent";
    foldlevel = 99;
    foldtext = "";
  };

  autoCmd = [
    {
      # fold options belong to the window, so set them where the buffer is shown
      event = ["FileType" "BufWinEnter"];
      callback = lib.nixvim.mkRaw ''
        function(args)
          if args.buf ~= vim.api.nvim_get_current_buf() then
            return
          end
          if vim.treesitter.get_parser(args.buf, nil, { error = false }) then
            vim.wo[0][0].foldmethod = "expr"
            vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          else
            vim.wo[0][0].foldmethod = "indent"
          end
        end
      '';
    }
    {
      event = ["FocusGained" "TermClose" "TermLeave"];
      command = "checktime";
    }
  ];

  clipboard = {
    register = "unnamedplus";
    providers.wl-copy.enable = true;
  };

  plugins.treesitter = {
    enable = true;
    highlight.enable = true;
    indent.enable = true;
    # each language file adds its own grammars
    grammarPackages = with config.plugins.treesitter.package.builtGrammars; [
      bash
      lua
      markdown
      markdown_inline
      query
      regex
      vim
      vimdoc
    ];
  };

  # same keys move between neovim splits and tmux panes (see ../tmux.nix)
  plugins.smart-splits.enable = true;

  keymaps = let
    move = key: dir: {
      mode = "n";
      inherit key;
      action = lib.nixvim.mkRaw "function() require('smart-splits').move_cursor_${dir}() end";
      options.desc = "Move to ${dir} split or tmux pane";
    };
  in
    lib.optional config.mikoshi.jkEscape {
      mode = "i";
      key = "jk";
      action = "<Esc>";
      options.desc = "Escape";
    }
    ++ [
      {
        mode = "t";
        key = "<Esc>";
        action = "<C-\\><C-n>";
        options.desc = "Leave terminal mode";
      }
      {
        mode = "n";
        key = "<leader>-";
        action = "<C-w>s";
        options.desc = "Split below";
      }
      {
        mode = "n";
        key = "<leader>|";
        action = "<C-w>v";
        options.desc = "Split right";
      }
      {
        mode = "n";
        key = "<leader>wd";
        action = "<C-w>c";
        options.desc = "Close window";
      }
      {
        mode = "n";
        key = "<leader>bb";
        action = "<Cmd>e #<CR>";
        options.desc = "Switch to other buffer";
      }
      (move "<C-h>" "left")
      (move "<C-j>" "down")
      (move "<C-k>" "up")
      (move "<C-l>" "right")
    ];
}
