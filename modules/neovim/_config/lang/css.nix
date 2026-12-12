{
  config,
  lib,
  ...
}: {
  plugins.treesitter.grammarPackages = [config.plugins.treesitter.package.builtGrammars.css];

  lsp.servers.cssls = {
    enable = true;
    packageFallback = true;
  };

  plugins.conform-nvim.settings.formatters_by_ft.css = ["prettier"];

  autoCmd = [
    {
      event = "FileType";
      pattern = "css";
      callback = lib.nixvim.mkRaw ''
        function()
          vim.opt_local.tabstop = 2
          vim.opt_local.shiftwidth = 2
        end
      '';
    }
  ];
}
