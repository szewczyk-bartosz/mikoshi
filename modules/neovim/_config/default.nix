{
  lib,
  mikoshiLib,
  ...
}: {
  imports = [
    ./core.nix
    ./colourscheme.nix
    ./ui.nix
    ./completion.nix
    ./git.nix
    ./lsp.nix
    ./debug.nix
    ./test.nix
    ./problems.nix
    ./todo.nix
    ./search.nix
    ./lang/nix.nix
    ./lang/rust.nix
    ./lang/python.nix
    ./lang/typescript.nix
    ./lang/javascript.nix
    ./lang/astro.nix
    ./lang/json.nix
    ./lang/yaml.nix
    ./lang/toml.nix
    ./lang/html.nix
    ./lang/css.nix
    ./lang/markdown.nix
  ];

  # host values the NixOS aspect fills in; the standalone package keeps the defaults
  options.mikoshi = {
    hostName = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "nixosConfigurations entry nixd reads options from. null uses the machine's hostname at runtime.";
    };
    jkEscape = lib.mkEnableOption "jk in insert mode as Escape";
    nixdFlake = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Flake nixd reads options from. null uses the flake in the directory nvim was opened in.";
    };
    palette = lib.mkOption {
      type = mikoshiLib.paletteSetType;
      default = import ../../../palettes/purple-dream.nix;
      description = "Palette set the colourscheme is generated from.";
    };
    polarity = lib.mkOption {
      type = lib.types.enum ["dark" "light"];
      default = "dark";
      description = "Which variant of the palette to use.";
    };
  };
}
