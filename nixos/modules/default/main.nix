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
      fmod ["portals" "system" "networking" "binarycache" "virtualisation"]
      ++ [inputs.chaotic.nixosModules.default];
    documentation.enable = false;
    virtual.enable = false;
    time.timeZone = "Europe/London";
    powerManagement.cpuFreqGovernor = "performance";
    programs = enabled ["dconf" "xwayland"];
    security = {
      pam.services.swaylock = {};
      polkit.enable = true;
    };
    boot = {
      loader.timeout = 1;
      consoleLogLevel = 3;
      tmp.cleanOnBoot = true;
      plymouth.enable = false;
      kernelPackages = pkgs.linuxPackages_cachyos-bore;
      kernel.sysctl = {
        "vm.swappiness" = df 150;
        "vm.watermark_boost_factor" = df 0;
        "vm.watermark_scale_factor" = df 125;
        "vm.page-cluster" = df 0;
      };
    };
    zramSwap = {
      enable = true;
      priority = df 100;
      algorithm = "zstd";
      memoryPercent = df 50;
    };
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
        nix-daemon.enable = df true;
        NetworkManager-wait-online.enable = false;
      };
    };
    hardware = {
      enableAllFirmware = false;
      enableRedistributableFirmware = true;
    };

    system.autoUpgrade.runGarbageCollection = true;
    nix = {
      optimise.automatic = true;
      settings = {
        cores = 0;
        max-jobs = "auto";
        require-sigs = true;
        auto-optimise-store = true;
        experimental-features = ["nix-command" "flakes"];
      };
    };
    nixpkgs = {
      config.allowUnfree = true;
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
    };
  };
}
