{lib, ...}: let
  inherit (lib.nixvim) mkRaw;
  lua = mode: key: code: desc: {
    inherit mode key;
    action = mkRaw "function() ${code} end";
    options.desc = desc;
  };
  toggle = var: name: ''
    ${var} = not ${var}
    vim.notify("Format on save " .. (${var} and "off" or "on") .. " ${name}")
  '';
in {
  # upstream default server configs; servers are switched on in lang/*.nix
  plugins.lspconfig.enable = true;

  # loads each project's .envrc, so servers and formatters from its devshell
  # come first on PATH (nixvim's own copies are added after it)
  plugins.direnv.enable = true;
  # direnv loads after servers for the first file have started, so restart
  # them whenever it changes PATH
  autoCmd = [
    {
      event = "User";
      pattern = "DirenvLoaded";
      callback = mkRaw ''
        function()
          if vim.env.PATH ~= vim.g.direnv_last_path then
            vim.g.direnv_last_path = vim.env.PATH
            if #vim.lsp.get_clients() > 0 then
              vim.cmd("lsp restart")
            end
          end
        end
      '';
    }
    # a starting server's progress (rust-analyzer indexing, ...) in one
    # notification that updates in place
    {
      event = "LspProgress";
      callback = mkRaw ''
        function(args)
          local spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }
          vim.notify(vim.lsp.status(), vim.log.levels.INFO, {
            id = "lsp_progress",
            title = "LSP",
            opts = function(notif)
              notif.icon = args.data.params.value.kind == "end" and " "
                or spinner[math.floor(vim.uv.hrtime() / (1e6 * 80)) % #spinner + 1]
            end,
          })
        end
      '';
    }
    # neovim turns inlay hints off for a buffer when its last server detaches
    # (as on a restart), and a new server doesn't turn them back on
    {
      event = "LspAttach";
      callback = mkRaw ''
        function(args)
          vim.lsp.inlay_hint.enable(vim.lsp.inlay_hint.is_enabled(), { bufnr = args.buf })
        end
      '';
    }
  ];

  extraConfigLua = ''
    vim.lsp.inlay_hint.enable(true)
    -- rust-analyzer's Run / Debug above main and tests, and the like
    vim.lsp.codelens.enable(true)
    vim.g.direnv_last_path = vim.env.PATH
  '';

  plugins.conform-nvim = {
    enable = true;
    settings = {
      # servers format anything without a formatter of its own
      default_format_opts.lsp_format = "fallback";
      format_on_save = mkRaw ''
        function(buf)
          if vim.g.disable_autoformat or vim.b[buf].disable_autoformat then
            return
          end
          -- eslint's fixes go in before the formatter runs
          if #vim.lsp.get_clients({ bufnr = buf, name = "eslint" }) > 0 then
            vim.api.nvim_buf_call(buf, function() vim.cmd("LspEslintFixAll") end)
          end
          -- for these, prettier only runs on save in projects that use it (a
          -- config, or prettier in node_modules); <leader>cf uses it anywhere.
          -- JS/TS/JSX/TSX/Astro always format on save
          local prettier_ft = { markdown = true, yaml = true, json = true, html = true, css = true }
          local conform = require("conform")
          local prettier = prettier_ft[vim.bo[buf].filetype] and vim.iter(conform.list_formatters_to_run(buf)):any(function(f)
            return f.name == "prettier"
          end)
          if prettier and not vim.fs.root(buf, function(name, path)
            if name:match("^%.prettierrc") or name:match("^prettier%.config%.") then
              return true
            elseif name == "node_modules" then
              return vim.uv.fs_stat(path .. "/node_modules/.bin/prettier") ~= nil
            elseif name == "package.json" then
              local ok, pkg = pcall(vim.json.decode, table.concat(vim.fn.readfile(path .. "/package.json"), "\n"))
              return ok and type(pkg) == "table" and pkg.prettier ~= nil
            end
            return false
          end) then
            return
          end
          return { timeout_ms = 3000 }
        end
      '';
    };
  };

  plugins.lint.enable = true;

  diagnostic.settings.virtual_text = true;

  # everything else uses neovim's own LSP keys (K, grn, gra, grr, gri, grt, gO, ]d, [d)
  lsp.keymaps = [
    {
      key = "gd";
      lspBufAction = "definition";
      options.desc = "Go to definition";
    }
  ];

  keymaps = [
    (lua "n" "<leader>cd" "vim.diagnostic.open_float()" "Line diagnostics")
    (lua ["n" "x"] "<leader>cf" "require('conform').format()" "Format")
    (lua "n" "<leader>uf" (toggle "vim.g.disable_autoformat" "everywhere") "Toggle format on save")
    (lua "n" "<leader>uF" (toggle "vim.b.disable_autoformat" "for this buffer") "Toggle format on save (buffer)")
    (lua ["n" "x"] "<leader>cc" "vim.lsp.codelens.run()" "Run code lens")
    (lua "n" "<leader>cC" "vim.lsp.codelens.enable(true, { bufnr = 0 })" "Refresh code lens")
    (lua "n" "<leader>uh""vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())" "Toggle inlay hints")
  ];
}
