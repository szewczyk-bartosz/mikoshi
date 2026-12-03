{
  inputs,
  config,
  ...
}: let
  hmFor = config.flake.lib.hmFor;
  cfg = config.mikoshi.base;
  hmClass = config.flake.modules.homeManager;
in {
  flake.modules.nixos.base = {
    config,
    lib,
    ...
  }: {
    options.mikoshi.base = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = " home-manager settings, nix experimental-features, locale, timezone, just provides some defaults";
      };
    };

    config = lib.mkIf cfg.enable {
      imports = [inputs.home-manager.nixosModules.home-manager];
      home-manager.useGlobalPkgs = true;
      home-manager.useUserPackages = true;
      home-manager.users = hmFor config.mikoshi.meta.users hmClass.base;

      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];

      console = {
        font = lib.mkDefault "Lat2-Terminus16";
        useXkbConfig = lib.mkDefault true;
      };
      i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
      time.timeZone = lib.mkDefault "Europe/London";
      services.xserver.xkb.layout = lib.mkDefault (
        lib.concatStringsSep "," config.mikoshi.meta.keyboardLayouts
      );
    };
  };
}
