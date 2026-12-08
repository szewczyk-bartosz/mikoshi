{config, ...}: {
  plugins.treesitter.grammarPackages = [config.plugins.treesitter.package.builtGrammars.css];

  lsp.servers.cssls = {
    enable = true;
    packageFallback = true;
  };

  plugins.conform-nvim.settings.formatters_by_ft.css = ["prettier"];
}
