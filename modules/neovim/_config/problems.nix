{
  plugins.trouble.enable = true;

  keymaps = let
    bind = key: action: desc: {
      mode = "n";
      inherit key action;
      options.desc = desc;
    };
  in [
    (bind "<leader>xx" "<Cmd>Trouble diagnostics toggle<CR>" "Diagnostics (Trouble)")
    (bind "<leader>xX" "<Cmd>Trouble diagnostics toggle filter.buf=0<CR>" "Buffer diagnostics (Trouble)")
    (bind "<leader>xQ" "<Cmd>Trouble qflist toggle<CR>" "Quickfix list (Trouble)")
    (bind "<leader>xL" "<Cmd>Trouble loclist toggle<CR>" "Location list (Trouble)")
  ];
}
