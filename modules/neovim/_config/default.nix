{lib, ...}: {
  imports = [
    ./core.nix
    ./ui.nix
    ./completion.nix
    ./git.nix
    ./lsp.nix
    ./lang/nix.nix
  ];

  # host values the NixOS aspect fills in; the standalone package keeps the defaults
  options.mikoshi = {
    hostName = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "nixosConfigurations entry nixd reads options from. null uses the machine's hostname at runtime.";
    };
    nixdFlake = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Flake nixd reads options from. null uses the flake in the directory nvim was opened in.";
    };
  };
}
