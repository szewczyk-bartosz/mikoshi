{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mikoshi;
  inherit (lib.nixvim) toLuaObject;
  flake =
    if cfg.nixdFlake == null
    then toLuaObject "(toString ./.)"
    else toLuaObject ''"${cfg.nixdFlake}"'';
  host =
    if cfg.hostName == null
    then "vim.fn.hostname()"
    else toLuaObject cfg.hostName;
  options = path: ''
    string.format("(builtins.getFlake %s).nixosConfigurations.%q.options${path}", ${flake}, ${host})
  '';
in {
  plugins.treesitter.grammarPackages = [config.plugins.treesitter.package.builtGrammars.nix];

  lsp.servers.nixd = {
    enable = true;
    packageFallback = true;
    config.settings.nixd.options = {
      nixos.expr = lib.nixvim.mkRaw (options "");
      home-manager.expr = lib.nixvim.mkRaw (options ".home-manager.users.type.getSubOptions []");
    };
  };

  plugins.conform-nvim.settings.formatters_by_ft.nix = ["alejandra"];
  plugins.lint.lintersByFt.nix = ["statix" "deadnix"];
  extraPackagesAfter = with pkgs; [alejandra statix deadnix];

  autoCmd = [
    {
      event = "FileType";
      pattern = "nix";
      callback = lib.nixvim.mkRaw ''
        function()
          vim.opt_local.tabstop = 2
          vim.opt_local.shiftwidth = 2
        end
      '';
    }
  ];
}
