{config, ...}: let
  paletteSetType = config.flake.lib.paletteSetType;
in {
  flake.modules.nixos.base = {
    config,
    lib,
    ...
  }: {
    options.mikoshi = {
      meta = {
        theme = {
          polarity = lib.mkOption {
            type = lib.types.enum ["dark" "light"];
            default = "dark";
            description = "Colour scheme used by every themed surface.";
          };
          palette = lib.mkOption {
            type = paletteSetType;
            default = import ../palettes/purple-dream.nix;
            defaultText = lib.literalExpression "import ./_palette.nix";
            description = ''
              Global palette set. Every themed module's own `palette` option
              defaults to this. mikoshi.meta.theme.polarity picks the variant used, and
              still drives the icon theme and GTK colour scheme on its own.
            '';
          };
        };
        system = {
          base = lib.mkEnableOption "mikoshi base system setup (networking, audio, locale, garbage collection)";
          };
        users = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          description = "Users to configure via home-manager on this host";
        };
        keyboardLayouts = lib.mkOption {
          default = ["gb"];
          type = lib.types.listOf lib.types.str;
          description = "the keyboard layouts to set";
        };
      };
    };
  };
}
