# The Craft suite shares one offline, Wayland-only sandbox. Entries below
# specify only what differs between apps.
let
  mkCraftApp =
    {
      waylandVariable ? null,
      audio ? false,
      filesystems ? [ ],
    }:
    {
      origin = "flatpark";
      overrides = {
        Environment = {
          DISPLAY = "";
        }
        // (if waylandVariable == null then { } else { ${waylandVariable} = "1"; });

        Context = {
          shared = [
            "!network"
            "!ipc"
          ];
          sockets = [
            "wayland"
            "!x11"
            "!fallback-x11"
            "!cups"
            (if audio then "pulseaudio" else "!pulseaudio")
          ];
          inherit filesystems;
        };

        # Block host command spawning and LAN discovery.
        "Session Bus Policy"."org.freedesktop.Flatpak" = "none";
        "System Bus Policy"."org.freedesktop.Avahi" = "none";
      };
    };
in
{
  "ai.storyteller.cadcraft" = mkCraftApp { waylandVariable = "CADCRAFT_WAYLAND"; };
  "ai.storyteller.deckcraft" = mkCraftApp {
    waylandVariable = "DECKCRAFT_WAYLAND";
    audio = true;
  };

  "ai.storyteller.filmcraft" = mkCraftApp {
    waylandVariable = "FILMCRAFT_WAYLAND";
    audio = true;
    filesystems = [ "xdg-videos" ];
  };

  "ai.storyteller.gridcraft" = mkCraftApp { waylandVariable = "GRIDCRAFT_WAYLAND"; };
  "ai.storyteller.pdfcraft" = mkCraftApp { };
  "ai.storyteller.photocraft" = mkCraftApp { };
  "ai.storyteller.wordcraft" = mkCraftApp { waylandVariable = "WORDCRAFT_WAYLAND"; };
}
