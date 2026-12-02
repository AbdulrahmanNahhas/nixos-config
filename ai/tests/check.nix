{
  pkgs,
  src,
  settings,
}:
let
  config = pkgs.writeText "amber-opencode-settings.json" (builtins.toJSON settings);
in
pkgs.runCommand "amber-atelier-static-check"
  {
    nativeBuildInputs = [
      (pkgs.python3.withPackages (ps: [
        ps.pyyaml
        ps.jsonschema
      ]))
    ];
  }
  ''
    python ${src}/ai/tests/check.py
    python -c 'import json, sys; from jsonschema import validate; validate(json.load(open(sys.argv[1])), json.load(open(sys.argv[2])))' \
      ${config} ${pkgs.opencode.passthru.jsonschema.config}
    export PYTHONPYCACHEPREFIX="$TMPDIR/amber-pycache"
    python -m py_compile ${src}/ai/skills/media-review/scripts/check_review.py
    touch "$out"
  ''
