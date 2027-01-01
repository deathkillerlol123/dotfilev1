{...}: {
  flake.nixosModules.virtualisation = {
    config,
    lib,
    ...
  }: {
    options.virtual.enable = lib.mkEnableOption "virtualisation";
    config = {
      programs.virt-manager.enable = config.virtual.enable;
      virtualisation.libvirtd = {
        enable = config.virtual.enable;
        onBoot = "ignore";
        onShutdown = "shutdown";
      };
    };
  };
}
