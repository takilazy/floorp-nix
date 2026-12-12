
{
  description = "Floorp browser for NixOS and Nix";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      overlays.default = final: prev: {
        floorp-bin-unwrapped =
          final.callPackage ./package.nix {};

        floorp-bin =
          final.wrapFirefox final.floorp-bin-unwrapped {
            pname = "floorp-bin";
          };
      };

      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [ self.overlays.default ];
          };
        in
        {
          inherit (pkgs) floorp-bin floorp-bin-unwrapped;
          default = pkgs.floorp-bin;
        }
      );

      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/floorp";
        };
      });

      checks = forAllSystems (system: {
        build = self.packages.${system}.default;
      });

      formatter = forAllSystems (system:
        nixpkgs.legacyPackages.${system}.nixfmt
      );
    };
}
