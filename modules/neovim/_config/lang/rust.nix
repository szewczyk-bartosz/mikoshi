{
  config,
  lib,
  pkgs,
  ...
}: {
  plugins.treesitter.grammarPackages = [config.plugins.treesitter.package.builtGrammars.rust];

  # rustaceanvim runs rust-analyzer itself, with runnables, expand macro,
  # explain error and hover actions under :RustLsp
  plugins.rustaceanvim = {
    enable = true;
    settings.server = {
      # the default turns this into an absolute path once, so a restart after
      # direnv loads would keep the old one; a bare name is looked up each start
      cmd = ["rust-analyzer"];
      default_settings.rust-analyzer.check.command = "clippy";
    };
  };
  # a devshell's rust-analyzer matches its rustc, so it wins
  dependencies.rust-analyzer.packageFallback = true;

  # rustaceanvim finds codelldb on PATH and loads cargo's debug targets into
  # nvim-dap, so :RustLsp debuggables starts a session straight away
  extraPackagesAfter = [pkgs.vscode-extensions.vadimcn.vscode-lldb.adapter];

  # rustaceanvim's own adapter, which runs tests through cargo
  plugins.neotest.settings.adapters = ["require('rustaceanvim.neotest')"];

  # rust-analyzer's grouped code actions and cargo's debug targets, in Rust buffers only
  autoCmd = [
    {
      event = "FileType";
      pattern = "rust";
      callback = lib.nixvim.mkRaw ''
        function(args)
          vim.keymap.set("n", "<leader>cR", function() vim.cmd.RustLsp("codeAction") end,
            { buffer = args.buf, desc = "Code action (Rust)" })
          vim.keymap.set("n", "<leader>dr", function() vim.cmd.RustLsp("debuggables") end,
            { buffer = args.buf, desc = "Debuggables (Rust)" })
        end
      '';
    }
  ];

  # versions, features and completion in Cargo.toml
  plugins.crates = {
    enable = true;
    settings.lsp = {
      enabled = true;
      actions = true;
      completion = true;
      hover = true;
    };
  };
}
