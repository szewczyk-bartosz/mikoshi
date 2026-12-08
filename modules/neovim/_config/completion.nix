{
  plugins.friendly-snippets.enable = true;

  plugins.blink-cmp = {
    enable = true;
    settings = {
      signature.enabled = true;
      # <CR> accept, <C-n>/<C-p> next/previous, <C-y> select and accept,
      # <C-e> close, <Tab>/<S-Tab> jump through snippet fields
      keymap.preset = "enter";
    };
  };
}
