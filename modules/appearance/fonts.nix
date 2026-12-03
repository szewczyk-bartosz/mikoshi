{...}: {
  flake.modules.nixos.fonts = {
    config,
    lib,
    pkgs,
    ...
  }: {
    options.mikoshi.fonts.enable = lib.mkEnableOption "mikoshi font selection";

    config = lib.mkIf config.mikoshi.fonts.enable {
      fonts = {
        enableDefaultPackages = true;
        packages = with pkgs; [
          noto-fonts
          noto-fonts-cjk-sans
          noto-fonts-cjk-serif
          noto-fonts-color-emoji
          liberation_ttf
          nerd-fonts.jetbrains-mono
        ];
        fontconfig = {
          defaultFonts = {
            serif = ["Noto Serif"];
            sansSerif = lib.mkDefault ["Noto Sans"];
            monospace = ["JetBrainsMono Nerd Font"];
            emoji = ["Noto Color Emoji"];
          };
        };
      };
    };
  };
}
