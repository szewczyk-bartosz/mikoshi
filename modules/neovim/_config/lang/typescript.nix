{
  config,
  pkgs,
  ...
}: let
  inlayHints = {
    parameterNames.enabled = "literals";
    parameterTypes.enabled = true;
    propertyDeclarationTypes.enabled = true;
    functionLikeReturnTypes.enabled = true;
    enumMemberValues.enabled = true;
  };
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
  extraPackagesAfter = [pkgs.prettier];
}
