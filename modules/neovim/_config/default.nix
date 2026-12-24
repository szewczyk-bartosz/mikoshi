{
  lib,
  flake,
  ...
}: {
  options.mikoshi = {
    jkEscape = lib.mkEnableOption "jk in insert mode as Escape";

    palette = lib.mkOption {
      type = flake.lib.paletteSetType;
      default = import ../../../palettes/purple-dream.nix;
      description = "Palette set the colourscheme is generated from.";
    };

    polarity = lib.mkOption {
      type = lib.types.enum ["dark" "light"];
      default = "dark";
      description = "Which polarity should be used";
    };
  };
}
