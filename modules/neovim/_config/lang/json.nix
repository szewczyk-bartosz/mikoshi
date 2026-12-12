{
  config,
  lib,
  ...
}: {
  plugins.treesitter.grammarPackages = [config.plugins.treesitter.package.builtGrammars.json];

  # schemas for package.json, tsconfig.json and the rest of SchemaStore
  lsp.servers.jsonls = {
    enable = true;
    packageFallback = true;
  };
  plugins.schemastore = {
    enable = true;
    json.enable = true;
    yaml.enable = true;
  };

  plugins.conform-nvim.settings.formatters_by_ft.json = ["prettier"];

  autoCmd = [
    {
      event = "FileType";
      pattern = ["json" "jsonc"];
      callback = lib.nixvim.mkRaw ''
        function()
          vim.opt_local.tabstop = 2
          vim.opt_local.shiftwidth = 2
        end
      '';
    }
  ];
}
