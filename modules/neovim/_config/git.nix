{lib, ...}: let
  lua = mode: key: code: desc: {
    inherit mode key;
    action = lib.nixvim.mkRaw "function() ${code} end";
    options.desc = desc;
  };
  gs = mode: key: code: lua mode key "require('gitsigns').${code}";
  cmd = key: command: desc: {
    mode = "n";
    inherit key;
    action = "<Cmd>${command}<CR>";
    options.desc = desc;
  };
  # in visual mode, stage/reset only the selected lines
  range = "{ vim.fn.line('.'), vim.fn.line('v') }";
in {
  plugins.gitsigns.enable = true;

  # changesets and file history side by side; q closes
  plugins.diffview.enable = true;

  # the plugin's repo carries no licence, so nixpkgs marks it unfree
  nixpkgs.config.allowUnfreePackages = ["git-conflict.nvim"];
  # its own keys: co / ct / cb / c0, ]x / [x
  plugins.git-conflict = {
    enable = true;
    settings.default_mappings = true;
  };

  keymaps = [
    (lua "n" "<leader>gs" "Snacks.picker.git_status()" "Git status")
    (lua "n" "<leader>gl" "Snacks.picker.git_log()" "Git log")
    (lua "n" "<leader>gb" "Snacks.picker.git_log_line()" "Blame line (history)")
    (cmd "<leader>gd" "DiffviewOpen" "Diff working tree")
    (cmd "<leader>gD" "DiffviewOpen origin/HEAD...HEAD" "Diff against default branch")
    (cmd "<leader>gf" "DiffviewFileHistory %" "File history")
    (cmd "<leader>gF" "DiffviewFileHistory" "Repo history")

    (gs "n" "]h" "nav_hunk('next')" "Next hunk")
    (gs "n" "[h" "nav_hunk('prev')" "Previous hunk")
    (gs "n" "<leader>ghs" "stage_hunk()" "Stage hunk")
    (gs "n" "<leader>ghr" "reset_hunk()" "Reset hunk")
    (gs "x" "<leader>ghs" "stage_hunk(${range})" "Stage lines")
    (gs "x" "<leader>ghr" "reset_hunk(${range})" "Reset lines")
    (gs "n" "<leader>ghS" "stage_buffer()" "Stage buffer")
    (gs "n" "<leader>ghR" "reset_buffer()" "Reset buffer")
    (gs "n" "<leader>ghu" "undo_stage_hunk()" "Undo stage hunk")
    (gs "n" "<leader>ghp" "preview_hunk()" "Preview hunk")
    (gs "n" "<leader>ghb" "blame_line({ full = true })" "Blame line")
    (gs "n" "<leader>ghd" "diffthis()" "Diff this")
  ];
}
