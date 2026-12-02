{
  lib,
  stdenvNoCC,
  makeWrapper,
  python3,
  bash,
  bubblewrap,
  coreutils,
  closureInfo,
  diffutils,
  findutils,
  gnugrep,
  gnused,
  jq,
  nixfmt,
  util-linux,
}:

let
  mcpPython = python3.withPackages (ps: [
    ps.mcp
    ps.pyyaml
  ]);
  sandboxTools = [
    bash
    coreutils
    diffutils
    findutils
    gnugrep
    gnused
    jq
    nixfmt
    python3
  ];
  sandboxClosure = closureInfo { rootPaths = sandboxTools ++ [ util-linux ]; };
in
stdenvNoCC.mkDerivation {
  pname = "amber-memory";
  version = "0.1.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./cli.py
      ./database.py
      ./server.py
      ./migrations/001.sql
      ./tests
    ];
  };

  nativeBuildInputs = [ makeWrapper ];
  dontBuild = true;
  doCheck = true;

  checkPhase = ''
    runHook preCheck
    PYTHONDONTWRITEBYTECODE=1 timeout 90 ${mcpPython}/bin/python -m unittest discover -s tests -v
    runHook postCheck
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 cli.py database.py server.py -t "$out/lib/amber-memory"
    install -Dm644 migrations/*.sql -t "$out/lib/amber-memory/migrations"
    makeWrapper ${python3}/bin/python "$out/bin/amber-memory" \
      --add-flags "$out/lib/amber-memory/cli.py" --set PYTHONDONTWRITEBYTECODE 1
    makeWrapper ${mcpPython}/bin/python "$out/bin/amber-memory-mcp" \
      --add-flags "$out/lib/amber-memory/server.py" --set PYTHONDONTWRITEBYTECODE 1 \
      --set ATELIER_BWRAP "${lib.getExe bubblewrap}" \
      --set ATELIER_BASH "${lib.getExe bash}" \
      --set ATELIER_PRLIMIT "${util-linux}/bin/prlimit" \
      --set ATELIER_SANDBOX_CLOSURE "${sandboxClosure}/store-paths" \
      --set ATELIER_SANDBOX_PATH "${lib.makeBinPath sandboxTools}"
    runHook postInstall
  '';

  meta = {
    description = "Local SQLite knowledge store and MCP server for the Amber Atelier";
    mainProgram = "amber-memory";
    platforms = lib.platforms.unix;
  };
}
