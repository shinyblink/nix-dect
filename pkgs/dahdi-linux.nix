{
  lib,
  stdenv,
  stdenvNoCC,
  fetchgit,
  kernel,
  perl,
  ...
}: let
  dahdi-firmware = stdenvNoCC.mkDerivation {
    pname = "dahdi-firmware";
    version = "unstable-2015-03-27";

    dontUnpack = true;
    dontFixup = true;

    srcs =
      lib.mapAttrsToList (fw: sha256:
        builtins.fetchurl {
          url = "https://downloads.digium.com/pub/telephony/firmware/releases/${fw}.tar.gz";
          inherit sha256;
        })
      {
        dahdi-fw-a4a-a0017 = "1baraFHkMa/P7C7MOdlfqI/jk5/9suPU8opDyr8w6Vs=";
        dahdi-fw-a4b-d001e = "4Dmvi+w2QHt04d2evdSboHdGntp51OYJNyHtKDbUU28=";
        dahdi-fw-a8a-1d0017 = "UGT5h3uK7Jmxn9V5iCFv4anAt8B4U907MrWlWre0GOY=";
        dahdi-fw-a8b-1f001e = "CaiZJ4YwngJapgtACix9ISJqybtvG2b1YqXn6dyJKwM=";
        "dahdi-fw-hx8-2.06" = "RJqz/QPVXYCOmZ77dnfNBN4gK5LJ/LA5U5p+SKOagPU=";
        "dahdi-fw-oct6114-032-1.05.01" = "egBgcyAtZ+RfHV/x6cboZj5gVs753ExauuhqEBjbNJw=";
        "dahdi-fw-oct6114-064-1.05.01" = "VrrB8gJMduz5tvQJku7qKaH77mdrsqN6BYF5us+7HJE=";
        "dahdi-fw-oct6114-128-1.05.01" = "4RRnSdIFxBYDubdoUsP4EE2sIz0AJdcA2yRQTRDJl3U=";
        "dahdi-fw-oct6114-256-1.05.01" = "X+UDaidmzw6KlosMWLcAUH2G4c3pKWykNxcMxiapx5w=";
        "dahdi-fw-tc400m-MR6.12" = "Ed2NAJgJ5B/Jo6NnZvWf9z0pB17t5bhyQzHZpuUll3Q=";
        dahdi-fw-te133-7a001e = "URwZZilaIN9nO7h68wJF8K0WXv1sy5K02O1TXKf1rGU=";
        dahdi-fw-te134-780017 = "mffEEL9H0qWuaH1xflFEjOW1KsqQKDC/Ob/+aDFQ+i0=";
        dahdi-fw-te435-13001e = "yPVdV8wL8zLo2Wzfn/bdDjIvM1geHvwkwrmg4MXrfuQ=";
        dahdi-fw-te436-10017 = "CYD0qNGRxocqon2XF1gEbw54J6wWFUnyzBsO6rCukzM=";
        "dahdi-fw-te820-1.76" = "W4I+JYKOLBxlSIhq1Aiy4x28jNFxcMUlknktnHVKGZw=";
        "dahdi-fw-vpmoct032-1.12.0" = "axmc+DbxUPnLNfdj8PUC+1LPonJKRJtQBCnHRpc5BK0=";
      };

    installPhase = ''
      runHook preInstall

      mkdir $out
      for fw in $srcs; do
        install -Dm644 "$fw" "$out/$(stripHash "$fw")"
      done

      runHook postInstall
    '';

    meta = {
      maintainers = with lib.maintainers; [vifino];
      license = with lib.licenses; OR [gpl2 lgpl2];
      platforms = lib.platforms.linux;
      homepage = "https://gitea.osmocom.org/retronetworking/dahdi-linux";
      description = "Osmocom fork of DAHDI code (with icE1usb support and many fixes)";
      sourceProvenance = lib.sourceTypes.binaryNativeCode;
    };
  };
in
  stdenv.mkDerivation (finalAttrs: {
    pname = "dahdi-linux";
    version = "unstable-2026-09-27-${kernel.version}";

    src = fetchgit {
      url = "https://gitea.osmocom.org/retronetworking/dahdi-linux.git";
      rev = "fbaeec678f8738d5f860ebbcc07206bf444b3a36";
      hash = "sha256-m/VbVkPhk3c5Kg9PqD8ue+Jt5wNiZVFyDGQsTkCtDh8=";
    };

    nativeBuildInputs = kernel.moduleBuildDependencies ++ [perl];
    buildInputs = [perl];

    makeFlags = [
      "DESTDIR=$(out)"
      "KVERS=${kernel.modDirVersion}"
      "KSRC=${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"

      # fwloader-vpmadt032 build fails.
      "FWLOADERS="
    ];

    postUnpack = ''
      ln -s ${dahdi-firmware}/* "$sourceRoot/drivers/dahdi/firmware"
    '';

    postInstall = ''
      mv $out/usr/{include,share} "$out/"
      mv $out/usr/lib/* "$out/lib/"
      rm -rf "$out/usr"

      moveToOutput "include/dahdi" "$dev"
    '';

    outputs = ["out" "dev"];
    enableParallelBuilding = true;

    meta = {
      maintainers = with lib.maintainers; [vifino];
      license = with lib.licenses; OR [gpl2 lgpl2];
      platforms = lib.platforms.linux;
      homepage = "https://gitea.osmocom.org/retronetworking/dahdi-linux";
      description = "Osmocom fork of DAHDI code (with icE1usb support and many fixes)";
    };
  })
