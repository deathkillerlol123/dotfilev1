{...}: {
  flake.nixosModules.mangobar = {pkgs, ...}: {
    environment.systemPackages = [
      (
        pkgs.callPackage
        (
          {
            lib,
            stdenv,
            fetchFromGitHub,
            meson,
            ninja,
            pkg-config,
            basu,
            nix-update-script,
            wayland,
            fcft,
            pixman,
            cairo,
            pango,
            libpulseaudio,
            systemd,
            gdk-pixbuf,
            libxkbcommon,
            cjson,
            wayland-scanner,
            wayland-protocols,
          }:
            stdenv.mkDerivation (finalAttrs: {
              pname = "mangobar";
              version = "0.2.3";
              __structuredAttrs = true;
              strictDeps = true;

              src = fetchFromGitHub {
                owner = "mangowm";
                repo = "mangobar";
                tag = finalAttrs.version;
                hash = "sha256-x+LD/qS6nLwd1wwfgw14hDPu0AjaopVsaLjS4KSolzg=";
              };

              nativeBuildInputs = [
                meson
                ninja
                pkg-config
                wayland-scanner
              ];

              buildInputs = [
                basu
                wayland
                fcft
                pixman
                cairo
                pango
                libpulseaudio
                systemd
                gdk-pixbuf
                libxkbcommon
                cjson
                wayland-protocols
              ];

              passthru.updateScript = nix-update-script {};

              meta = {
                description = "A simple bar for mango";
                homepage = "https://github.com/mangowm/mangobar";
                changelog = "https://github.com/mangowm/mangobar/releases/tag/${finalAttrs.version}";
                license = lib.licenses.gpl3Only;
                maintainers = [];
                mainProgram = "mangobar";
                platforms = lib.platforms.all;
              };
            })
        )
        {}
      )
    ];
  };
}
