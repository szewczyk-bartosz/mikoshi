{...}: {
  flake.modules.nixos.audio = {
    config,
    lib,
    ...
  }: {
    options.mikoshi.audio = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = config.mikoshi.meta.system.base;
        description = "Audio setup";
      };
    };
    config = lib.mkIf config.mikoshi.audio.enable {
      services.pipewire = {
        enable = lib.mkDefault true;
        pulse.enable = lib.mkDefault true;
      };
    };
  };
}
