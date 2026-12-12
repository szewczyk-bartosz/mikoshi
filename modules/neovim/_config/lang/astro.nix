{
  config,
  lib,
  pkgs,
  ...
}: {
  # astro files embed typescript, tsx and css
  plugins.treesitter.grammarPackages = with config.plugins.treesitter.package.builtGrammars; [
    astro
    typescript
    tsx
    css
  ];

  lsp.servers.astro = {
    enable = true;
    packageFallback = true;
    # astro-ls needs typescript.tsdk: the project's own typescript, else nixpkgs'.
    # typescript 7 no longer ships the tsserverlibrary.js astro-ls loads, so a
    # project on 7 also falls back, and the fallback is typescript_5
    config.before_init = lib.nixvim.mkRaw ''
      function(_, config)
        local tsdk = require("lspconfig.util").get_typescript_server_path(config.root_dir)
        if not vim.uv.fs_stat(tsdk .. "/tsserverlibrary.js") then
          tsdk = "${pkgs.typescript_5}/lib/node_modules/typescript/lib"
        end
        config.init_options.typescript.tsdk = tsdk
      end
    '';
    config.settings.typescript.inlayHints = {
      parameterNames.enabled = "literals";
      parameterTypes.enabled = true;
      propertyDeclarationTypes.enabled = true;
      functionLikeReturnTypes.enabled = true;
      enumMemberValues.enabled = true;
    };
  };

  # needs prettier-plugin-astro, which comes from the project
  plugins.conform-nvim.settings.formatters_by_ft.astro = ["prettier"];

  autoCmd = [
    {
      event = "FileType";
      pattern = "astro";
      callback = lib.nixvim.mkRaw ''
        function()
          vim.opt_local.tabstop = 2
          vim.opt_local.shiftwidth = 2
        end
      '';
    }
  ];
}
