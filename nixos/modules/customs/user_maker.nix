{
  inputs,
  self,
  ...
}: {
  flake.nixosModules.main-user = {
    lib,
    config,
    pkgs,
    ...
  }: let
    cfg = config.main-user.users;
    enabledUsers = lib.filterAttrs (_: u: u.enable) cfg;
    shells = lib.unique (map (u: u.shell) (lib.attrValues enabledUsers));
  in {
    imports = [inputs.home-manager.nixosModules.home-manager];
    options.main-user.users = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule ({...}: {
        options = {
          enable = lib.mkEnableOption "enable user";
          shell = lib.mkOption {
            default = "fish";
            description = "shell type for the user";
          };
          groups = lib.mkOption {
            default = ["wheel"];
            description = "Groups that the user is in";
          };
        };
      }));
    };
    config = {
      users.users =
        lib.mapAttrs (_name: u: {
          isNormalUser = true;
          shell = pkgs.${u.shell};
          extraGroups = u.groups;
        })
        enabledUsers;
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = {inherit inputs self;};
        users =
          lib.mapAttrs (name: _: {
            programs.home-manager.enable = true;
            home = {
              enableNixpkgsReleaseCheck = false;
              username = name;
              homeDirectory = "/home/${name}";
              stateVersion = "25.11";
            };
            imports = [self.homeModules.${name}];
          })
          enabledUsers;
      };
      system.stateVersion = "25.11";
      security.sudo.extraRules =
        lib.mapAttrsToList (name: _: {
          users = [name];
          commands = [
            {
              command = "ALL";
              options = ["NOPASSWD"];
            }
          ];
        })
        enabledUsers;
      programs = lib.mkMerge [
        {
          nh = {
            enable = true;
            clean = {
              enable = true;
              extraArgs = "--keep 3";
            };
          };
          nix-ld.enable = true;
        }
        (lib.genAttrs shells (_: {enable = true;}))
      ];
    };
  };
}
