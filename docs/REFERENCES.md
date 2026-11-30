# References and notes

[Project guide](../README.md) · [Technology roadmap](ROADMAP.md)

Inventory of the system components, applications and tools selected for Shadow.
Configuration owns exact packages and settings. The roadmap tracks open work.

## OS and configuration

| Tool                               | Purpose                                            | Technology / interface | Management / status                           | Notes                                                                                                                                                                                                                                                                                                       |
| ---------------------------------- | -------------------------------------------------- | ---------------------- | --------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [ClamAV](https://docs.clamav.net/) | Manual malware scans of USB drives and other files | C/C++; CLI             | [NixOS](../system/security/clamav.nix); declared | Automatic signature updates; scanner daemon, scheduled scans and on-access scanning disabled. Signatures persist across reboots. Run `sudo systemctl start clamav-freshclam.service` before the first scan, then `clamscan --recursive --infected /path/to/usb`. Reports detections without deleting files. |

### Desktop appearance

| Tool                                                 | Purpose                           | Technology / interface         | Management / status                                                                                                                                                                           | Notes                                                                                                                                                                                                                                                                                                                                  |
| ---------------------------------------------------- | --------------------------------- | ------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Noctalia](https://github.com/noctalia-dev/noctalia) | Desktop shell, panels and widgets | C++ native shell; Luau plugins | [Configuration](../home/desktop/noctalia/config.toml), [layout presets](../home/desktop/noctalia/layouts.toml), [controls](../home/desktop/menu/layout.nu); revised layouts awaiting visual acceptance | Main: attached top bar, bottom dock and panels. Traditional: bottom taskbar, weather/calendar on the left, media on the right, centered floating panels. Right sidebar retired. See [launcher controls](#launcher) for apps and desktop actions. `Super+Ctrl+B` toggles layouts; `Super+Ctrl+1/2` selects Main/Traditional. `Super+Ctrl+W` opens Wallhaven; `Super+W` keeps the local wallpaper picker. |

| Tool                                                                    | Purpose              | Technology / interface | Management / status                                      | Notes                                                                                                                                                                                                                          |
| ----------------------------------------------------------------------- | -------------------- | ---------------------- | -------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) | GTK and COSMIC icons | SVG icon theme         | [Home Manager](../home/desktop/gtk.nix); replaces MoreWaita | Static Papirus-Dark for GTK and COSMIC. Automatic folder recoloring is intentionally disabled. |

### Launcher

- **Super+Space** opens the Noctalia launcher. **Super+D** and the Copilot
  key open its `/actions` view. Enter overview with **Super+Tab** and type
  to search apps and desktop actions in Niri or Umbriel.
- The launcher button opens app search on left-click and `/actions` on
  right-click. The bottom-left and top-right hot corners open apps and
  actions respectively. The [Rofi fallback](../home/desktop/menu/default.nix)
  remains available as `desktop-menu`.

## Applications and tools

### Terminal

