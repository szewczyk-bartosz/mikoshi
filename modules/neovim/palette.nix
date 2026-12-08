# The editor's palette fields: `info` and `hint` for diagnostics, and the
# `code` section for syntax. Registered for every palette, so palette files can
# set them whether or not the editor is enabled.
{
  config,
  lib,
  ...
}: let
  inherit (config.flake.lib) derived;

  # fallbacks, from catppuccin/nvim's lua/catppuccin/palettes/{mocha,latte}.lua
  catppuccin = {
    mocha = {
      overlay2 = "#9399b2";
      mauve = "#cba6f7";
      sky = "#89dceb";
      text = "#cdd6f4";
      maroon = "#eba0ac";
      lavender = "#b4befe";
      yellow = "#f9e2af";
      red = "#f38ba8";
      blue = "#89b4fa";
      pink = "#f5c2e7";
      peach = "#fab387";
      green = "#a6e3a1";
    };
    latte = {
      overlay2 = "#7c7f93";
      mauve = "#8839ef";
      sky = "#04a5e5";
      text = "#4c4f69";
      maroon = "#e64553";
      lavender = "#7287fd";
      yellow = "#df8e1d";
      red = "#d20f39";
      blue = "#1e66f5";
      pink = "#ea76cb";
      peach = "#fe640b";
      green = "#40a02b";
    };
  };

  # role = [catppuccin fallback, what it colours]
  roles = {
    comment = ["overlay2" "Comments."];
    keyword = ["mauve" "Keywords and built-in types (`fn`, `if`, `return`, `i32`)."];
    operator = ["sky" "Operators."];
    punctuation = ["overlay2" "Brackets and delimiters."];
    variable = ["text" "Plain identifiers."];
    parameter = ["maroon" "Function parameters."];
    member = ["lavender" "Fields and properties, including JSON keys."];
    module = ["yellow" "Namespaces, crates and imported modules."];
    builtin = ["red" "Built-in variables and functions (`self`, `this`, `print`)."];
    function = ["blue" "Functions and methods, where defined and where called."];
    macro = ["pink" "Macros (Rust's `println!`)."];
    type = ["yellow" "Types: classes, interfaces, enums and enum variants."];
    attribute = ["peach" "Attributes, decorators and annotations (`#[derive]`, `@dataclass`)."];
    string = ["green" "Strings."];
    escape = ["pink" "Escape sequences, regular expressions and other special strings."];
    constant = ["peach" "Constants, numbers, booleans and characters."];
    tag = ["blue" "HTML, JSX and Astro tag names."];
    tagAttribute = ["yellow" "HTML attributes and JSX props."];
  };
in {
  paletteExtensions = [
    ({
      config,
      polarity,
      ...
    }: let
      flavour =
        if polarity == "dark"
        then "mocha"
        else "latte";
    in {
      options = {
        info = derived "Informational diagnostics." config.terminal.normal.blue "config.terminal.normal.blue";
        hint = derived "Diagnostic hints." config.terminal.normal.cyan "config.terminal.normal.cyan";
        code = lib.mapAttrs (_: role: let
          name = builtins.elemAt role 0;
        in
          derived "Syntax: ${builtins.elemAt role 1}" catppuccin.${flavour}.${name} "catppuccin.${flavour}.${name}")
        roles;
      };
    })
  ];
}
