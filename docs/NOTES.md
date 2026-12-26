# Application notes

## Local AI service

[llama.cpp CUDA](../home/apps/local-ai.nix) · manual start · 8K context · models in `/saved/models`.

- [Chat UI](http://127.0.0.1:8080) · [OpenAI-compatible API](http://127.0.0.1:8080/v1)
- `lfm3` — [LFM3-1.7B-Q4_K_M.gguf](https://huggingface.co/LiquidAI/LFM3-1.7B-GGUF)
- `mimo` — [MiMo-V2.6-Distill-Qwen-9B-Q4_K_M.gguf](https://huggingface.co/bartowski/MiMo-V2.6-Distill-Qwen-9B-GGUF)

OpenCode and Hex are independent of this service. Hermes is not deployed.

## Operational notes

<details>
<summary>Runtime validation, migration and storage</summary>

### Application checks

- **OpenCode:** Nixpkgs Desktop replaces the Rune AppImage launcher. Use `opencode` for the terminal. The desktop keeps its UI data in the persistent `rune-opencode.stable` profile; the older Rune data is retained. The optional downloaded Chromium/CEF browser pane and Office previews require `nix-ld`, which is disabled.
- **Hex:** Download a model manually. Use Copilot or `Super+Ctrl+D` in [Niri](../home/desktop/niri/binds.kdl) to toggle dictation. The [persistence configuration](../system/storage/persistence.nix) retains the settings and model data directories; verify they survive a reboot before relying on them.
- **Sonora:** Retain upstream cache pins; verify playback on the host.
- **Luciole:** Grid view, hidden files off, shared [bookmarks](../home/desktop/bookmarks.nix).
- **Polychromatic:** Autostart off; open manually. Device control depends on the disabled driver.
- **Signal:** Verify key-storage migration; preserve the profile and keyring before changing the backend.
- **WhatsApp:** Main profile and default container, hidden toolbar. Verify shared sign-in and generated launcher. For existing Firefox Web Apps, migrate generated desktop launchers to the saved applications directory before enabling the mount.
- **Reflection:** Keep an independent copy of important notes during beta testing.
- **Raider:** SSD and copy-on-write storage may retain prior data.
- **Nuvio:** X11, audio, network and Downloads access are declared.
- **Gaming:** [Launch shortcuts](../home/apps/gaming.nix) for Hogwarts Legacy, FF7 Remake Intergrade and Clair Obscur: Expedition 33. Launchers manage game installations.
- **Heronite:** [Persistence](../system/storage/persistence.nix) retains settings, library and store sessions. Back up the game's saves, then opt in under **Settings → Other launchers → Heroic**. Imported games can share game files and Wine prefixes with Heroic; use one launcher at a time for updates.
- Heronite can use **GE-Proton-NixOS** from its compatibility settings. MangoHud and gamescope are available per game; test gamescope under Niri before enabling it for a game you rely on.

### ArtCraft

The configured branch includes early releases. Shared permissions request native Wayland and GPU access, deny network and host commands, and use the file chooser portal. FilmCraft also has direct Videos access. Direct CUPS and Avahi access are denied. Test round trips on copies and keep external projects in persistent storage.

To migrate existing installations, close Craft apps and inspect origins:

```sh
flatpak list --system --app --columns=application,origin
```

For IDs still using `artcraft-oci`, reinstall from `flatpark`:

```sh
sudo flatpak install --system --reinstall flatpark <app-IDs>
```

Replace `<app-IDs>` with the affected IDs. Verify origins before activation. Reinstalling retains application profiles and allows the managed service to retire the old remote.

### Local AI validation

After applying the configuration and downloading the GGUF files:

```sh
systemctl --user start local-llm
curl --fail http://127.0.0.1:8080/v1/models
```

Test `lfm3`, then `mimo`. Verify model replacement, sleep after 120 seconds using `/props?model=lfm3`, and reload on the next prompt. Compare idle GPU power with the service asleep versus stopped: unloading VRAM is not equivalent to PCI runtime suspend.

```sh
systemctl --user stop local-llm
```

Before connecting Hermes, validate a separate model profile against its [documented context requirements](https://hermes-agent.nousresearch.com/docs/getting-started/quickstart).

</details>
