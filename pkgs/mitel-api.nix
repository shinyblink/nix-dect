{
  fetchFromGitHub,
  buildDotnetModule,
  lib,
}:
buildDotnetModule rec {
  pname = "mitel-api";
  version = "0.0.1";

  src = fetchFromGitHub {
    owner = "eventphone";
    repo = pname;
    rev = "master";
    sha256 = "sha256-YYCbiD2c+Gv1iUgkKajFRAVtzd9qroM3EvaqC1xvqsw=";
  };

  nugetDeps = ./mitel-api-deps.json;

  # can be replaced with .sln reference with:
  # enableParallelBuilding = false;
  projectFile = "src/mitel-api/mitel-api.csproj";
  #projectFile = "src/mitel-api.sln";

  #packNupkg = true;

  meta = with lib; {
    license = licenses.mit;
  };
}
