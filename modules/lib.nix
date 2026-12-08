{
  config,
  lib,
  ...
}: let
  inherit (lib) mkOption types literalExpression;

  hex = types.strMatching "#[0-9a-fA-F]{6}";
  colour = description:
    mkOption {
      type = hex;
      inherit description;
    };
  # a colour that falls back to `fallback` (a value) shown as `text` in the docs
  derived = description: fallback: text:
    mkOption {
      type = hex;
      default = fallback;
      defaultText = literalExpression text;
      inherit description;
    };

  ansiSlots = ["black" "red" "green" "yellow" "blue" "magenta" "cyan" "white"];

  basePalette = {config, ...}: {
    options = {
      base = colour "Window and terminal background.";
      surface = colour "Raised surfaces: bars, headers, sidebars.";
      overlay = colour "Cards and popovers above surface.";
      subtle = colour "Borders and inactive elements.";
      text = colour "Primary foreground.";
      muted = colour "Secondary foreground.";
      accent = colour "Accent: focus, cursor, active elements.";
      border = colour "Focused borders.";
      danger = colour "Errors and urgent states.";
      warning = colour "Warnings.";
      highlight = colour "Selected text background.";

      terminal.normal = {
        black = derived "ANSI 0. Should stay the darkest grey in both polarities." config.overlay "config.overlay";
        red = derived "ANSI 1." config.danger "config.danger";
        green = colour "ANSI 2.";
        yellow = derived "ANSI 3." config.warning "config.warning";
        blue = colour "ANSI 4.";
        magenta = derived "ANSI 5." config.accent "config.accent";
        cyan = colour "ANSI 6.";
        white = derived "ANSI 7. Should stay the lightest grey in both polarities." config.text "config.text";
      };

      terminal.bright =
        lib.genAttrs ansiSlots (slot:
          derived "ANSI ${slot}, bright variant (8-15)." config.terminal.normal.${slot} "config.terminal.normal.${slot}");
    };
  };

  # The fields above plus any from paletteExtensions, which get the variant's
  # polarity ("dark" or "light") as a module argument for their fallbacks.
  paletteType = polarity:
    types.submoduleWith {
      shorthandOnlyDefinesConfig = true;
      modules = [basePalette {_module.args.polarity = polarity;}] ++ config.paletteExtensions;
    };

  # A palette may define only the polarities it supports.
  paletteSetType = types.submodule {
    options = lib.genAttrs ["dark" "light"] (polarity:
      mkOption {
        type = types.nullOr (paletteType polarity);
        default = null;
        description = "The ${polarity} variant, or null if this palette has none.";
      });
  };
in {
  options.paletteExtensions = mkOption {
    type = types.listOf types.deferredModule;
    default = [];
    description = "Modules adding fields to every palette.";
  };

  config.flake.lib.derived = derived;

  config.flake.lib.hmFor = users: module:
    lib.genAttrs users (_: {imports = [module];});

  config.flake.lib.mkEnableTrue = description:
    lib.mkOption {
      type = types.bool;
      default = true;
      inherit description;
    };

  # Only the base palette's own colours: nested sections, and fields added by
  # paletteExtensions, would break or clutter the gtk colours
  config.flake.lib.gtkColors = palette:
    lib.concatStrings
    (lib.mapAttrsToList (name: hex: "@define-color ${name} ${hex};\n")
      (lib.filterAttrs (name: v: builtins.isString v && (basePalette {config = null;}).options ? ${name}) palette));

  config.flake.lib.ansiSlots = ansiSlots;
  config.flake.lib.paletteType = paletteType;
  config.flake.lib.paletteSetType = paletteSetType;

  # per-module palette option, defaulting to the global one
  config.flake.lib.paletteOption = global:
    mkOption {
      type = paletteSetType;
      default = global;
      defaultText = literalExpression "config.mikoshi.meta.theme.palette";
      description = "Palette for this module. Defaults to the global palette; may define only one polarity, but must define the one mikoshi.meta.theme.polarity selects.";
    };

  config.flake.lib.resolvePalette = where: set: polarity: let
    defined = lib.attrNames (lib.filterAttrs (_: v: v != null) set);
  in
    if set.${polarity} or null != null
    then set.${polarity}
    else
      throw "mikoshi: ${where} palette has no '${polarity}' variant, but mikoshi.meta.theme.polarity = \"${polarity}\" (defined: ${
        if defined == []
        then "none"
        else lib.concatStringsSep ", " defined
      })";
}
