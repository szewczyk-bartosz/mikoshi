{
  lib,
  config,
  ...
}: let
  simplePlugins = ["oil" "fzf-lua" "which-key" "lazygit"];
in {
  plugins =
    lib.genAttrs simplePlugins (name: {enable = true;});
  # {
  #   oil.enable = true;
  #   fzf-lua.enable = true;
  #   which-key.enable = true;
  # };
  viAlias = false;
  vimAlias = false;

  globals.mapleader = " ";

  opts = {
    number = true;
    signcolumn = "yes";
    swapfile = false; # no more E325
    undofile = true;
    tabstop = 4;
    shiftwidth = 4;
    expandtab = true;
    ignorecase = true;
    smartcase = true;
    foldmethod = "indent";
    foldlevel = 99;
    foldtext = "";
  };

  clipboard = {
    register = "unnamedplus";
    providers.wl-copy.enable = true;
  };

  autoCmd = [
    {
      desc = "set tabstop and tabwidth to 2 for nix files";
      event = ["FileType"];
      pattern = ["nix"];
      callback = lib.generators.mkLuaInline ''
        function()
        		vim.opt.tabstop = 2
        		vim.opt.shiftwidth = 2
        end
      '';
    }
    {
      desc = "disable indentation for nix files (the indenter is broken)";
      event = ["FileType"];
      pattern = ["nix"];
      callback = lib.generators.mkLuaInline ''
                      function()
                        vim.opt.indentexpr = ""
                        vim.opt.autoindent = true
                        vim.opt.smartindent = true
        end
      '';
    }
  ];

  keymaps =
    lib.optional
    config.mikoshi.jkEscape
    {
      mode = "i";
      key = "jk";
      action = "<Esc>";
      options.desc = "Escape";
    }
    ++ [
      {
        mode = "n";
        key = "<leader>gg";
        action = "<cmd>LazyGit<CR>";
      }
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
        key = "<leader>bb";
        action = "<Cmd>e #<CR>";
        options.desc = "Switch to other buffer";
      }
    ];
}
