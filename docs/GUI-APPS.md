# GUI apps

One line per GUI app declared for Shadow. Performance notes describe the engine,
GPU use or overhead where relevant; they are not benchmarks. **Trial** marks an
evaluation; alternatives are listed where a comparison is already underway.

## Browsers

- **Firefox** — default; Gecko; Main and Kitsune profiles.
- **Mullvad Browser** — privacy browser; Gecko.
- **Ladybird** — experimental native browser; LibWeb/LibJS.

## Development and AI

- **Ghostty** — default terminal; GTK4, GPU-rendered.
- **Zed** — code editor; GPU-rendered GPUI.
- **Delta** — AI development; GPUI.
- **OpenCode Desktop** — AI coding; Rune UI with embedded Ghostty terminal; compare session sharing with the CLI.
- **Hex** — local dictation; Vulkan or CPU; **trial**, compare latency before enabling autostart.
- **Nod** — personal assistant; Electron and a QEMU VM; runtime unverified.

## Files, documents and notes

- **Luciole** — default file manager and file chooser; native Wayland.
- **GNOME Text Editor** — default for text and Markdown; GTK4.
- **Papers** — default PDF/CBR viewer; GTK4.
- **Foliate** — default EPUB/CBZ reader; GTK4 with WebKitGTK.
- **Obsidian** — notes; Electron.
- **Reflection** — collaborative notes; GTK4; **beta trial**.
- **WordCraft** — documents; egui/wgpu; **alpha trial**.
- **GridCraft** — spreadsheets; egui/wgpu; **alpha trial**.
- **DeckCraft** — presentations; egui/wgpu; **alpha trial**.
- **PdfCraft** — PDF editing; egui, optional OpenGL; **alpha trial** replacing PDF Arranger.

## Media and creative tools

- **Cine** — default audio/video player; MPV.
- **Loupe** — default image viewer; GTK4.
- **Sonora** — music and streaming; GPUI with embedded WebKitGTK; **trial**.
- **Nuvio** — media library and player; Compose/libmpv; requests X11.
- **Nahhasio** — family media; GTK4/WebKitGTK and libmpv; **alpha**.
- **Ear Tag** — audio metadata; GTK4.
- **Upscaler** — image upscaling; GTK4.
- **Video Trimmer** — video trimming; GTK4.
- **PhotoCraft** — layered image editing; egui/wgpu; **early alpha trial**.
- **FilmCraft** — video editing; egui/wgpu; **alpha trial**.
- **CADCraft** — CAD; egui/wgpu; **pre-alpha trial**.

## Communication and reading

- **Signal** — messaging and calls; Electron.
- **Telegram Desktop** — messaging and calls; Qt.
- **Fractal** — Matrix; GTK4.
- **WhatsApp Web** — Firefox web app; shares the Main profile.
- **Tuba** — Fediverse; GTK4.
- **NewsFlash** — RSS; GTK4.

## Gaming

- **Steam** — gaming; CEF, normally XWayland.
- **Heroic** — game launcher; Electron; current comparison point for Heronite.
- **Heronite** — game launcher; GPUI, built from source; **trial** alongside Heroic. Back up saves before testing shared prefixes and cloud sync.

## System and privacy

- **Resources** — system monitor; GTK4.
- **GNOME Disks** — disk management; GTK3.
- **Impression** — disk-image writer; GTK4.
- **Raider** — file shredding; GTK4; SSDs and copy-on-write can retain old blocks.
- **Secrets** — password manager; GTK4.
- **Polychromatic** — Razer controls; Qt/WebEngine; OpenRazer is disabled.
- **NVIDIA Settings** — GPU controls; vendor utility.

## Sinty bundled apps · desktop trial

- **Sinty Files** — file manager; compare with Luciole.
- **Sinty Calculator** — calculator.
- **Sinty Calendar** — calendar.
- **Sinty Edit** — code editor.
- **Sinty Git** — Git interface.
- **Sinty Leafs** — VTE terminal with split panes; compare with Ghostty.
- **Sinty Monitor** — system monitor.
- **Sinty Music** — music player.
- **Sinty Photos** — image viewer.
- **Sinty Videos** — video player.
- **Sinty Write** — Markdown editor and PDF reader.
