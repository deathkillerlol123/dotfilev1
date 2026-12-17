{moduleWithSystem, ...}: {
  flake.nixosModules.wayshowkey = moduleWithSystem ({self', ...}: {
    programs.wayshowkeys = {
      enable = true;
      package = self'.packages.wayshowkey;
    };
  });
  perSystem = {inputs', ...}: {
    packages = {
      wayshowkey = inputs'.wayshowkey.packages.default;
    };
  };
}
