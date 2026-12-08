{config, ...}: {
  plugins.treesitter.grammarPackages = [config.plugins.treesitter.package.builtGrammars.html];

  lsp.servers.html = {
    enable = true;
    packageFallback = true;
  };

  plugins.conform-nvim.settings.formatters_by_ft.html = ["prettier"];
}
