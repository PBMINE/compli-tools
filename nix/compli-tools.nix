{
  stdenv,
  lib,
  zunePkg,
}:
stdenv.mkDerivation {
  pname = "compli-tools";
  version = "0.1.0";

  dontStrip = true;

  src = lib.cleanSourceWith {
    src = ../.;
    filter =
      path: type:
      let
        rel = lib.removePrefix (toString ../.) (toString path);
      in
      !(lib.any (p: lib.hasPrefix p rel) [
        "/.git"
        "/.zune"
        "/nix"
        "/result"
      ]);
  };

  nativeBuildInputs = [
    zunePkg
  ];

  buildPhase = ''
    runHook preBuild

    export HOME="$(mktemp -d)"

    zune package build --yes --offline --out out

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 out/cmpt "$out/bin/cmpt"

    runHook postInstall
  '';
}
