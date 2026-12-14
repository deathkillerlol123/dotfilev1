{...}: {
  flake.nixosModules.omnisearch = {inputs, ...}: {
    imports = [inputs.omnisearch.nixosModules.default];
    services.omnisearch.enable = true;
  };
}
