{
  lib,
  clangStdenv,
  # The `raddebugger` flake input, pinned to the latest alpha release commit in flake.nix.
  src,
  pkg-config,
  freetype,
  libx11,
  libxext,
  libxfixes,
  libxrandr,
  libGL,
  makeDesktopItem,
  copyDesktopItems,
  makeWrapper,
  zenity,
}:
clangStdenv.mkDerivation {
  pname = "raddebugger";
  version = "0.9.29-unstable-${src.shortRev}";

  inherit src;

  nativeBuildInputs = [
    pkg-config
    copyDesktopItems
    makeWrapper
  ];

  buildInputs = [
    freetype
    libx11
    libxext
    libxfixes
    libxrandr
    libGL
  ];

  # build.sh owns its flags, and -D_FORTIFY_SOURCE trips on its many TUs.
  hardeningDisable = [ "fortify" ];

  # The fetched src has no .git, and this commit's build.sh calls git
  # unconditionally: stamp the hashes git would have given it.
  postPatch = ''
    patchShebangs build.sh
    substituteInPlace build.sh \
      --replace-fail 'git_hash=$(git describe --always --dirty)' 'git_hash=${src.shortRev}' \
      --replace-fail 'git_hash_full=$(git rev-parse HEAD)' 'git_hash_full=${src.rev}'
  '';

  buildPhase = ''
    runHook preBuild
    ./build.sh release raddbg radbin radlink
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 -t $out/bin build/raddbg build/radbin build/radlink
    install -Dm644 data/logo.png $out/share/icons/hicolor/256x256/apps/raddbg.png
    wrapProgram $out/bin/raddbg --prefix PATH : ${lib.makeBinPath [ zenity ]}
    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "raddbg";
      desktopName = "RAD Debugger";
      exec = "raddbg";
      icon = "raddbg";
      categories = [
        "Development"
        "Debugger"
      ];
    })
  ];

  meta = {
    description = "Native, user-mode, multi-process, graphical debugger (with radbin and radlink)";
    homepage = "https://github.com/EpicGamesExt/raddebugger";
    license = lib.licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "raddbg";
  };
}
