{lib, ...}: let
  gs = mode: key: code: desc: {
    inherit mode key;
    action = lib.nixvim.mkRaw "function() require('gitsigns').${code} end";
    options.desc = desc;
  };
in {
  plugins.gitsigns.enable = true;

  # the plugin's repo carries no licence, so nixpkgs marks it unfree
  nixpkgs.config.allowUnfreePackages = ["git-conflict.nvim"];
  plugins.git-conflict = {
    enable = true;
    settings.default_mappings = {
      ours = "<leader>gco";
      theirs = "<leader>gct";
      both = "<leader>gcb";
      none = "<leader>gcn";
      next = "]x";
      prev = "[x";
    };
  };

  keymaps = [
    (gs "n" "]c" "nav_hunk('next')" "Next hunk")
    (gs "n" "[c" "nav_hunk('prev')" "Previous hunk")
    (gs "n" "<leader>gs" "stage_hunk()" "Stage hunk")
    (gs "n" "<leader>gu" "undo_stage_hunk()" "Undo stage hunk")
    (gs "n" "<leader>gr" "reset_hunk()" "Reset hunk")
    (gs "n" "<leader>gp" "preview_hunk()" "Preview hunk")
    (gs "n" "<leader>gb" "blame_line()" "Blame line")
    (gs "n" "<leader>gS" "stage_buffer()" "Stage buffer")
    (gs "n" "<leader>gR" "reset_buffer()" "Reset buffer")
    (gs "n" "<leader>gdd" "diffthis()" "Diff this")
    (gs "n" "<leader>gdp" "diffthis('~')" "Diff project")
    (gs "n" "<leader>gtb" "toggle_current_line_blame()" "Toggle line blame")
    (gs "n" "<leader>gtd" "toggle_deleted()" "Toggle deleted")
  ];
}
