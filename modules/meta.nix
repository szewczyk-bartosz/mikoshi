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
            default = import ../palettes/sage.nix;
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
          type = lib.types.listOf (lib.types.submodule {
            options = {
              layout = lib.mkOption  {
                type = lib.types.str;
                example = "pl";
                description = "The XKB layout name";
              };
              variant = lib.mkOption {
                type = lib.types.str;
                default = "";
                example = "phonetic";
                description = "XKB variant to set, empty byu default";
              };
            };
          });
          default = [{layout = "gb"; }];
          description = "the keyboard layouts to set, in switching order";
        };
      };
    };
  };
}
