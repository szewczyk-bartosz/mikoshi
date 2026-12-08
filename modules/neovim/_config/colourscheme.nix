# The Mikoshi colourscheme, generated from the palette as colors/mikoshi.lua.
# Each group gets its colour from one place; everything else links to these.
{
  config,
  lib,
  mikoshiLib,
  ...
}: let
  inherit (config.mikoshi) polarity;
  p = mikoshiLib.resolvePalette "mikoshi.neovim" config.mikoshi.palette polarity;
  c = p.code;
  t = p.terminal;

  # `weight` of colour a over b, for tinted backgrounds
  mix = a: b: weight: let
    channel = hex: i: lib.fromHexString (builtins.substring i 2 hex);
    blend = i: builtins.floor (channel a i * weight + channel b i * (1 - weight) + 0.5);
  in
    "#" + lib.concatMapStrings (i: lib.fixedWidthString 2 "0" (lib.toLower (lib.toHexString (blend i)))) [1 3 5];

  # syntax: code role -> the groups it colours. Treesitter captures link to the
  # legacy groups, and `@a.b` falls back to `@a`, so only captures whose default
  # link lands on another role are listed.
  syntax = {
    comment = ["Comment"];
    keyword = ["Statement" "PreProc" "@type.builtin" "@type.qualifier"];
    operator = ["Operator"];
    punctuation = ["Delimiter" "@punctuation.special" "@tag.delimiter"];
    variable = ["Identifier" "@variable"];
    parameter = ["@variable.parameter"];
    member = ["@variable.member" "@property"];
    module = ["@module" "@module.builtin"];
    builtin = ["@variable.builtin" "@function.builtin" "@lsp.typemod.function.defaultLibrary" "@lsp.typemod.variable.defaultLibrary"];
    function = ["Function"];
    macro = ["Macro" "@function.macro" "@constant.macro"];
    type = ["Type" "@constructor" "@lsp.type.enumMember"];
    attribute = ["@attribute" "@attribute.builtin"];
    string = ["String"];
    escape = ["Special" "SpecialChar"];
    constant = ["Constant" "@constant.builtin"];
    tag = ["Tag" "@tag.builtin"];
    tagAttribute = ["@tag.attribute"];
  };

  # editor UI, layered like appearance.nix's adwaitaColors
  on = fg: bg: {inherit fg bg;};
  bold = spec: spec // {bold = true;};
  ui = {
    # base: backdrops and fields
    Normal = on p.text p.base;
    LineNr.fg = p.muted;
    NonText.fg = p.muted;
    Conceal.fg = p.muted;
    Title = bold {fg = p.text;};
    Directory.fg = t.normal.blue;
    ErrorMsg.fg = p.danger;
    WarningMsg.fg = p.warning;
    MoreMsg.fg = t.normal.blue;
    Question.fg = t.normal.blue;
    Todo = bold {fg = p.warning;};
    Substitute = on p.base t.normal.red;
    Search = on p.base p.muted;
    # surface: bars, and the current line
    StatusLine = on p.text p.surface;
    StatusLineNC = on p.muted p.surface;
    WinBar = on p.text p.surface;
    WinBarNC = on p.muted p.surface;
    TabLine = on p.muted p.surface;
    TabLineFill.bg = p.surface;
    TabLineSel = on p.text p.base;
    CursorLine.bg = p.surface;
    ColorColumn.bg = p.surface;
    Folded = on p.muted p.surface;
    # overlay: floats, popups, the completion menu and the picker
    NormalFloat = on p.text p.overlay;
    FloatTitle = bold (on p.text p.overlay);
    Pmenu = on p.text p.overlay;
    PmenuSbar.bg = p.overlay;
    # subtle: borders
    FloatBorder = on p.subtle p.overlay;
    WinSeparator.fg = p.subtle;
    PmenuThumb.bg = p.subtle;
    # highlight: selection
    Visual.bg = p.highlight;
    PmenuSel.bg = p.highlight;
    QuickFixLine.bg = p.highlight;
    # accent: focus
    Cursor = on p.base p.accent;
    CursorLineNr = bold {fg = p.accent;};
    MatchParen = bold {fg = p.accent;};
    CurSearch = on p.base p.accent;
    IncSearch.link = "CurSearch";
  };

  # diagnostics and spelling, never from code roles
  curl = sp: {
    inherit sp;
    undercurl = true;
  };
  diagnostics =
    lib.concatMapAttrs (name: colour: {
      "Diagnostic${name}".fg = colour;
      "DiagnosticUnderline${name}" = curl colour;
    }) {
      Error = p.danger;
      Warn = p.warning;
      Info = p.info;
      Hint = p.hint;
      Ok = t.normal.green;
    };
  spelling = lib.mapAttrs (_: curl) {
    SpellBad = p.danger;
    SpellCap = p.warning;
    SpellLocal = p.info;
    SpellRare = p.hint;
  };

  # diff and git (gitsigns links to Added/Changed/Removed, git-conflict to Diff*)
  diff = {
    Added.fg = t.normal.green;
    Changed.fg = t.normal.yellow;
    Removed.fg = t.normal.red;
    DiffAdd.bg = mix t.normal.green p.base 0.25;
    DiffChange.bg = mix t.normal.yellow p.base 0.15;
    DiffText.bg = mix t.normal.yellow p.base 0.35;
    DiffDelete = on t.normal.red (mix t.normal.red p.base 0.2);
  };

  # only where a plugin's own links don't fit
  plugins = let
    mode = bg: bold (on p.base bg);
  in {
    SnacksPickerInputBorder = on p.accent p.overlay;
    SnacksDashboardHeader.fg = p.accent;
    SnacksIndent.fg = p.surface;
    SnacksIndentScope.fg = p.subtle;
    WhichKey.fg = p.accent;
    MiniStatuslineModeNormal = mode p.accent;
    MiniStatuslineModeInsert = mode t.normal.blue;
    MiniStatuslineModeVisual = mode t.normal.green;
    MiniStatuslineModeReplace = mode t.normal.red;
    MiniStatuslineModeCommand = mode t.normal.yellow;
    MiniStatuslineModeOther = mode t.normal.cyan;
    # debugger and tests: diagnostics colours only
    DapBreakpoint.link = "DiagnosticError";
    DapBreakpointCondition.link = "DiagnosticError";
    DapBreakpointRejected.link = "DiagnosticHint";
    DapLogPoint.link = "DiagnosticInfo";
    DapStopped.link = "DiagnosticWarn";
    DapStoppedLine.bg = mix p.warning p.base 0.15;
    NvimDapViewThreadStopped.link = "DapStopped";
    NeotestPassed.link = "DiagnosticOk";
    NeotestFailed.link = "DiagnosticError";
    NeotestRunning.link = "DiagnosticWarn";
    NeotestSkipped.link = "DiagnosticInfo";
    NeotestWatching.link = "DiagnosticInfo";
    NeotestTarget.link = "CursorLineNr";
    NeotestAdapterName.link = "Title";
    NeotestNamespace.link = "Title";
    NeotestFile.link = "Directory";
    NeotestDir.link = "Directory";
    NeotestIndent.link = "NonText";
    NeotestExpandMarker.link = "NonText";
    NeotestWinSelect.link = "CurSearch";
    NeotestMarked.link = "CursorLineNr";
    NeotestBorder.link = "FloatBorder";
    GrugFarResultsAddIndicator.link = "Added";
    GrugFarResultsChangeIndicator.link = "Changed";
    GrugFarResultsRemoveIndicator.link = "Removed";
  };

  groups =
    lib.concatMapAttrs (role: names: lib.genAttrs names (_: {fg = c.${role};})) syntax
    // ui // diagnostics // spelling // diff // plugins;
  # :terminal and lazygit get ghostty's colours, in the same order
  ansi = map (slot: t.normal.${slot}) mikoshiLib.ansiSlots ++ map (slot: t.bright.${slot}) mikoshiLib.ansiSlots;
in {
  opts.background = polarity;
  colorscheme = "mikoshi";
  extraFiles."colors/mikoshi.lua".text = ''
    vim.cmd.highlight("clear")
    vim.g.colors_name = "mikoshi"
    for name, spec in pairs(${lib.nixvim.toLuaObject groups}) do
      vim.api.nvim_set_hl(0, name, spec)
    end
    for i, colour in ipairs(${lib.nixvim.toLuaObject ansi}) do
      vim.g["terminal_color_" .. (i - 1)] = colour
    end
  '';
}
