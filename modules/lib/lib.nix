{
  config,
  lib,
  ...
}: {
  config.flake.lib.hmFor = users: module:
    lib.genAttrs users (_: {imports = [module];});

  config.flake.lib.mkEnableTrue = description:
    lib.mkOption {
      type = lib.types.bool;
      default = true;
      inherit description;
    };
}
