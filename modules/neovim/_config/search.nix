{lib, ...}: {
  # project-wide search and replace
  plugins.grug-far.enable = true;

  keymaps = [
    {
      mode = "n";
      key = "<leader>sr";
      action = lib.nixvim.mkRaw "function() require('grug-far').open({ prefills = { search = vim.fn.expand('<cword>') } }) end";
      options.desc = "Search and replace";
    }
    {
      mode = "x";
      key = "<leader>sr";
      action = lib.nixvim.mkRaw "function() require('grug-far').with_visual_selection() end";
      options.desc = "Search and replace";
    }
  ];
}
