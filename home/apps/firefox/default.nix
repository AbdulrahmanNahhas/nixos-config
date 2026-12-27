{
  config,
  lib,
  pkgs,
  ...
}:

let
  # Shared browser settings
  commonSettings = {
    "toolkit.legacyUserProfileCustomizations.stylesheets" = true;

    "browser.aboutConfig.showWarning" = false;
    "browser.shell.checkDefaultBrowser" = false;
    "browser.tabs.warnOnClose" = false;
    "browser.send_pings" = false;

    # Privacy and tracking protection
    "privacy.globalprivacycontrol.enabled" = true;
    "dom.security.https_only_mode" = true;
    "browser.contentblocking.category" = "strict";

    "browser.formfill.enable" = false;

    # Disable search suggestions
    "browser.search.suggest.enabled" = false;
    "browser.urlbar.suggest.searches" = false;
    "browser.urlbar.suggest.quicksuggest.sponsored" = false;
    "browser.urlbar.suggest.quicksuggest.nonsponsored" = false;

    # Remove sponsored content
    "browser.newtabpage.activity-stream.showSponsored" = false;
    "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
    "browser.newtabpage.activity-stream.feeds.section.topstories" = false;

    # Reduce speculative network requests
    "browser.urlbar.speculativeConnect.enabled" = false;
    "network.prefetch-next" = false;
    "network.dns.disablePrefetch" = true;
    "network.http.speculative-parallel-limit" = 0;
  };

  mediaLabel = "Firefox Kitsune";
  mediaClass = "firefox-kitsune";

in
{
  imports = [
    ./profiles/main.nix
    ./profiles/kitsune.nix
  ];

  programs.firefox = {
    enable = true;
    package = pkgs.firefox.override {
      # Ship Noctalia's built-in host in Firefox's system manifest directory.
      nativeMessagingHosts = [
        (pkgs.writeTextDir "lib/mozilla/native-messaging-hosts/pywalfox.json" (
          builtins.toJSON {
            name = "pywalfox";
            description = "Noctalia Firefox theme native messaging host";
            path = lib.getExe config.programs.noctalia.package;
            type = "stdio";
            allowed_extensions = [ "pywalfox@frewacom.org" ];
          }
        ))
      ];
    };

    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DontCheckDefaultBrowser = true;

      AutofillAddressEnabled = false;
      AutofillCreditCardEnabled = false;

      OverrideFirstRunPage = "";
      OverridePostUpdatePage = "";

      DisablePocket = true;

      UserMessaging = {
        ExtensionRecommendations = false;
        FeatureRecommendations = false;
        MoreFromMozilla = false;
        SkipOnboarding = true;
        UrlbarInterventions = false;
      };

      # Force-install uBlock Origin in every profile.
      ExtensionSettings = {
        "uBlock0@raymondhill.net" = {
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          private_browsing = true;
        };
      };
    };
  };

  # Shared settings, merged into every profile.
  programs.firefox.profiles.main.settings = commonSettings // {
    "browser.taskbarTabs.enabled" = true;
  };
  programs.firefox.profiles.kitsune.settings = commonSettings;

  # Bootstrap only: Firefox owns the eventual native desktop ID and icon.
  xdg.desktopEntries.whatsapp-web = {
    name = "WhatsApp";
    genericName = "WhatsApp Web App";
    comment = "WhatsApp Web using the main Firefox profile";
    exec = "${config.programs.firefox.finalPackage}/bin/firefox -P main --taskbar-tab whatsapp --new-window https://web.whatsapp.com --container 0";
    icon = "whatsapp";
    terminal = false;
    startupNotify = true;
    categories = [
      "Network"
      "InstantMessaging"
    ];
  };

  # Dedicated Kitsune launcher.
  xdg.desktopEntries.firefox-kitsune = {
    name = mediaLabel;
    genericName = "Media Web Browser";
    comment = "Firefox with the Kitsune media profile";

    exec = "${config.programs.firefox.finalPackage}/bin/firefox -P kitsune --new-instance --class ${mediaClass} --name ${mediaClass} %U";

    icon = "${./icons/kitsune-firefox.png}";

    terminal = false;
    startupNotify = true;

    categories = [
      "Network"
      "WebBrowser"
    ];

    settings = {
      StartupWMClass = mediaClass;
    };
  };
}
