{
  config,
  lib,
  ...
}: {
  plugins.treesitter.grammarPackages = [config.plugins.treesitter.package.builtGrammars.python];

  # types
  lsp.servers.basedpyright = {
    enable = true;
    packageFallback = true;
  };

  # lint, fixes, import sorting and formatting (on save, through conform's LSP fallback)
  lsp.servers.ruff = {
    enable = true;
    packageFallback = true;
    # basedpyright's hover is the useful one
    config.on_attach = lib.nixvim.mkRaw ''
      function(client)
        client.server_capabilities.hoverProvider = false
      end
    '';
  };
}
