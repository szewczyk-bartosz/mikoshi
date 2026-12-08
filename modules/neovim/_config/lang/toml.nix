{config, ...}: {
  plugins.treesitter.grammarPackages = [config.plugins.treesitter.package.builtGrammars.toml];

  # completion, validation and formatting for Cargo.toml, pyproject.toml, ...
  lsp.servers.taplo = {
    enable = true;
    packageFallback = true;
  };
}
