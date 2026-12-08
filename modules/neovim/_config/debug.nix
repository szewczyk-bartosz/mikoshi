{lib, ...}: let
  lua = mode: key: code: desc: {
    inherit mode key;
    action = lib.nixvim.mkRaw "function() ${code} end";
    options.desc = desc;
  };
  sign = text: texthl: {inherit text texthl;};
in {
  # adapters and launch configurations are in lang/*.nix
  plugins.dap = {
    enable = true;
    # coloured in ./colourscheme.nix
    signs = {
      dapBreakpoint = sign " " "DapBreakpoint";
      dapBreakpointCondition = sign " " "DapBreakpointCondition";
      dapBreakpointRejected = sign " " "DapBreakpointRejected";
      dapLogPoint = sign ".>" "DapLogPoint";
      dapStopped =
        sign "󰁕 " "DapStopped"
        // {
          linehl = "DapStoppedLine";
          numhl = "DapStoppedLine";
        };
    };
  };

  # opens when a session starts and closes when it ends
  plugins.dap-view = {
    enable = true;
    settings.auto_toggle = true;
  };

  keymaps = [
    (lua "n" "<leader>db" "require('dap').toggle_breakpoint()" "Toggle breakpoint")
    (lua "n" "<leader>dB" "require('dap').set_breakpoint(vim.fn.input('Breakpoint condition: '))" "Conditional breakpoint")
    (lua "n" "<leader>dc" "require('dap').continue()" "Run / continue")
    (lua "n" "<leader>dC" "require('dap').run_to_cursor()" "Run to cursor")
    (lua "n" "<leader>di" "require('dap').step_into()" "Step into")
    (lua "n" "<leader>dO" "require('dap').step_over()" "Step over")
    (lua "n" "<leader>do" "require('dap').step_out()" "Step out")
    (lua "n" "<leader>dt" "require('dap').terminate()" "Terminate")
    (lua ["n" "x"] "<leader>de" "require('dap.ui.widgets').hover()" "Evaluate expression")
    # lang/rust.nix points this at :RustLsp debuggables in Rust buffers
    (lua "n" "<leader>dr" "require('dap').repl.toggle()" "REPL")
    (lua "n" "<leader>dl" "require('dap').run_last()" "Run last")
    (lua "n" "<leader>du" "require('dap-view').toggle()" "Toggle debugger view")
  ];
}
