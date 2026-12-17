{ config, lib, ... }:

{
  home.file.".agents/skills".source = config.lib.file.mkOutOfStoreSymlink "/saved/AI/skills";

  home.activation.checkAiWorkspace = lib.hm.dag.entryBefore [ "writeBoundary" ] ''
    for source in /saved/AI/skills /saved/AI/context/{AGENTS,SOUL}.md; do
      if [[ ! -r "$source" ]]; then
        echo "AI workspace is missing or unreadable: $source" >&2
        exit 1
      fi
    done
  '';
}
