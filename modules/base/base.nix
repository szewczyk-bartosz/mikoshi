{
  inputs,
  config,
  ...
}: let
  hmFor = config.flake.lib.hmFor;
  hmClass = config.flake.modules.homeManager;
in {
  flake.modules.nixos.base = {
    config,
    lib,
    ...
  }: let
    cfg = config.mikoshi.base;
  in {
    options.mikoshi.base = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "DO NOT TURN THIS OFF UNLESS YOU PROVIDE YOUR OWN HOME-MANAGER: home-manager and its settings, nix experimental-features, locale, timezone, just provides some defaults";
      };
    };

    imports = [inputs.home-manager.nixosModules.home-manager];
    config = {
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
        lib.concatMapStringsSep "," (x: x.layout) config.mikoshi.meta.keyboardLayouts
      );
    };
  };
}
