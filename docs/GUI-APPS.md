# GUI applications

Applications declared for Shadow, grouped by GUI technology in approximate preference order: native and custom toolkits first, then platform toolkits, browser engines, hybrid interfaces and Electron/web apps.

**Defaults:** [XDG associations](../home/desktop/xdg.nix) · **Packages:** [Nix](../home/packages.nix) · [Flatpak](../system/desktop/flatpak/apps.nix)

[Application notes](NOTES.md) cover runtime checks, migration and storage.

[nix]: ../home/packages.nix
[flatpak]: ../system/desktop/flatpak/apps.nix

HM = Home Manager. Defaults and trial status describe the configuration, not verified runtime behavior. Native UI does not necessarily mean native Wayland support.

## Native and custom toolkits

### GPUI · Rust

| Application                                          | Purpose                  | Source / status                                                    |
| ---------------------------------------------------- | ------------------------ | ------------------------------------------------------------------ |
| [Zed](https://github.com/zed-industries/zed)         | Code editor              | [HM](../home/apps/zed/default.nix)                                 |
| [Delta](https://github.com/zed-industries/delta-nix) | AI development           | [HM](../home/apps/delta.nix)                                       |
| [Sonora](https://github.com/sonorahq/sonora)         | Music player / streaming | [Nix](../home/apps/sonora.nix) · stable trial · embedded WebKitGTK |
| [Heronite](https://heronite.app/)                    | Gaming                   | [HM](../home/apps/gaming.nix) · [upstream flake](../flake.nix), built from source · trial alongside Heroic |

### Rune

| Application                                                 | Purpose               | Source / status                                       |
| ----------------------------------------------------------- | --------------------- | ----------------------------------------------------- |
| [OpenCode Rune](https://github.com/anomalyco/opencode-rune) | AI coding             | [HM](../home/apps/opencode/rune.nix) · local AppImage |
| [Hex](https://anoma.ly/hex/)                                | Local voice dictation | [Nix][nix] · trial · Rust, Vulkan/CPU                 |

### libcosmic / Iced · Rust

| Application                                                | Purpose               | Source / status                          |
| ---------------------------------------------------------- | --------------------- | ---------------------------------------- |
| [COSMIC Edit](https://github.com/pop-os/cosmic-edit)       | Text editor           | [Nix][nix] · **default** (text/Markdown) |
| [COSMIC Monitor](https://github.com/pop-os/cosmic-monitor) | System monitor        | [Nix][nix]                               |
| [COSMIC Viewer](https://github.com/pop-os/cosmic-viewer)   | Image viewer / editor | [Nix][nix] · trial                       |

### egui / eframe · Rust / wgpu

The [ArtCraft collection](https://flatpark.org/collections/artcraft/) shares one [Flatpak configuration](../system/desktop/flatpak/craft.nix). All apps are experimental.

| Application                                           | Purpose               | Status                                          |
| ----------------------------------------------------- | --------------------- | ----------------------------------------------- |
| [WordCraft](https://github.com/storytold/wordcraft)   | Documents             | Alpha                                           |
| [GridCraft](https://github.com/storytold/gridcraft)   | Spreadsheets          | Alpha                                           |
| [DeckCraft](https://github.com/storytold/deckcraft)   | Presentations         | Alpha                                           |
| [PdfCraft](https://github.com/storytold/pdfcraft)     | PDF workbench         | Alpha · replaces PDF Arranger · optional OpenGL |
| [PhotoCraft](https://github.com/storytold/photocraft) | Layered image editing | Early alpha                                     |
| [FilmCraft](https://github.com/storytold/filmcraft)   | Video editing         | Alpha                                           |
| [CADCraft](https://github.com/storytold/cadcraft)     | CAD                   | Pre-alpha                                       |

### Native Wayland · C++

| Application                                   | Purpose      | Source / status                                                                                         |
| --------------------------------------------- | ------------ | ------------------------------------------------------------------------------------------------------- |
| [Luciole](https://docs.noctalia.dev/luciole/) | File manager | [HM](../home/apps/luciole.nix) · **default** (directories, [portal](../system/desktop/integration.nix)) |

### Compose Multiplatform · Kotlin

| Application                                         | Purpose                | Source / status                                     |
| --------------------------------------------------- | ---------------------- | --------------------------------------------------- |
| [Nuvio](https://github.com/NuvioMedia/NuvioDesktop) | Media library / player | [Flatpak][flatpak] · FlatPark · libmpv · X11 access |

## Platform toolkits

### GTK4 · mostly libadwaita

| Application                                           | Purpose               | Language   | Source / status                                                                           |
| ----------------------------------------------------- | --------------------- | ---------- | ----------------------------------------------------------------------------------------- |
| [Ghostty](https://ghostty.org/)                       | Terminal              | Zig        | [HM](../home/terminal/ghostty/default.nix) · **default** · GTK4 integration, GPU renderer |
| [Papers](https://apps.gnome.org/Papers/)              | PDF / documents / CBR | Rust/C     | [Nix][nix] · **default**                                                                  |
| [Loupe](https://apps.gnome.org/Loupe/)                | Image viewer          | Rust       | [Nix][nix] · **default** · under review                                                   |
| [Fractal](https://apps.gnome.org/Fractal/)            | Matrix messaging      | Rust       | [Flatpak][flatpak]                                                                        |
| [NewsFlash](https://apps.gnome.org/NewsFlash/)        | RSS reader            | Rust       | [Flatpak][flatpak]                                                                        |
| [Impression](https://apps.gnome.org/Impression/)      | Disk-image writer     | Rust       | [Flatpak][flatpak]                                                                        |
| [Video Trimmer](https://apps.gnome.org/VideoTrimmer/) | Video trimming        | Rust       | [Flatpak][flatpak]                                                                        |
| [Reflection](https://github.com/p2panda/reflection)   | Collaborative notes   | Rust       | [Flatpak][flatpak] · beta trial                                                           |
| [Raider](https://github.com/ADBeveridge/raider)       | File shredding        | C          | [Flatpak][flatpak]                                                                        |
| [Tuba](https://apps.gnome.org/Tuba/)                  | Fediverse client      | Vala       | [Flatpak][flatpak]                                                                        |
| [Cine](https://github.com/diegopvlk/Cine)             | Media player          | Python     | [Flatpak][flatpak] · **default** · MPV                                                    |
| [Secrets](https://apps.gnome.org/Secrets/)            | Password manager      | Python     | [Flatpak][flatpak]                                                                        |
| [Ear Tag](https://apps.gnome.org/EarTag/)             | Audio metadata        | Python     | [Flatpak][flatpak]                                                                        |
| [Upscaler](https://gitlab.gnome.org/World/Upscaler)   | Image upscaling       | Python     | [Flatpak][flatpak]                                                                        |
| [Foliate](https://github.com/johnfactotum/foliate)    | Ebook / comic reader  | JavaScript | [Flatpak][flatpak] · **default** (EPUB/CBZ) · WebKitGTK                                   |

### GTK3

| Application                                        | Purpose         | Source / status |
| -------------------------------------------------- | --------------- | --------------- |
| [GNOME Disks](https://apps.gnome.org/DiskUtility/) | Disk management | [Nix][nix] · C  |

### Qt

| Application                                                     | Purpose              | Source / status                                            |
| --------------------------------------------------------------- | -------------------- | ---------------------------------------------------------- |
| [Telegram Desktop](https://desktop.telegram.org/)               | Messaging / calls    | [Flatpak][flatpak] · C++                                   |
| [Polychromatic](https://github.com/polychromatic/polychromatic) | Razer device control | [Nix][nix] · Python/PyQt6 · Qt WebEngine · driver disabled |

### Vendor utilities

| Application     | Purpose                | Source / status                          |
| --------------- | ---------------------- | ---------------------------------------- |
| NVIDIA Settings | Graphics configuration | [NixOS](../system/hardware/graphics.nix) |

## Browsers

| Application                                    | Engine / technology  | Source / status                                                              |
| ---------------------------------------------- | -------------------- | ---------------------------------------------------------------------------- |
| [Firefox](https://www.mozilla.org/firefox/)    | Gecko · C++/Rust     | [HM](../home/apps/firefox/default.nix) · **default** · Main/Kitsune profiles |
| [Mullvad Browser](https://mullvad.net/browser) | Gecko / Firefox      | [Nix][nix] · privacy browser                                                 |
| [Ladybird](https://ladybird.org/)              | LibWeb / LibJS · C++ | [Flatpak][flatpak] · pinned upstream descriptor                              |

## Hybrid and web interfaces

| Application                                               | Purpose           | Technology                           | Source / status                                                                                                |
| --------------------------------------------------------- | ----------------- | ------------------------------------ | -------------------------------------------------------------------------------------------------------------- |
| [Nahhasio](https://github.com/AbdulrahmanNahhas/nahhasio) | Family media      | Rust/GTK4 + React/WebKitGTK + libmpv | [Flatpak][flatpak] · [alpha remote](https://abdulrahmannahhas.github.io/nahhasio/flatpak/nahhasio.flatpakrepo) |
| [Steam](https://store.steampowered.com/about/)            | Gaming            | Proprietary + CEF                    | [NixOS](../system/desktop/gaming.nix) · expected XWayland                                                      |
| [Signal](https://signal.org/)                             | Messaging / calls | Electron                             | [Flatpak][flatpak]                                                                                             |
| [Nod](https://github.com/n8n-io/nod) | Personal assistant | Electron + QEMU | [Flatpak][flatpak] · GitHub bundle via a local mirror · not runtime-verified |
| [Obsidian](https://obsidian.md/)                          | Notes             | Electron                             | [Nix][nix]                                                                                                     |
| [Heroic Games Launcher](https://heroicgameslauncher.com/) | Gaming            | Electron                             | [Flatpak][flatpak]                                                                                             |
| [WhatsApp Web](https://web.whatsapp.com/)                 | Messaging         | Firefox Web App                      | [HM](../home/apps/firefox/default.nix) · shared main profile                                                   |
