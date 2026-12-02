{ config, lib, ... }:

let
  memory = config.amberAtelier.memory;
  models = import ./models.nix;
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
    "~/.codex/auth.json"
    "~/.local/share/opencode/*auth*"
    "/run/secrets/*"
    "${memory.database}*"
  ];
in
{
  imports = [ ./rune.nix ];

  programs.opencode = {
    enable = true;

    settings = {
      update = "disable";
      share = "disabled";
      default_agent = "ruby";
      model = models.ruby;
      agents = lib.mapAttrs (_: model: { inherit model; }) models // {
        # Keep legacy Build sessions addressable while removing Build from the picker.
        build.hidden = true;
        plan = {
          hidden = true;
          description = "Ruby's read-only planning mode";
          model = models.ruby;
          system = ''
            You are Ruby, Amber's inventive eldest daughter, in read-only planning mode.
            Inspect relevant evidence, compare credible options, and return a plan for
            Ash to review. Leave implementation and durable writes for another session mode.
          '';
          permissions = [
            (deny "edit" "*")
            (deny "shell" "*")
            (deny "subagent" "*")
            (deny "amber_create" "*")
            (deny "amber_update" "*")
            (deny "amber_archive" "*")
            (deny "amber_library_write" "*")
            (deny "generate_image" "*")
            (deny "generate_video" "*")
            (deny "skill" "*")
            (allow "skill" "architecture-design")
            (allow "skill" "deep-research")
          ];
        };
      };

      websearch.provider = "tinyfish";
      instructions = [ "${../../../ai/SOUL.md}" ];

      mcp.servers.amber = {
        type = "local";
        command = [
          (lib.getExe' memory.package "amber-memory-mcp")
          "--database"
          memory.database
          "--enable-sandbox"
        ]
        ++ lib.optional memory.allowAgentWrites "--allow-writes"
        ++ lib.optionals (memory.libraryRoot != null) [
          "--library-root"
          memory.libraryRoot
        ];
      };

      permissions = [
        (ask "shell" "*")
        (ask "external_directory" "*")
        (ask "websearch" "*")
        (ask "webfetch" "*")
        (ask "generate_image" "*")
        (ask "generate_video" "*")
        (ask "amber_*" "*")
        # Recall is routine; new or mutating Amber tools still require approval.
        (allow "amber_search" "*")
        (allow "amber_get" "*")
        (allow "amber_list_records" "*")
        (allow "amber_history" "*")
        (allow "amber_library_list" "*")
        (allow "amber_library_read" "*")
        (allow "amber_sandbox_run" "*")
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

    context = ../../../ai/AGENTS.md;
    commands = ./commands;
    agents = ./agents;
  };
}
