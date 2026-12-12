{
  config,
  lib,
  ...
}: {
  plugins.treesitter.grammarPackages = [config.plugins.treesitter.package.builtGrammars.yaml];

  # SchemaStore (see ./json.nix) covers GitHub Actions workflows and the like
  lsp.servers.yamlls = {
    enable = true;
    packageFallback = true;
  };

  plugins.conform-nvim.settings.formatters_by_ft.yaml = ["prettier"];

  autoCmd = [
    {
      event = "FileType";
      pattern = "yaml";
      callback = lib.nixvim.mkRaw ''
        function()
          vim.opt_local.tabstop = 2
          vim.opt_local.shiftwidth = 2
        end
      '';
    }
  ];
}
