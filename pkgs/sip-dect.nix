# To those who have the displeasure of reading this:
# We purposefully mix i686-linux stdenv and native (x86) stdenv.
# It would work in just a i686-linux stdenv, but then we'd need to compile everything,
# including pandoc and ghc...
{
  lib,
  requireFile,
  autoPatchelfHook,
  unzip,
  rpmextract,
  pkgsi686Linux,
}:
pkgsi686Linux.stdenv.mkDerivation rec {
  pname = "omm";
  version = "9.2-HF04JK24";

  src = let name = "SIP-DECT-${version}.bin"; requireFile {
    inherit name;
    sha256 = "0c4m8abz63lmc0h2yrhbr4y7y1hahbhxpdx6vh6nhp0pvkl9amdx";

    message = ''
      In order to use Mitel Open Mobility Manager, you need to comply with the Mitel EULA and get the
      the 32-bit binary, ${name} yourself.

      Once you have got the file, please use the following command and re-run the
      installation:

      nix-prefetch-url file://$PWD/${name}
    '';
  };

  nativeBuildInputs = [autoPatchelfHook unzip rpmextract];

  buildInputs = with pkgsi686Linux; [
    zlib
    libxcrypt
    stdenv.cc.cc.lib
  ];

  unpackPhase = ''
    cp $src ./SIP-DECT.bin
    chmod +x ./SIP-DECT.bin
    ./SIP-DECT.bin -x
    rpmextract *.rpm
    # Convenient scripts
    mv usr/ opt/SIP-DECT
    # etc should be unnecessary
    sourceRoot=opt/SIP-DECT
  '';

  installPhase = ''
    mkdir -p $out/{bin,lib}

    # get only the required bins
    mv ./bin/ics $out/bin
    mv ./bin/SIP-DECT $out/bin

    bash ${./patch_omm.sh} $out/bin/SIP-DECT
    mv $out/bin/SIP-DECT.patched $out/bin/SIP-DECT

    # move all lib files
    mv ./lib $out

    # Unnecessary, can be removed
    mv ./coa $out
    mv ./certs $out

    # TODO: Is 600.dnld needed?
  '';
}
