{moduleWithSystem, ...}: {
  flake.nixosModules.wayshowkeys = moduleWithSystem ({self', ...}: {
    programs.wayshowkeys = {
      enable = true;
      package = self'.packages.wayshowkeys;
    };
  });
  perSystem = {inputs', ...}: {
    packages = {
      wayshowkeys = inputs'.wayshowkeys.packages.default;
    };
  };
}
