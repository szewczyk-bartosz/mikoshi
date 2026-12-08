{config, ...}: {
  plugins.treesitter.grammarPackages = [config.plugins.treesitter.package.builtGrammars.yaml];

  # SchemaStore (see ./json.nix) covers GitHub Actions workflows and the like
  lsp.servers.yamlls = {
    enable = true;
    packageFallback = true;
  };

  plugins.conform-nvim.settings.formatters_by_ft.yaml = ["prettier"];
}
