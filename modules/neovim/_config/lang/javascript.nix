{
  config,
  lib,
  ...
}: {
  # servers and formatter fallbacks are shared with ./typescript.nix
  plugins.treesitter.grammarPackages = [config.plugins.treesitter.package.builtGrammars.javascript];

  plugins.conform-nvim.settings.formatters_by_ft = let
    web = {
      __unkeyed-1 = "biome";
      __unkeyed-2 = "prettier";
      stop_after_first = true;
    };
  in {
    javascript = web;
    javascriptreact = web;
  };

  autoCmd = [
    {
      event = "FileType";
      pattern = ["javascript" "javascriptreact"];
      callback = lib.nixvim.mkRaw ''
        function()
          vim.opt_local.tabstop = 2
          vim.opt_local.shiftwidth = 2
        end
      '';
    }
  ];
}
