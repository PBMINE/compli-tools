{
  description = "A helper written in luaU";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";

    zune = {
      url = "github:Scythe-Technology/zune";
      flake = false;
    };
  };

  outputs = inputs: {
    packages = builtins.mapAttrs (system: pkgs: {
      hello = pkgs.hello;

      default = inputs.self.packages.${system}.hello;
    }) inputs.nixpkgs.legacyPackages;
  };
}
