{ config, lib, ... }:

let
  sol = "openai/gpt-6.2-sol";
  rule = action: resource: effect: { inherit action resource effect; };
  deny = action: resource: rule action resource "deny";
  ask = action: resource: rule action resource "ask";
  allow = action: resource: rule action resource "allow";
  protectedPaths = [
    "secrets/*"
    "*/secrets/*"
    "*.env"
    "*.env.*"
    "~/.ssh/*"
    "~/.gnupg/*"
    "~/.config/sops/age/*"
    "~/.local/share/keyrings/*"
    "~/.local/share/opencode/*auth*"
    "/run/secrets/*"
    "~/.local/share/amber-atelier/*"
    "*/amber-atelier/memory.sqlite3*"
  ];
  # V2 uses the last matching rule. Reapply protected reads after allowing read.
  readOnly = [
    (deny "*" "*")
  ]
  ++ map (action: allow action "*") [
    "read"
    "glob"
    "grep"
    "skill"
    "question"
    "models"
  ]
  ++ map (action: ask action "*") [
    "external_directory"
    "websearch"
    "webfetch"
  ]
  ++ map (deny "read") protectedPaths;
in
{
  imports = [ ./rune.nix ];

  programs.opencode = {
    enable = true;
    validateFiles.config = true;

    settings = {
      update = "disable";
      share = "disabled";
      default_agent = "build";
      model = sol;
      agents = {
        # A session's selected model wins; the agent sets effort for new work.
        build.model = sol + "#medium";
        plan.permissions = readOnly;
        general.disabled = true;
        explore.disabled = true;
      };

      websearch.provider = "tinyfish";

      permissions = [
        (ask "shell" "*")
        (ask "external_directory" "*")
        (ask "websearch" "*")
        (ask "webfetch" "*")
        (ask "generate_image" "*")
        (ask "generate_video" "*")
        (deny "subagent" "*")
        (deny "shell" "sudo*")
        (deny "shell" "doas*")
        (deny "shell" "pkexec*")
        (deny "shell" "git push*")
        (deny "shell" "git reset --hard*")
        (deny "shell" "git clean*")
      ]
      ++ lib.concatMap (path: [
        (deny "read" path)
        (deny "edit" path)
      ]) protectedPaths;
    };

    commands = ./commands;
  };

  xdg.configFile."opencode/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "/saved/AI/context/AGENTS.md";
}
