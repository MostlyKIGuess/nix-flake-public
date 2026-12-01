{ pkgs, ... }:
let
  papirusApps = "${pkgs.papirus-icon-theme}/share/icons/Papirus/128x128/apps";
  # Web apps open in the main Brave profile so they share one browser process
  # with normal browsing.
  webapp = url: "brave --app=${url}";
in
{
  xdg.desktopEntries = {
    whatsapp = {
      name = "WhatsApp";
      exec = webapp "https://web.whatsapp.com";
      icon = "${papirusApps}/whatsapp.svg";
      categories = [ "Network" "InstantMessaging" ];
      settings.StartupWMClass = "brave-web.whatsapp.com__-Default";
    };

    rrc-zulip = {
      name = "RRC Zulip";
      exec = webapp "https://rrc-iiith.zulipchat.com";
      icon = "${papirusApps}/zulip.svg";
      categories = [ "Network" "InstantMessaging" ];
      settings.StartupWMClass = "brave-rrc-iiith.zulipchat.com__-Default";
    };
  };
}
