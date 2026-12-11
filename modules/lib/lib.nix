{
  config,
  lib,
  ...
}: {
  options.flake.lib = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.raw;
    default = {};
    description = "Helper functions shared between mikoshi modules.";
  };
  config.flake.lib.hmFor = users: module:
    lib.genAttrs users (_: {imports = [module];});

  config.flake.lib.mkEnableTrue = description:
    lib.mkOption {
      type = lib.types.bool;
      default = true;
      inherit description;
    };
}
