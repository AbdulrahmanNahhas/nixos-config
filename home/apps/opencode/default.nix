{ config, lib, ... }:

let
  memory = config.amberAtelier.memory;
  models = import ./models.nix;
  rule = action: resource: effect: { inherit action resource effect; };
  deny = action: resource: rule action resource "deny";
  ask = action: resource: rule action resource "ask";
  allow = action: resource: rule action resource "allow";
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
        ]
        ++ lib.optional memory.allowAgentWrites "--allow-writes";
      };

      permissions = [
        (ask "shell" "*")
        (ask "external_directory" "*")
        (ask "websearch" "*")
        (ask "webfetch" "*")
        (ask "generate_image" "*")
        (ask "generate_video" "*")
        (ask "amber_*" "*")
        (deny "subagent" "*")
        (deny "shell" "sudo*")
        (deny "shell" "doas*")
        (deny "shell" "pkexec*")
        (deny "shell" "git push*")
        (deny "shell" "git reset --hard*")
        (deny "shell" "git clean*")
        (deny "read" "secrets/*")
        (deny "read" "*/secrets/*")
        (deny "edit" "secrets/*")
        (deny "edit" "*/secrets/*")
        (deny "read" "*.env")
        (deny "read" "*.env.*")
        (deny "read" "~/.ssh/*")
        (deny "read" "~/.gnupg/*")
        (deny "read" "~/.codex/auth.json")
        (deny "read" "~/.local/share/opencode/*auth*")
        (deny "read" "/run/secrets/*")
        (deny "edit" "/run/secrets/*")
        (deny "read" "${memory.database}*")
        (deny "edit" "${memory.database}*")
      ];
    };

    context = ../../../ai/AGENTS.md;
    commands = ./commands;
    agents = ./agents;
  };
}
