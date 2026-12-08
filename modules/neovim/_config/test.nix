{lib, ...}: let
  lua = mode: key: code: desc: {
    inherit mode key;
    action = lib.nixvim.mkRaw "function() ${code} end";
    options.desc = desc;
  };
  neotest = code: "require('neotest').${code}";
in {
  # adapters are in lang/*.nix; results show as signs, coloured in ./colourscheme.nix
  plugins.neotest = {
    enable = true;
    # skip hidden directories when looking for tests: .direnv holds a copy of
    # the devshell's nixpkgs, .venv the project's packages
    settings.discovery.filter_dir = lib.nixvim.mkRaw ''
      function(name)
        return not vim.startswith(name, ".")
      end
    '';
  };

  keymaps = [
    (lua "n" "<leader>tr" (neotest "run.run()") "Run nearest test")
    (lua "n" "<leader>tt" (neotest "run.run(vim.fn.expand('%'))") "Run tests in file")
    (lua "n" "<leader>tT" (neotest "run.run(vim.uv.cwd())") "Run all test files")
    (lua "n" "<leader>td" (neotest "run.run({ strategy = 'dap' })") "Debug nearest test")
    (lua "n" "<leader>tl" (neotest "run.run_last()") "Run last test")
    (lua "n" "<leader>ts" (neotest "summary.toggle()") "Toggle test summary")
    (lua "n" "<leader>to" (neotest "output_panel.toggle()") "Toggle test output panel")
    (lua "n" "<leader>tS" (neotest "run.stop()") "Stop tests")
  ];
}
