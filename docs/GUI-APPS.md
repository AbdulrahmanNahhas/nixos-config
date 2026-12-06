# GUI applications

Applications declared for Shadow, grouped by what they do. Defaults come from
[XDG associations](../home/desktop/xdg.nix). Trial status and declarations
describe the checkout. Live acceptance is recorded only when verified.

## Browsers

| Application                                    | Role            | Technology             | Configuration and status                                                                             |
| ---------------------------------------------- | --------------- | ---------------------- | ---------------------------------------------------------------------------------------------------- |
| [Firefox](https://www.mozilla.org/firefox/)    | Web browser     | Gecko · C++ and Rust   | [Home Manager](../home/apps/firefox/default.nix) · browser default. Main and Kitsune media profiles. |
| [Mullvad Browser](https://mullvad.net/browser) | Privacy browser | Firefox/Gecko-based    | [Nix packages](../home/packages.nix)                                                                 |
| [Ladybird](https://ladybird.org/)              | Web browser     | C++ · LibWeb and LibJS | [Flatpak](../system/desktop/flatpak/apps.nix) · upstream package. Pinned upstream descriptor.        |

## Development and terminal

| Application                                                      | Role             | Technology                                       | Configuration and status                                                   |
| ---------------------------------------------------------------- | ---------------- | ------------------------------------------------ | -------------------------------------------------------------------------- |
| [Zed](https://github.com/zed-industries/zed)                     | Code editor      | Rust · GPUI                                      | [Home Manager](../home/apps/zed/default.nix)                               |
| [Delta](https://github.com/zed-industries/delta-nix)             | Development      | GPUI                                             | [Home Manager](../home/apps/delta.nix)                                     |
| [COSMIC Edit](https://github.com/pop-os/cosmic-edit)             | Text editor      | Rust · libcosmic/Iced                            | [Nix packages](../home/packages.nix) · text/Markdown default               |
| [Ghostty](https://ghostty.org/)                                  | Terminal         | Zig core · GTK4 Linux integration · GPU renderer | [Home Manager](../home/terminal/ghostty/default.nix) · terminal default    |
| [OpenCode Rune](https://github.com/anomalyco/opencode-rune)       | AI coding client | Native Rune desktop                              | [Home Manager](../home/apps/opencode/rune.nix) · local AppImage; Atelier picker and commands await live acceptance |

## Local AI

[llama.cpp CUDA](../home/apps/local-ai.nix) serves its built-in chat UI at
`http://127.0.0.1:8080` and an OpenAI-compatible API at
`http://127.0.0.1:8080/v1`. It does not start at login. After applying the
configuration, place these GGUF files in `/saved/models`:

| API model ID | GGUF filename |
| --- | --- |
| `lfm3` | [LFM3-1.7B-Q4_K_M.gguf](https://huggingface.co/LiquidAI/LFM3-1.7B-GGUF) |
| `mimo` | [MiMo-V2.6-Distill-Qwen-9B-Q4_K_M.gguf](https://huggingface.co/bartowski/MiMo-V2.6-Distill-Qwen-9B-GGUF) |

```sh
systemctl --user start local-llm
curl --fail http://127.0.0.1:8080/v1/models
systemctl --user stop local-llm
```

Start with `lfm3` in the browser, then try `mimo`. Check that a second model
replaces the first, that `/props?model=lfm3` reports sleep after 120 seconds
without work, and that the next prompt reloads it. Compare idle GPU power
with the service running asleep and fully stopped: unloading VRAM is not
the same as PCI runtime suspend.

The 8K context is for local chat trials. Hermes is not deployed; validate
a separate local profile against [Hermes's documented context requirements](https://hermes-agent.nousresearch.com/docs/getting-started/quickstart)
before connecting it. OpenCode/Rune and Hex are independent of this service.

## Files and system utilities

| Application                                                     | Role                   | Technology                        | Configuration and status                                                                                                                                                                                |
| --------------------------------------------------------------- | ---------------------- | --------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Luciole](https://docs.noctalia.dev/luciole/)                   | File manager           | C++ · native Wayland              | [Home Manager](../home/apps/luciole.nix) · directory default and [Open/Save portal](../system/desktop/integration.nix). Grid view, hidden files off, shared [bookmarks](../home/desktop/bookmarks.nix). |
| [COSMIC Monitor](https://github.com/pop-os/cosmic-monitor)      | System monitor         | Rust · libcosmic/Iced             | [Nix packages](../home/packages.nix)                                                                                                                                                                    |
| [Hex](https://anoma.ly/hex/)                                   | Local voice dictation  | Rust · Rune · Vulkan/CPU          | [Nix packages](../home/packages.nix) · manual trial. Open Hex and download a model, then use Copilot or `Super+Ctrl+D` in [Niri](../home/desktop/niri/binds.kdl) to start and stop dictation. Trial data is not persisted across reboots. |
| [GNOME Disks](https://apps.gnome.org/DiskUtility/)              | Disk management        | C · GTK3                          | [Nix packages](../home/packages.nix)                                                                                                                                                                    |
| [Impression](https://apps.gnome.org/Impression/)                | Disk-image writer      | Rust · GTK4/libadwaita            | [Flatpak](../system/desktop/flatpak/apps.nix)                                                                                                                                                           |
| NVIDIA Settings                                                 | Graphics configuration | NVIDIA driver utility             | [NixOS graphics module](../system/hardware/graphics.nix)                                                                                                                                                |
| [Polychromatic](https://github.com/polychromatic/polychromatic) | Razer device control   | Python · Qt6/PyQt6 · Qt WebEngine | [Nix packages](../home/packages.nix) · autostart off. Open the controller manually. Device control currently depends on the disabled driver.                                                            |
| [Raider](https://github.com/ADBeveridge/raider)                 | File shredding         | C · GTK4/libadwaita               | [Flatpak](../system/desktop/flatpak/apps.nix). SSD and copy-on-write storage can retain prior data.                                                                                                     |
| [Secrets](https://apps.gnome.org/Secrets/)                      | Password manager       | Python · GTK4/libadwaita          | [Flatpak](../system/desktop/flatpak/apps.nix)                                                                                                                                                           |

## Messaging and feeds

| Application                                       | Role              | Technology             | Configuration and status                                                                                                                                                                                       |
| ------------------------------------------------- | ----------------- | ---------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Signal](https://signal.org/)                     | Messaging / calls | Electron               | [Flatpak](../system/desktop/flatpak/apps.nix). Key-storage migration awaits verification. Preserve the profile and keyring before changing the backend.                                                        |
| [Telegram Desktop](https://desktop.telegram.org/) | Messaging / calls | C++ · Qt               | [Flatpak](../system/desktop/flatpak/apps.nix)                                                                                                                                                                  |
| [WhatsApp Web](https://web.whatsapp.com/)         | Messaging         | Firefox Web App        | [Firefox launcher](../home/apps/firefox/default.nix) · reuses the main profile and its default container. Toolbar hidden in the web app window. Shared sign-in and generated launcher await host verification. |
| [Fractal](https://apps.gnome.org/Fractal/)        | Matrix messaging  | Rust · GTK4/libadwaita | [Flatpak](../system/desktop/flatpak/apps.nix)                                                                                                                                                                  |
| [Tuba](https://apps.gnome.org/Tuba/)              | Fediverse client  | Vala · GTK4/libadwaita | [Flatpak](../system/desktop/flatpak/apps.nix)                                                                                                                                                                  |
| [NewsFlash](https://apps.gnome.org/NewsFlash/)    | RSS reader        | Rust · GTK4/libadwaita | [Flatpak](../system/desktop/flatpak/apps.nix)                                                                                                                                                                  |

For an existing Firefox Web App, migrate generated desktop launchers to the
saved applications directory before enabling the mount. The Traditional layout
uses the native WhatsApp launcher ID once Firefox creates it.

## Reading and notes

| Application                                         | Role                         | Technology                               | Configuration and status                                                                                                  |
| --------------------------------------------------- | ---------------------------- | ---------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| [Papers](https://apps.gnome.org/Papers/)            | PDF / document reader        | Rust/C · GTK4/libadwaita                 | [Nix packages](../home/packages.nix) · document default                                                                   |
| [Foliate](https://github.com/johnfactotum/foliate)  | Ebook reader                 | JavaScript · GTK4/libadwaita · WebKitGTK | [Flatpak](../system/desktop/flatpak/apps.nix) · EPUB and CBZ default · CBR remains with Papers                            |
| [Obsidian](https://obsidian.md/)                    | Notes / knowledge management | Electron                                 | [Nix packages](../home/packages.nix)                                                                                      |
| [Reflection](https://github.com/p2panda/reflection) | Collaborative notes          | Rust · GTK4/libadwaita                   | [Flatpak](../system/desktop/flatpak/apps.nix) · testing, beta. Keep an independent copy of important notes while testing. |

## Media and images

| Application                                               | Role                          | Technology                                               | Configuration and status                                                                                                                                            |
| --------------------------------------------------------- | ----------------------------- | -------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Cine](https://github.com/diegopvlk/Cine)                 | Media player                  | Python · GTK4/libadwaita · MPV                           | [Flatpak](../system/desktop/flatpak/apps.nix) · media default                                                                                                       |
| [Sonora](https://github.com/sonorahq/sonora)              | Music streaming / local music | Rust · GPUI · WebKitGTK for embedded web content         | [Nix package](../home/apps/sonora.nix) · stable-channel trial. Upstream cache pins are retained. Playback awaits host verification.                                 |
| [Nahhasio](https://github.com/AbdulrahmanNahhas/nahhasio) | Family media catalog / player | Rust GTK4/libadwaita shell · React in WebKitGTK · libmpv | [Flatpak](../system/desktop/flatpak/apps.nix) · alpha. Uses the [upstream Alpha remote](https://abdulrahmannahhas.github.io/nahhasio/flatpak/nahhasio.flatpakrepo). |
| [Nuvio](https://github.com/NuvioMedia/NuvioDesktop)       | Media library and player      | Kotlin · Compose Multiplatform and libmpv                | [Flatpak](../system/desktop/flatpak/apps.nix) · FlatPark. X11, audio, network and Downloads access are declared.                                                    |
| [Loupe](https://apps.gnome.org/Loupe/)                    | Image viewer                  | Rust · GTK4/libadwaita                                   | [Nix packages](../home/packages.nix) · image default, under review                                                                                                  |
| [COSMIC Viewer](https://github.com/pop-os/cosmic-viewer)  | Image viewer / editor         | Rust · libcosmic/Iced                                    | [Nix packages](../home/packages.nix) · trial                                                                                                                        |
| [Ear Tag](https://apps.gnome.org/EarTag/)                 | Audio metadata editor         | Python · GTK4/libadwaita                                 | [Flatpak](../system/desktop/flatpak/apps.nix)                                                                                                                       |
| [Video Trimmer](https://apps.gnome.org/VideoTrimmer/)     | Video editing                 | Rust · GTK4/libadwaita                                   | [Flatpak](../system/desktop/flatpak/apps.nix)                                                                                                                       |
| [Upscaler](https://gitlab.gnome.org/World/Upscaler)       | Image upscaling               | Python · GTK4/libadwaita                                 | [Flatpak](../system/desktop/flatpak/apps.nix)                                                                                                                       |

## ArtCraft

| Application                                           | Role                 | Technology                               | Configuration and status            |
| ----------------------------------------------------- | -------------------- | ---------------------------------------- | ----------------------------------- |
| [WordCraft](https://github.com/storytold/wordcraft)   | Word processor       | Rust · egui/eframe · wgpu                | alpha trial                         |
| [GridCraft](https://github.com/storytold/gridcraft)   | Spreadsheets         | Rust · egui/eframe · wgpu                | alpha trial                         |
| [DeckCraft](https://github.com/storytold/deckcraft)   | Presentations        | Rust · egui/eframe · wgpu                | alpha trial                         |
| [PdfCraft](https://github.com/storytold/pdfcraft)     | PDF workbench        | Rust · egui/eframe · wgpu, OpenGL option | alpha trial · replaces PDF Arranger |
| [PhotoCraft](https://github.com/storytold/photocraft) | Layered image editor | Rust · egui/eframe · wgpu                | early-alpha trial                   |
| [FilmCraft](https://github.com/storytold/filmcraft)   | Video editor         | Rust · egui/eframe · wgpu                | alpha trial                         |
| [CADCraft](https://github.com/storytold/cadcraft)     | CAD drafting         | Rust · egui/eframe · wgpu                | pre-alpha trial                     |

All seven share the [Craft configuration](../system/desktop/flatpak/craft.nix)
and [FlatPark collection](https://flatpark.org/collections/artcraft/). The
configured branch includes early releases. The shared policy requests native
Wayland and GPU access, denies network and host commands, and relies on the
file chooser portal. FilmCraft also receives direct Videos access. Direct
CUPS and Avahi access are denied. Test round trips on copies before relying
on document, spreadsheet, presentation, video, or CAD output.

For an existing migration, close the Craft apps. Check system origins with
`flatpak list --system --app --columns=application,origin`. For IDs still
using `artcraft-oci`, run `sudo flatpak install --system --reinstall flatpark <app-IDs>`.
Verify the origins before activation. A reinstall retains the application
profiles and lets the managed service retire the old remote. Keep external
project files in persistent storage.

## Gaming

| Application                                               | Role          | Technology                                    | Configuration and status                                 |
| --------------------------------------------------------- | ------------- | --------------------------------------------- | -------------------------------------------------------- |
| [Steam](https://store.steampowered.com/about/)            | Game launcher | Proprietary client with CEF web UI components | [NixOS](../system/desktop/gaming.nix) · expected XWayland client |
| [Heroic Games Launcher](https://heroicgameslauncher.com/) | Game launcher | Electron                                      | [Flatpak](../system/desktop/flatpak/apps.nix)                    |

The [gaming launch shortcuts](../home/apps/gaming.nix) cover Hogwarts Legacy,
FF7 Remake Intergrade and Clair Obscur: Expedition 33. These are declared
shortcuts. Game installations are managed by the launchers.
