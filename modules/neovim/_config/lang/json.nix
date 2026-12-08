{config, ...}: {
  plugins.treesitter.grammarPackages = [config.plugins.treesitter.package.builtGrammars.json];

  # schemas for package.json, tsconfig.json and the rest of SchemaStore
  lsp.servers.jsonls = {
    enable = true;
    packageFallback = true;
  };
  plugins.schemastore = {
    enable = true;
    json.enable = true;
    yaml.enable = true;
  };

  plugins.conform-nvim.settings.formatters_by_ft.json = ["prettier"];
}
