{
  inputs,
  lib,
  ...
}:
let
  bitwardenId = "{446900e4-71c2-419f-a6a7-df9c091e268b}";
  browser = [ "zen-beta.desktop" ];
in
{
  den.aspects.desktop.apps.zen = {
    homeManager =
      {
        pkgs,
        service-endpoints,
        ...
      }:
      let
        vaultwardenEndpoint = lib.findFirst (
          e: e.service == "vaultwarden"
        ) (throw "vaultwarden endpoint not published") service-endpoints;
        missav-keep-playing = import ./_zen/extensions/missav-keep-playing/xpi.nix {
          inherit pkgs;
        };
      in
      {
        imports = [ inputs.zen-browser.homeModules.beta ];

        home.sessionVariables.BROWSER = "zen-beta";

        xdg.mimeApps.defaultApplications = {
          "text/html" = browser;
          "application/xhtml+xml" = browser;
          "application/pdf" = browser;
          "x-scheme-handler/http" = browser;
          "x-scheme-handler/https" = browser;
        };

        xdg.dataFile."icons/hicolor/scalable/apps/zen-beta.svg".source =
          "${pkgs.papirus-icon-theme}/share/icons/Papirus/64x64/apps/zen-browser.svg";

        programs.zen-browser = {
          enable = true;

          policies = {
            DisableTelemetry = true;
            DisableFirefoxStudies = true;
            DisablePocket = true;
            PasswordManagerEnabled = false;
            AutofillCreditCardEnabled = false;
            AutofillAddressEnabled = false;

            ExtensionSettings.${bitwardenId} = {
              installation_mode = "force_installed";
              install_url = "https://addons.mozilla.org/firefox/downloads/latest/bitwarden-password-manager/latest.xpi";
            };
            "3rdparty".Extensions.${bitwardenId}.environment.base = "https://${vaultwardenEndpoint.domain}";

            EnableTrackingProtection = {
              Value = true;
              Locked = false;
              Cryptomining = true;
              Fingerprinting = true;
            };
          };

          profiles.default = {
            userChrome = ''
              #import-button {
                display: none !important;
              }
            '';

            extensions.packages = [ missav-keep-playing ];

            settings = {
              "browser.tabs.warnOnClose" = false;
              "browser.tabs.closeWindowWithLastTab" = false;
              "browser.tabs.unloadOnLowMemory" = true;
              "browser.ctrlTab.sortByRecentlyUsed" = true;
              "browser.startup.page" = 3;
              "browser.toolbars.bookmarks.visibility" = "always";
              "browser.aboutConfig.showWarning" = false;
              "findbar.highlightAll" = true;

              "zen.view.use-single-toolbar" = false;
              "zen.view.compact.hide-toolbar" = false;
              "zen.workspaces.continue-where-left-off" = true;
              "zen.tab-unloader.enabled" = true;
              "zen.urlbar.behavior" = "float";

              "xpinstall.signatures.required" = false;

              "privacy.globalprivacycontrol.enabled" = true;
              "dom.security.https_only_mode" = true;

              "browser.urlbar.quicksuggest.enabled" = false;
              "browser.urlbar.suggest.quicksuggest.sponsored" = false;
              "browser.urlbar.suggest.quicksuggest.nonsponsored" = false;

              "permissions.default.desktop-notification" = 2;
              "dom.push.enabled" = false;
              "browser.download.useDownloadDir" = false;
              "widget.gtk.overlay-scrollbars.enabled" = false;
              "intl.accept_languages" = "ja,en-US,en";

              "browser.display.use_document_fonts" = 1;
              "font.name.serif.ja" = "Noto Serif";
              "font.name.sans-serif.ja" = "Noto Sans";
              "font.name.monospace.ja" = "JetBrainsMono Nerd Font";
              "font.default.ja" = "sans-serif";

              "font.name.serif.x-western" = "Noto Serif";
              "font.name.sans-serif.x-western" = "Inter";
              "font.name.monospace.x-western" = "JetBrainsMono Nerd Font";

              "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
            };

            mods = [
              "e122b5d9-d385-4bf8-9971-e137809097d0"
            ];
          };
        };
      };
  };
}
