{
  fetchFromGitHub,
  buildDotnetModule,
  lib,
  pkgs,
}:
buildDotnetModule rec {
  pname = "ommstats";
  version = "0.0.1";

  src = fetchFromGitHub {
    owner = "eventphone";
    repo = pname;
    rev = "b001a7fe88e243a0ce8ceac9767302670a31508a";
    sha256 = "sha256-wkuizRtt8f9Tvz+ZHI3jfe4Qx6nZNQdI3UAhfszQbnU=";
    fetchSubmodules = true; # mitel-api
  };

  nugetDeps = ./ommstats-deps.json;

  # mitel-api is currently built transparently as a submodule :))

  #buildInputs = [
  #  pkgs.mitel-api
  #];

  # todo remove this and update -deps for tests
  projectFile = "src/ommstats/ommstats.csproj";
  #projectFile = "ommstats.sln";

  meta = with lib; {
    license = licenses.mit;
  };
}
