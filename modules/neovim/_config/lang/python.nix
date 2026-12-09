{
  config,
  lib,
  ...
}: {
  plugins.treesitter = {
    grammarPackages = [config.plugins.treesitter.package.builtGrammars.python];
    indent.disable = ["python"];
  };

  # types
  lsp.servers.basedpyright = {
    enable = true;
    packageFallback = true;
  };

  # lint, fixes, import sorting and formatting (on save, through conform's LSP fallback)
  lsp.servers.ruff = {
    enable = true;
    packageFallback = true;
    # basedpyright's hover is the useful one
    config.on_attach = lib.nixvim.mkRaw ''
      function(client)
        client.server_capabilities.hoverProvider = false
      end
    '';
  };

  # debugpy runs from nixpkgs' python, but the program runs in the project's:
  # $VIRTUAL_ENV, else a .venv or venv in the working directory, else the first
  # python3 on PATH (a devshell's, once direnv has loaded). Without the last
  # step, a devshell without a virtualenv would run it in debugpy's python.
  plugins.dap-python = {
    enable = true;
    resolvePython = ''
      function()
        for _, dir in ipairs({ ".venv", "venv" }) do
          local python = vim.fn.fnamemodify(dir .. "/bin/python", ":p")
          if vim.uv.fs_stat(python) then
            return python
          end
        end
        return vim.fn.exepath("python3")
      end
    '';
  };

  # runs pytest with the project's python too ($VIRTUAL_ENV, a virtualenv in
  # the project, else python on PATH)
  plugins.neotest.adapters.python = {
    enable = true;
    settings.runner = "pytest";
  };
}
