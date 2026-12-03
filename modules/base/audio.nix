{...}: {
  flake.modules.nixos.audio = {
    config,
    lib,
    ...
  }: {
    options.mikoshi.audio.enable = lib.mkEnableOption "mikoshi audio setup";
    config = lib.mkIf config.mikoshi.audio.enable {
      services.pipewire = {
        enable = lib.mkDefault true;
        pulse.enable = lib.mkDefault true;
      };
    };
  };
}
