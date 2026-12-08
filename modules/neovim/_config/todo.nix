{lib, ...}: let
  lua = mode: key: code: desc: {
    inherit mode key;
    action = lib.nixvim.mkRaw "function() ${code} end";
    options.desc = desc;
  };
in {
  # TODO, FIX, HACK, NOTE, ... highlighted in comments, in diagnostics colours
  plugins.todo-comments.enable = true;

  keymaps = [
    (lua "n" "]t" "require('todo-comments').jump_next()" "Next todo")
    (lua "n" "[t" "require('todo-comments').jump_prev()" "Previous todo")
    (lua "n" "<leader>st" "Snacks.picker.todo_comments()" "Todos")
    (lua "n" "<leader>sT" "Snacks.picker.todo_comments({ keywords = { 'TODO', 'FIX', 'FIXME' } })" "Todo / fix / fixme")
    {
      mode = "n";
      key = "<leader>xt";
      action = "<Cmd>Trouble todo toggle<CR>";
      options.desc = "Todos (Trouble)";
    }
  ];
}
