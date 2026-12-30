{self, ...}: {
  flake.nixosModules.main = {
    lib,
    pkgs,
    inputs,
    ...
  }: let
    enabled = names: lib.genAttrs names (_: {enable = true;});
    df = lib.mkDefault;
    fmod = names: map (x: self.nixosModules.${x}) names;
  in {
    imports =
      fmod ["portals" "system" "networking" "binarycache"]
      ++ [inputs.mango.nixosModules.mango inputs.chaotic.nixosModules.default];
    documentation = {
      enable = false;
      man.cache.enable = false;
    };
    virtualisation.libvirtd = {
      enable = false;
      onBoot = "ignore";
      onShutdown = "shutdown";
    };
    boot = {
      tmp.cleanOnBoot = true;
      consoleLogLevel = 3;
      plymouth.enable = false;
      kernelPackages = pkgs.linuxPackages_cachyos-bore;
      loader.timeout = 1;
      kernel.sysctl = {
        "vm.swappiness" = df 150;
        "vm.watermark_boost_factor" = df 0;
        "vm.watermark_scale_factor" = df 125;
        "vm.page-cluster" = df 0;
      };
    };
    zramSwap = {
      enable = true;
      algorithm = "zstd";
      priority = df 100;
      memoryPercent = df 50;
    };
    programs = enabled ["dconf" "xwayland"];
    services =
      enabled ["flatpak" "libinput" "fstrim"]
      // {
        logind.settings.Login.KillUserProcesses = true;
        fwupd.enable = false;
        xserver.wacom.enable = true;
        earlyoom = {
          enable = df true;
          freeMemThreshold = df 5;
          freeSwapThreshold = df 10;
          enableNotifications = df true;
        };
      };
    systemd = {
      services = {
        NetworkManager-wait-online.enable = false;
        nix-daemon.enable = df true;
      };
    };
    system.autoUpgrade.runGarbageCollection = true;
    hardware = {
      enableAllFirmware = false;
      enableRedistributableFirmware = true;
    };
    powerManagement.cpuFreqGovernor = "performance";
    time.timeZone = "Europe/London";
    nix = {
      settings = {
        experimental-features = ["nix-command" "flakes"];
        auto-optimise-store = true;
        max-jobs = "auto";
        cores = 0;
        require-sigs = true;
      };
      optimise.automatic = true;
    };
    nixpkgs = {
      overlays = [
        inputs.nur.overlays.default
        inputs.nix-packages.overlays.default
        (_final: prev: {
          linuxPackages_cachyos-bore =
            prev.linuxPackages_cachyos-bore.extend
            (_kfinal: kprev: {
              xone = kprev.xone.overrideAttrs (old: {
                postPatch =
                  (old.postPatch or "")
                  + ''
                    substituteInPlace driver/headset.c \
                      --replace-fail \
                      'snd_card_free_on_error(&client->dev, gip_headset_init_pcm(headset))' \
                      'gip_headset_init_pcm(headset)'
                  '';
              });
            });
        })
      ];
      config.allowUnfree = true;
    };
    security = {
      pam.services.swaylock = {};
      polkit.enable = true;
    };
  };
}
