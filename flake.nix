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
          zuneDeps = pkgs.callPackage ./zune-deps.nix { };

          zunePkg = pkgs.stdenv.mkDerivation {
            pname = "zune";
            version = "0.6.2";

            src = zune;

            nativeBuildInputs = [
              pkgs.zig_0_17
            ];

            postPatch = ''
              substituteInPlace build.zig \
                --replace-fail \
                  'b.run(&.{ "git", "rev-parse", "HEAD" })' \
                  '"${zune.rev}"'
            '';

            zigBuildFlags = [
              "--system"
              "${zuneDeps}"
            ];

            zigCheckFlags = [
              "--system"
              "${zuneDeps}"
            ];
          };

          compliTools = pkgs.stdenv.mkDerivation {
            pname = "compli-tools";
            version = "0.1.0";

            dontStrip = true;

            src = ./src;

            nativeBuildInputs = [
              zunePkg
            ];

            buildPhase = ''
                runHook preBuild

                export HOME="$(mktemp -d)"

                echo "=== Zune info ==="
                zune info

                echo "=== Source directory ==="
                pwd
                ls -la
                stat main.luau

                echo "=== Testing Zune statFile ==="

                cat > nix-stat-test.luau <<'EOF'
              local cwd = zune.io.cwd()
              local st = cwd:statFile("main.luau", {
                  follow_symlinks = true,
              })

              print("Kind:", st.kind)
              print("Size:", st.size)
              EOF

                zune run nix-stat-test.luau

                echo "=== Testing bundler ==="
                zune bundle --verbose main.luau --out=cmpt

                runHook postBuild
            '';

            installPhase = ''
              runHook preInstall

              install -Dm755 cmpt "$out/bin/cmpt"

              runHook postInstall
            '';
          };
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
