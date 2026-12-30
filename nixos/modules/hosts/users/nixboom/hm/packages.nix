{...}: {
  flake.homeModules.nbpackages = {
    inputs,
    pkgs,
    ...
  }: {
    imports = [inputs.nix-flatpak.homeManagerModules.nix-flatpak];
    home = {
      packages = with pkgs; [
        cwal
        awww
        bzmenu
        pwmenu
        cliphist
        wl-clipboard
        grim
        slurp
        swappy
        nix-init
        mcat
      ];
    };
    programs.fuzzel.enable = true;
    services.flatpak = {
      update.onActivation = true;
      packages = ["org.vinegarhq.Sober"];
    };
  };
}
