{
  stdenv,
  zig_0_17,
  callPackage,
  zune,
}:
let
  zuneDeps = callPackage ./zune-deps.nix { };
in
stdenv.mkDerivation {
  pname = "zune";
  version = "0.6.2";

  src = zune;

  nativeBuildInputs = [
    zig_0_17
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
}