| Tool | Purpose | Technology / interface | Management / status | Notes |
| ---- | ------- | ---------------------- | ------------------- | ----- |
| [Fish](https://fishshell.com/) | Interactive login shell | Rust shell | [NixOS login shell](../system/base/users.nix), [Home Manager](../home/terminal/fish.nix); declared | Built-in completions and autosuggestions. Starship provides the prompt, Atuin owns Ctrl+R, and fzf provides file and directory shortcuts. |
| [Ghostty](https://ghostty.org/) | Graphical terminal | Zig; GTK4 and OpenGL on Linux | [Home Manager](../home/terminal/ghostty/default.nix); Fish integration declared | Launches Fish directly and injects prompt and working-directory integration. |

### Development apps

| Tool | Purpose | Technology / interface | Management / status | Notes |
| ---- | ------- | ---------------------- | ------------------- | ----- |
| [Orca](https://orca.dev/) | Workspace for coding agents | Electron desktop app | [Home Manager launcher](../home/apps/orca/default.nix); trial | Opens `/saved/apps/orca-linux.AppImage` using NixOS AppImage support. The binary is updated independently of the system generation. |

### Desktop actions

| Tool                                                                                             | Purpose                                                     | Technology / interface                 | Management / status                                                                            | Notes                                                                                                                                                                                                                                                                                                                                                                 |
| ------------------------------------------------------------------------------------------------ | ----------------------------------------------------------- | -------------------------------------- | ---------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Rofi](https://github.com/davatorium/rofi) + [rofi-calc](https://github.com/svenstaro/rofi-calc) | Fallback desktop menu, live calculator, currency and unit conversion | Native C launcher UI; Qalculate engine | [Home Manager](../home/desktop/menu/default.nix); declared, calculator awaiting host verification | `desktop-menu tools` opens Calculator, Currency converter and Unit converter. Enter copies the result to the Wayland clipboard; calculation history is disabled. Currency conversion uses Qalculate rates; rofi-calc requests daily rate updates automatically when needed. “Refresh exchange rates” also allows a manual update. Downloads require internet; offline rates may be stale. |

### Virtual machines

| Tool                                                                                            | Purpose                                 | Technology / interface | Management / status                                                                                   | Notes                                                                                                                                                                                                                                                 |
| ----------------------------------------------------------------------------------------------- | --------------------------------------- | ---------------------- | ----------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [VM Curator](https://github.com/mroboff/vm-curator) + [QEMU](https://www.qemu.org/docs/master/) | Create and run desktop virtual machines | Rust TUI; QEMU/KVM     | [Home Manager packages](../home/packages.nix); declared trial, awaiting activation and host verification | For a disposable PikaOS/Zoolander test. [Settings persistence](../system/storage/persistence.nix) retains `~/.config/vm-curator/`. Select a VM library under persistent storage, such as `~/Documents/VM-Test/machines`; delete test data when finished. |

### Communication

| Tool                                      | Purpose   | Technology / interface             | Management / status                                                                                                                           | Notes                                                                                                                                                                                                                                                                                                                                                                                                                                   |
| ----------------------------------------- | --------- | ---------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [WhatsApp Web](https://web.whatsapp.com/) | Messaging | Web; native Firefox Web App window | [Firefox profile and launcher](../home/apps/firefox/default.nix); declared, shared-session and native-window behavior awaiting host verification | User chose Firefox's native Web App support. Uses the main Firefox profile and default container to reuse its login. Native Web App navigation toolbars are fully hidden, including address/security and extension controls; normal browser windows are unchanged. The Traditional pin sits beside Signal and resolves to Firefox's generated desktop ID after first launch. Generated shortcuts and the browser profile are persisted. |

### File management

| Tool | Purpose | Technology / interface | Management / status | Notes |
| ---- | ------- | ---------------------- | ------------------- | ----- |
| [Luciole](https://docs.noctalia.dev/luciole/) | GUI file management | C++; native Wayland | [Home Manager](../home/apps/luciole.nix); directory default | Grid view with hidden files off. Yazi remains available. |
| [Luciole FileChooser](https://github.com/noctalia-dev/luciole) | Open/Save dialogs | C++; XDG portal | [System integration](../system/desktop/integration.nix); preferred on Niri and Umbriel | GTK fallback. Luciole uses the [shared bookmarks](../home/desktop/bookmarks.nix). |

### COSMIC desktop utilities

These declarations keep the existing compositor and Noctalia; they do not enable
COSMIC Desktop. COSMIC uses its native theme; Noctalia's COSMIC theme integration
is disabled. Activation and host acceptance are still required.

| Tool                                                                 | Purpose                  | Technology / interface       | Management / status                                                     | Notes                                                                                                                             |
| -------------------------------------------------------------------- | ------------------------ | ---------------------------- | ----------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
| [COSMIC Edit](https://github.com/pop-os/cosmic-edit)                 | Simple GUI text editing  | Rust; libcosmic/Iced         | [Nix packages](../home/packages.nix); [text default](../home/desktop/xdg.nix) | Replaces the GNOME Text Editor handler; Zed and Helix remain.                                                                     |
| [COSMIC Monitor](https://github.com/pop-os/cosmic-monitor)           | GUI system monitoring    | Rust; libcosmic/Iced         | [Nix packages](../home/packages.nix); replaces Resources declaration       | btop remains available.                                                                                                           |
| [COSMIC Viewer](https://github.com/pop-os/cosmic-viewer)             | Image viewing and markup | Rust; libcosmic/Iced         | [Nix packages](../home/packages.nix); trial                                | Loupe remains installed and the image default pending review.                                                                     |
| [Loupe](https://apps.gnome.org/Loupe/)                               | Image viewing            | Rust; GTK4/libadwaita        | [Nix packages](../home/packages.nix); retained                             | Compare with COSMIC Viewer before replacing.                                                                                      |
| [Cine](https://github.com/diegopvlk/Cine)                            | Audio/video playback     | GTK4/libadwaita; MPV backend | [Flatpak](../system/desktop/flatpak/apps.nix); retained default            | Preferred over COSMIC Player for subtitle and audio features; Player is no longer declared.                                       |

Ghostty, btop and Noctalia are retained. COSMIC Terminal and Store are not selected.
Quick Web Apps and Ethereal Waves trials are deferred; neither is declared here.

Noctalia reads Umbriel's optional theme include without modifying its Nix-owned
configuration. Starship's custom palette uses terminal ANSI colors and follows
Ghostty's Noctalia theme; the community hook that rewrites `starship.toml` is disabled.

### Music

| Tool                                         | Purpose                            | Technology / interface                  | Management / status                                              | Notes                                                                                                                                                                             |
| -------------------------------------------- | ---------------------------------- | --------------------------------------- | ---------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| [Sonora](https://github.com/sonorahq/sonora) | Music streaming and local playback | Rust; GPUI; embedded WebKitGTK on Linux | [Official Nix flake](../home/apps/sonora.nix); stable-channel trial | Upstream dependency pins retained for its signed Cachix builds; Cine remains the media default. Settings and library state persist; activation and playback are not yet verified. |

### Browsers and media apps

| Tool | Purpose | Technology / interface | Management / status | Notes |
| ---- | ------- | ---------------------- | ------------------- | ----- |
| [Ladybird](https://ladybird.org/) | Web browsing | C++; LibWeb and LibJS | [Flatpak catalog](../system/desktop/flatpak/apps.nix); upstream Flatpak | The descriptor is pinned. |
| [Nuvio](https://github.com/NuvioMedia/NuvioDesktop) | Media library and playback | Kotlin; Compose Multiplatform and libmpv | [Flatpak catalog](../system/desktop/flatpak/apps.nix); [FlatPark package](https://flatpark.org/apps/com.nuvio.media.desktop/) | X11, audio, network and Downloads access are declared. |

### Document tools

| Tool                                              | Purpose                                       | Technology / interface  | Management / status                                                               | Notes                                                                                      |
| ------------------------------------------------- | --------------------------------------------- | ----------------------- | --------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| [PdfCraft](https://github.com/storytold/pdfcraft) | PDF reading, annotation and page organization | Rust; egui/eframe; wgpu | [Flatpak](../system/desktop/flatpak/apps.nix); declared trial, replaces PDF Arranger | Papers remains the viewer and default; editing and portal workflows await host acceptance. |

Foliate is the selected ebook reader and EPUB/CBZ default, managed through the
[Flatpak catalog](../system/desktop/flatpak/apps.nix). It uses JavaScript,
GTK4/libadwaita and WebKitGTK. Readest is no longer declared; Papers remains the
PDF and CBR default. Foliate does not advertise CBR support. [Foliate upstream](https://github.com/johnfactotum/foliate).

### ArtCraft applications

[Craft configuration](../system/desktop/flatpak/craft.nix) owns the app declarations
and shared sandbox settings.

| Tool                                                  | Purpose                            | Technology / interface  | Management / status                                                | Notes                                                                                                     |
| ----------------------------------------------------- | ---------------------------------- | ----------------------- | ------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------- |
| [WordCraft](https://github.com/storytold/wordcraft)   | Word processing and DOCX documents | Rust; egui/eframe; wgpu | [Flatpak catalog](../system/desktop/flatpak/apps.nix); declared trial | Alpha; verify document round trips. LibreOffice was removed and is not preferred by the user.             |
| [GridCraft](https://github.com/storytold/gridcraft)   | Spreadsheets and XLSX workbooks    | Rust; egui/eframe; wgpu | [Flatpak catalog](../system/desktop/flatpak/apps.nix); declared trial | Alpha; independently verify important calculations and file fidelity.                                     |
| [DeckCraft](https://github.com/storytold/deckcraft)   | Slide presentations                | Rust; egui/eframe; wgpu | [Flatpak catalog](../system/desktop/flatpak/apps.nix); declared trial | Alpha; test the deck and external display before presenting. Audio access enabled.                        |
| [PhotoCraft](https://github.com/storytold/photocraft) | Layered image editing              | Rust; egui/eframe; wgpu | [Flatpak catalog](../system/desktop/flatpak/apps.nix); declared trial | Early alpha; Loupe remains the image default. GIMP is not preferred by the user.                          |
| [FilmCraft](https://github.com/storytold/filmcraft)   | Timeline video editing             | Rust; egui/eframe; wgpu | [Flatpak catalog](../system/desktop/flatpak/apps.nix); declared trial | Alpha; audio and Videos-folder access for projects and referenced media. Cine and Video Trimmer retained. |
| [CADCraft](https://github.com/storytold/cadcraft)     | CAD drafting                       | Rust; egui/eframe; wgpu | [Flatpak catalog](../system/desktop/flatpak/apps.nix); declared trial | Pre-alpha; edit copies because unsupported drawing content may be lost on save.                           |

These six apps and PdfCraft use the [FlatPark ArtCraft collection](https://flatpark.org/collections/artcraft/).
The [system service](../system/desktop/flatpak/default.nix) reconciles system-wide apps
and remotes and schedules daily updates with up to an hour of delay. See the
[migration instructions](../README.md#persistence-and-secrets) for existing ArtCraft
installations. The `stable` branch includes alpha applications. App profiles are
persisted through the catalog.

All seven request native Wayland, allow GPU rendering, deny network and host-command
execution through `org.freedesktop.Flatpak`, and inherit the existing private-path,
keyring and device restrictions. File access uses portals except FilmCraft's Videos
grant; direct CUPS and Avahi access are denied, so printing may be limited. File
picking, saving, reopening projects and live Wayland behavior need host acceptance.
Keep project media in persistent storage; profile persistence does not save external
work automatically. No adoption or successful host verification is implied.

## Release watches

| Topic      | Preference or decision                                                                                                        | Source                                                                                                        |
| ---------- | ----------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- |
| Flatpak v2 | Waiting for v2; follow upstream before deciding whether anything needs changing. No release date or specific benefit assumed. | [Releases](https://github.com/flatpak/flatpak/releases) · [Issues](https://github.com/flatpak/flatpak/issues) |

## Caveats worth keeping

- **Application state:** changing a persistence mount can hide existing data.
  Follow the [migration guidance](../README.md#persistence-and-secrets) before activation.
- **Signal:** key-storage migration remains unverified. Preserve the closed profile
  and keyring before changing its backend; never reset the profile to force success.
- **Reflection:** the beta does not guarantee future data migration. Don't make it
  the only copy of important notes. [Upstream](https://modal.cx/reflection/).
- **Nahhasio:** the [upstream Alpha repository](https://abdulrahmannahhas.github.io/nahhasio/flatpak/nahhasio.flatpakrepo)
  supplies app updates under the existing `nahhasio-alpha` origin.
- **OpenRazer:** the service is disabled as a workaround; having a controller UI
  installed does not mean device control works. [Configuration](../system/hardware/openrazer.nix).
  Polychromatic is retained for the Razer Blade, with its packaged login autostart
  disabled in [Home Manager](../home/packages.nix).
- **Editor toolchains:** selecting a language server or formatter does not install
  every project dependency. [Development environment](../home/apps/environment.nix).
- **Sandbox permissions:** packaging alone says nothing about effective isolation;
  inspect the [Flatpak policy](../system/desktop/flatpak/policy.nix) and per-app exceptions.
- **File shredding:** don't assume secure erasure on SSDs or copy-on-write filesystems.

## Useful sources

| Need                                 | Start here                                                                                                                                                                                         |
| ------------------------------------ | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Learn Rust through this menu         | [Menu Quest](../home/desktop/menu/learn-rust/README.md) (Rust CLI exercises; separate Nix shell, no production replacement) · [Rust Book](https://doc.rust-lang.org/book/)                            |
| Learn Nix                            | [nix.dev](https://nix.dev/) · [Nix language tutorial](https://nix.dev/tutorials/nix-language) · [Nix Pills](https://nixos.org/guides/nix-pills/)                                                   |
| Understand modules and options       | [Module-system tutorial](https://nix.dev/tutorials/module-system/) · [NixOS manual](https://nixos.org/manual/nixos/stable/) · [Home Manager manual](https://nix-community.github.io/home-manager/) |
| Find packages, options and functions | [NixOS Search](https://search.nixos.org/) · [MyNixOS](https://mynixos.com/) · [Noogle](https://noogle.dev/)                                                                                        |
| Follow upstream changes              | [NixOS release notes](https://nixos.org/manual/nixos/unstable/release-notes.html) · [Nix release notes](https://nix.dev/manual/nix/latest/release-notes.html)                                      |
| Discover projects                    | [Awesome Nix](https://github.com/nix-community/awesome-nix) · [Nix Software](https://nixsoftware.org/en) · [Nixmap](https://vimjoyer.com/nixmap/)                                                  |
| Ask or investigate                   | [NixOS Discourse](https://discourse.nixos.org/) · [NixOS Wiki](https://wiki.nixos.org/) · [Nixpkgs issues](https://github.com/NixOS/nixpkgs/issues)                                                |
| Desktop integration                  | [Noctalia docs](https://docs.noctalia.dev/) · [Niri docs](https://niri-wm.github.io/niri/) · [XDG portal docs](https://flatpak.github.io/xdg-desktop-portal/)                                      |
| Gaming compatibility                 | [ProtonDB](https://www.protondb.com/) · [PCGamingWiki](https://www.pcgamingwiki.com/)                                                                                                              |

Community recipes and search results may describe different versions. Check the
owning configuration and upstream documentation before copying settings.

## Find exact declarations

- [System features](../configuration.nix) · [User features](../home.nix)
- [User packages](../home/packages.nix) · [Flatpak catalog](../system/desktop/flatpak/apps.nix)
- [Gaming](../gaming/) · [Desktop commands](../home/desktop/menu/shadow.nu)
- [Disabled service drafts](../configuration.nix) · [AI experiments](../home/apps/ai/default.nix)

Update this document only for lasting notes, important release watches or useful
sources—not routine settings, package changes or task progress.
