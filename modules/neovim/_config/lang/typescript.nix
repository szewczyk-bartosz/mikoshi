{
  config,
  lib,
  pkgs,
  ...
}: let
  inlayHints = {
    parameterNames.enabled = "none";
    parameterTypes.enabled = true;
    propertyDeclarationTypes.enabled = true;
    functionLikeReturnTypes.enabled = false;
    enumMemberValues.enabled = true;
  };
  # run the current file in node (which runs .ts itself from node 23.6), or
  # attach to one started with --inspect
  node = [
    {
      type = "pwa-node";
      request = "launch";
      name = "Launch file";
      program = "\${file}";
      cwd = "\${workspaceFolder}";
    }
    {
      type = "pwa-node";
      request = "attach";
      name = "Attach to process";
      processId = lib.nixvim.mkRaw "require('dap.utils').pick_process";
      cwd = "\${workspaceFolder}";
    }
  ];
in {
  plugins.treesitter.grammarPackages = with config.plugins.treesitter.package.builtGrammars; [
    typescript
    tsx
  ];

  # these servers cover JavaScript too
  lsp.servers = {
    vtsls = {
      enable = true;
      packageFallback = true;
      config.settings = {
        # the project's own typescript from node_modules, when it has one
        vtsls.autoUseWorkspaceTsdk = true;
        typescript.inlayHints = inlayHints;
        javascript.inlayHints = inlayHints;
      };
    };
    # its fixes run on save, before the formatter (see ../lsp.nix)
    eslint = {
      enable = true;
      packageFallback = true;
    };
    tailwindcss = {
      enable = true;
      packageFallback = true;
      # its defaults, plus .direnv: nix-direnv keeps a copy of the project's
      # flake source in there, and tailwind would load every css file twice
      config.settings.tailwindCSS.files.exclude = [
        "**/.git/**"
        "**/node_modules/**"
        "**/.hg/**"
        "**/.svn/**"
        "**/.direnv/**"
      ];
    };
  };

  # closes and renames JSX tags
  plugins.ts-autotag.enable = true;

  # biome when the project is set up for it, prettier otherwise; both come
  # from the project's node_modules first, then PATH
  plugins.conform-nvim.settings = {
    formatters.biome.require_cwd = true;
    formatters_by_ft = let
      web = {
        __unkeyed-1 = "biome";
        __unkeyed-2 = "prettier";
        stop_after_first = true;
      };
    in {
      typescript = web;
      typescriptreact = web;
    };
  };

  # vscode-js-debug for node and vitest; the program runs in the project's node
  plugins.dap = {
    adapters.servers.pwa-node = {
      host = "localhost";
      port = "\${port}";
      executable = {
        command = "js-debug";
        args = ["\${port}"];
      };
    };
    configurations = {
      javascript = node;
      javascriptreact = node;
      typescript = node;
      typescriptreact = node;
    };
  };
  # after the project's own tools on PATH
  extraPackagesAfter = [pkgs.prettier pkgs.vscode-js-debug];

  # vitest from the project's node_modules
  plugins.neotest.adapters.vitest.enable = true;

  autoCmd = [
    {
      event = "FileType";
      pattern = ["typescript" "typescriptreact"];
      callback = lib.nixvim.mkRaw ''
        function()
          vim.opt_local.tabstop = 2
          vim.opt_local.shiftwidth = 2
        end
      '';
    }
  ];
}
