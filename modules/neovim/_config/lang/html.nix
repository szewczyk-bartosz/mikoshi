{
  config,
  lib,
  ...
}: {
  plugins.treesitter.grammarPackages = [config.plugins.treesitter.package.builtGrammars.html];

  lsp.servers.html = {
    enable = true;
    packageFallback = true;
  };

  plugins.conform-nvim.settings.formatters_by_ft.html = ["prettier"];

  autoCmd = [
    {
      event = "FileType";
      pattern = "html";
      callback = lib.nixvim.mkRaw ''
        function()
          vim.opt_local.tabstop = 2
          vim.opt_local.shiftwidth = 2
        end
      '';
    }
  ];
}
