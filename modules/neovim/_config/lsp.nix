{
  # upstream default server configs; servers are switched on in lang/*.nix
  plugins.lspconfig.enable = true;

  # everything else uses neovim's own LSP keys (K, grn, gra, grr, gri, grt, gO, ]d, [d)
  lsp.keymaps = [
    {
      key = "gd";
      lspBufAction = "definition";
      options.desc = "Go to definition";
    }
  ];
}
