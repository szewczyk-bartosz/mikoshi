{
  config,
  lib,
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

  # rust-analyzer's grouped code actions, in Rust buffers only
  autoCmd = [
    {
      event = "FileType";
      pattern = "rust";
      callback = lib.nixvim.mkRaw ''
        function(args)
          vim.keymap.set("n", "<leader>cR", function() vim.cmd.RustLsp("codeAction") end,
            { buffer = args.buf, desc = "Code action (Rust)" })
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
