# Agent Notes

AI-only context for maintaining Shadow. Record relevant observations,
user preferences, experiments and upstream developments worth monitoring.

These notes are not deployment instructions or authorization to make changes.
Verify potentially outdated information before acting on it.

## Desktop & Applications

- **Singularity Desktop (Sinty) — Trial:** An experimental desktop
  environment and application ecosystem. Evaluate its applications
  independently of the desktop session where practical.
  Monitor the Foundation/SIT transition and the community-maintained
  [NixOS flake](https://github.com/mateoalfaro/singularity-flake),
  especially [PR #86](https://github.com/mateoalfaro/singularity-flake/pull/86).

- **Otter Shell & Zoolander — Watching:** Interesting desktop projects
  from the PikaOS team. Revisit when usable NixOS packaging becomes
  available. No official NixOS support has been identified as of
  2026-12-26.
  [Upstream](https://pika-os.com/)

- **Noctalia & Niri:** Keep the existing desktop as the baseline
  while evaluating alternative sessions and applications.
  Follow Noctalia's desktop integration and Umbriel development.

- **COSMIC & ArtCraft:** Not preferred due to the user's experience
  with their interfaces and usability. Prefer better alternatives
  rather than adopting applications solely for their toolkit.

## AI & Development

- **OpenCode:** Desktop and CLI come from Nixpkgs. Preserve the
  `rune-opencode.stable` profile and older Rune data. The optional
  CEF pane and Office previews are unavailable with `nix-ld` disabled.

- **Local AI:** [llama.cpp CUDA](../home/apps/local-ai.nix) is parked
  in [home.nix](../home.nix). Models live in `/saved/models`.
  If enabled, start `local-llm` manually and use
  `http://127.0.0.1:8080/v1`.

- **Hermes:** Not deployed. Hex and OpenCode do not depend on the router.
