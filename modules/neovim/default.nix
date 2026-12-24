{
  inputs,
  config,
  self,
  ...
}: let
  inherit (self.lib) mkEnableTrue paletteOption;
  nixvimModule = config.flake.modules.nixvim.neovim;
in {
  imports = [inputs.nixvim.flakeModules.default];
  _module.args.flake = self;

  # `nix run .#neovim` launches the editor with mikoshi's defaults,
  # `nix flake check` builds it and starts it once
  nixvim = {
    packages.enable = true;
    checks.enable = true;
  };

  flake.modules.nixvim.neovim = {
    imports = [(self.inputs.import-tree ./_config)];
    _module.args = {
      flake = self;
    };
  };

  perSystem = {system, ...}: {
    nixvimConfigurations.neovim = inputs.nixvim.lib.evalNixvim {
      inherit system;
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
    neovim = self.neovim.${pkgs.stdenv.hostPlatform.system}.extendModules {
      modules = [
        {
          mikoshi = {
            hostName = config.networking.hostName;
            inherit (cfg) jkEscape nixdFlake palette;
            polarity = config.mikoshi.meta.theme.polarity;
          };
        }
      ];
    };
  in {
    options.mikoshi.neovim = {
      enable = mkEnableTrue "Neovim, set as the default editor and aliased to vi and vim";
      jkEscape = lib.mkEnableOption "jk in insert mode as Escape";
      palette = paletteOption config.mikoshi.meta.theme.palette;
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
