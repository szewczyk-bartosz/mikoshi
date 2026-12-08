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
    tabstop = 4;
    shiftwidth = 4;
    expandtab = true;
    ignorecase = true;
    smartcase = true;
  };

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
  in [
    {
      mode = "i";
      key = "jk";
      action = "<Esc>";
    }
    {
      mode = "t";
      key = "<Esc>";
      action = "<C-\\><C-n>";
      options.desc = "Leave terminal mode";
    }
    {
      mode = "n";
      key = "<leader>sh";
      action = "<C-w>s";
      options.desc = "Split horizontally";
    }
    {
      mode = "n";
      key = "<leader>sv";
      action = "<C-w>v";
      options.desc = "Split vertically";
    }
    (move "<C-h>" "left")
    (move "<C-j>" "down")
    (move "<C-k>" "up")
    (move "<C-l>" "right")
  ];
}
