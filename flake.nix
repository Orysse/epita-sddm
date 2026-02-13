{
  description = "EPITA SDDM Themes Collection";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      mkTheme =
        { name, src }:
        pkgs.stdenv.mkDerivation {
          pname = "sddm-${name}";
          version = "1.0.0";

          inherit src;

          installPhase = ''
            mkdir -p $out/share/sddm/themes/${name}
            cp -r $src/* $out/share/sddm/themes/${name}/
          '';

          meta = {
            description = "SDDM theme: ${name}";
            license = pkgs.lib.licenses.gpl3;
          };
        };

      themes = {
        epita-acu-2023 = mkTheme {
          name = "epita-acu-2023";
          src = ./epita-acu-2023;
        };

        epita-acu-2024 = mkTheme {
          name = "epita-acu-2024";
          src = ./epita-acu-2024;
        };

        epita-acu-2025 = mkTheme {
          name = "epita-acu-2025";
          src = ./epita-acu-2025;
        };

        epita-acu-2026 = mkTheme {
          name = "epita-acu-2026";
          src = ./epita-acu-2026;
        };

        epita-simplyblack = mkTheme {
          name = "epita-simplyblack";
          src = ./epita-simplyblack;
        };
      };

      allThemes = pkgs.symlinkJoin {
        name = "sddm-epita-themes";
        paths = builtins.attrValues themes;
      };

    in
    {
      packages.${system} = themes // {
        default = allThemes;
        all = allThemes;
      };

      nixosModules.default =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          options.services.displayManager.sddm.epitaThemes = {
            enable = lib.mkEnableOption "EPITA SDDM themes";

            theme = lib.mkOption {
              type = lib.types.enum [
                "epita-acu-2023"
                "epita-acu-2024"
                "epita-acu-2025"
                "epita-acu-2026"
                "epita-simplyblack"
              ];
              default = "epita-acu-2026";
              description = "Which EPITA theme to use";
            };
          };

          config = lib.mkIf config.services.displayManager.sddm.epitaThemes.enable {
            services.displayManager.sddm = {
              enable = true;
              theme = config.services.displayManager.sddm.epitaThemes.theme;
              package = pkgs.kdePackages.sddm;
            };

            environment.systemPackages = [ allThemes ];
          };
        };
    };
}
