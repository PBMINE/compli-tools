{
  description = "A helper written in Luau";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";

    zune = {
      url = "github:Scythe-Technology/zune";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      zune,
      ...
    }:
    let
      supportedArch = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forSupportedArch =
        function: nixpkgs.lib.genAttrs supportedArch (system: function nixpkgs.legacyPackages.${system});

      mkPackages =
        pkgs:
        let
          zunePkg = pkgs.callPackage ./nix/zune.nix { inherit zune; };
          compliTools = pkgs.callPackage ./nix/compli-tools.nix { inherit zunePkg; };
        in
        {
          zune = zunePkg;
          default = compliTools;
          compli-tools = compliTools;
        };

    in
    {
      packages = forSupportedArch mkPackages;

      formatter = forSupportedArch (pkgs: pkgs.nixfmt-tree);

      devShells = forSupportedArch (
        pkgs:
        let
          inherit (mkPackages pkgs) zune;
        in
        {
          default = pkgs.mkShell {
            packages = [
              zune
              pkgs.stylua
            ];
          };
        }
      );
    };
}
