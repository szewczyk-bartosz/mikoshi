{
  inputs,
  config,
  ...
}: let
  mkEnableTrue = config.flake.lib.mkEnableTrue;
  nixvimModule = config.flake.modules.nixvim.neovim;
  nixvimConfigurations = config.flake.nixvimConfigurations;
in {
  imports = [inputs.nixvim.flakeModules.default];

  # `nix run .#neovim` launches the editor with mikoshi's defaults,
  # `nix flake check` builds it and starts it once
  nixvim = {
    packages.enable = true;
    checks.enable = true;
  };

  flake.modules.nixvim.neovim = ./_config;

  perSystem = {system, ...}: {
    nixvimConfigurations.neovim = inputs.nixvim.lib.evalNixvim {
      inherit system;
      # mikoshi's own nixpkgs, which the flake input already follows
      modules = [nixvimModule {nixpkgs.source = inputs.nixpkgs;}];
    };
  };

  flake.modules.nixos.neovim = {
    config,
    lib,
    pkgs,
    ...
  }: let
    cfg = config.mikoshi.neovim;
    neovim = nixvimConfigurations.${pkgs.stdenv.hostPlatform.system}.neovim.extendModules {
      modules = [
        {
          mikoshi = {
            hostName = config.networking.hostName;
            inherit (cfg) jkEscape nixdFlake;
          };
        }
      ];
    };
  in {
    options.mikoshi.neovim = {
      enable = mkEnableTrue "Neovim, set as the default editor and aliased to vi and vim";
      jkEscape = lib.mkEnableOption "jk in insert mode as Escape";
      nixdFlake = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "/home/samurai/nixos";
        description = ''
          Flake whose nixosConfigurations.<hostName> nixd reads NixOS option
          completions from. When null, nixd uses the flake in the directory
          nvim was opened in, so completions only work from inside that flake.
        '';
      };
    };

    config = lib.mkIf cfg.enable {
      environment.systemPackages = [neovim.config.build.package];
      environment.variables.EDITOR = "nvim";
    };
  };
}
