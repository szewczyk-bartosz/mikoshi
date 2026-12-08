{lib, ...}: {
  plugins.friendly-snippets.enable = true;

  plugins.blink-cmp = {
    enable = true;
    settings = {
      signature.enabled = true;
      keymap = {
        preset = "none";
        "<CR>" = ["accept" "fallback"];
        "<Esc>" = ["hide" "fallback"];
        "<C-Space>" = ["show" "fallback"];
        "<C-d>" = ["scroll_documentation_up" "fallback"];
        "<C-f>" = ["scroll_documentation_down" "fallback"];
        "<Tab>" = [
          "select_next"
          "snippet_forward"
          # open the menu when there's a word before the cursor
          (lib.nixvim.mkRaw ''
            function(cmp)
              local _, col = unpack(vim.api.nvim_win_get_cursor(0))
              if col ~= 0 and vim.api.nvim_get_current_line():sub(col, col):match("%s") == nil then
                return cmp.show()
              end
            end
          '')
          "fallback"
        ];
        "<S-Tab>" = ["select_prev" "snippet_backward" "fallback"];
      };
    };
  };
}
