# Th sage mikoshi palette, as a palette set (see paletteSetType in lib.nix).
{
  dark = {
    base = "#161b17"; # dried-leaf charcoal
    surface = "#1e241f";
    overlay = "#282e28";
    subtle = "#3c443c";
    text = "#dee5dc"; # leaf underside, 13.6:1
    muted = "#99a39a"; # 6.7:1
    accent = "#9dc1a1"; # sage leaf, 8.8:1
    border = "#9dc1a1";
    danger = "#d88d7e"; # clay
    warning = "#d3bd87"; # straw
    highlight = "#2b3b2d"; # moss, text 9.3:1 on it
    # three families: leaf greens (string, function, member, module, operator),
    # dry warms (constant, attribute, type) and blossom (escape, macro, parameter)
    code = {
      comment = "#80897e"; # grey leaf, quieter than muted
      keyword = "#d9b982"; # straw: structure reads warm
      operator = "#99b1a8";
      punctuation = "#909791";
      variable = "#dee5dc"; # plain text
      parameter = "#d9c3ac"; # sand
      member = "#c3d3c5"; # pale sage
      module = "#b1b590"; # olive
      builtin = "#d0897d"; # rust
      function = "#9dc7c7"; # eucalyptus, the only cool note
      macro = "#e1aaaf";
      type = "#cddbb0"; # lichen
      attribute = "#d4a188";
      string = "#a6c99f"; # leaf
      escape = "#e1aaaf"; # rosehip (Nix paths land here)
      constant = "#d4a188"; # clay
      tag = "#9dc7c7";
      tagAttribute = "#b1b590";
    };
    terminal = {
      normal = {
        black = "#272d28";
        red = "#cd8b7a"; # clay
        green = "#9bbf9f"; # sage leaf
        yellow = "#cebd8a"; # straw
        blue = "#86a3b8"; # dusk slate
        magenta = "#ac9cc1"; # salvia flower
        cyan = "#aecfce"; # eucalyptus frost
        white = "#c5cdc5";
      };
      bright = {
        black = "#6c746c"; # comments and dim text, 3.6:1
        red = "#e2ac9d";
        green = "#bddac0";
        yellow = "#e5d7ae";
        blue = "#adc5d6";
        magenta = "#cabddc";
        cyan = "#cae4e4";
        white = "#eef3ef";
      };
    };
  };
  light = {
    base = "#f3f5f0"; # pale silvered leaf
    surface = "#e5ebe6";
    overlay = "#ffffff";
    subtle = "#cdd5cd";
    text = "#1e251f"; # 14.3:1
    muted = "#59645a"; # 5.6:1
    accent = "#4b6f50"; # sage leaf, deepened to 4.7:1 on surface
    border = "#4b6f50";
    danger = "#a34a3e"; # clay
    warning = "#806020"; # straw
    highlight = "#cae0cc"; # new growth, text 11.2:1 on it
    # the dark families darkened to 4.7:1 or better on base (type to 6:1, to
    # stay apart from constant); comment and punctuation stay quieter
    code = {
      comment = "#697366";
      keyword = "#805c14";
      operator = "#577369";
      punctuation = "#6b726b";
      variable = "#1e251f";
      parameter = "#806950";
      member = "#607163";
      module = "#6d7047";
      builtin = "#a15246";
      function = "#447575";
      macro = "#985c64";
      type = "#556233";
      attribute = "#976043";
      string = "#507647";
      escape = "#985c64";
      constant = "#976043";
      tag = "#447575";
      tagAttribute = "#6d7047";
    };
    terminal = {
      normal = {
        black = "#1e251f";
        red = "#995342"; # clay
        green = "#4b7251"; # sage leaf
        yellow = "#7d6a30"; # straw
        blue = "#3b5a71"; # dusk slate
        magenta = "#6c5a80"; # salvia flower
        cyan = "#527574"; # eucalyptus frost
        white = "#cdd5cd";
      };
      bright = {
        black = "#59645a";
        red = "#9c5e4f";
        green = "#57785b";
        yellow = "#7f6f3f";
        blue = "#456074";
        magenta = "#726284";
        cyan = "#577575";
        white = "#ffffff";
      };
    };
  };
}
