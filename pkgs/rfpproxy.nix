{
  fetchFromGitHub,
  buildDotnetModule,
  lib,
  pkgs,
}:
buildDotnetModule rec {
  pname = "rfpproxy";
  version = "0.0.1";

  src = fetchFromGitHub {
    owner = "eventphone";
    repo = pname;
    rev = "7a7222edfee25974a6de15a24f4e4fba6f808e97"; # "Update to 9.2"
    sha256 = "sha256-rCgEFruQMQI7g/WBFiCqCwa8HajOjGmDqi53YTg1I6E=";
  };

  nugetDeps = ./rfpproxy-deps.json;

  # [...] error MSB4018: The "GenerateDepsFile" task failed unexpectedly. [[...]]
  # [...] error MSB4018: System.IO.IOException: The process cannot access the file '[...]' because it is being used by another process. [[...]]
  enableParallelBuilding = false;

  meta = with lib; {
    license = licenses.mit;
    mainProgram = "rfpproxy";
  };
}
