{
  # the markdown grammars are in ../core.nix, since help and hover use them too
  plugins.conform-nvim.settings.formatters_by_ft.markdown = ["prettier"];
}
