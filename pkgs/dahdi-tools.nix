{
  lib,
  stdenv,
  fetchgit,
  dahdi-linux,
  perl,
  autoreconfHook,
  pkg-config,
  newt,
  asciidoc,
  makeWrapper,
  ...
}:
stdenv.mkDerivation (finalAttrs: {
  pname = "dahdi-tools";
  version = "3.1.0-unstable-2025-09-30";

  src = fetchgit {
    url = "https://gitea.osmocom.org/retronetworking/dahdi-tools.git";
    rev = "4c990138c0de2f05dfc6db3cae95311122173747";
    hash = "sha256-xm7/WLPzzY4GTyxwIcnCA8K/1akeLz8eKp7eUpFapBM=";
  };

  nativeBuildInputs = [autoreconfHook pkg-config newt asciidoc makeWrapper];
  buildInputs = [perl];

  configureFlags = [
    "--with-dahdi=${dahdi-linux.dev}"
  ];
  buildFlags = [
    "all"
    "doc"
    "DESTDIR=$(out)"
  ];

  postPatch = ''
    echo "${finalAttrs.version}" > .version
  '';

  enableParallelBuilding = true;

  meta = {
    maintainers = with lib.maintainers; [vifino];
    license = with lib.licenses; OR [gpl2 lgpl2];
    platforms = lib.platforms.linux;
    homepage = "https://github.com/asterisk/dahdi-tools";
    description = "Osmocom fork of DAHDI tools (with some fixes)";
  };
})
