{...}: {
  flake.nixosModules.binarycache = {
    lib,
    inputs,
    ...
  }: {
    imports = [inputs.ncro.nixosModules.default];
    services.ncro = {
      enable = true;
      settings = {
        upstreams = [
          {
            url = "https://cache.nixos.org";
            public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
          }
          {
            url = "https://nix-community.cachix.org";
            public_key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
          }
          {
            url = "https://hyprland.cachix.org";
            public_key = "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=";
          }
        ];
      };
    };
    nix.settings.substituters = lib.mkForce ["http://localhost:8080"];
  };
}
