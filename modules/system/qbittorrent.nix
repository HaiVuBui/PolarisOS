{
  config,
  lib,
  username,
  ...
}:
let
  desktopPeerPort = 42195; # desktop qBittorrent (modules/home/applications.nix), Session\Port
in
lib.mkMerge [
  {
    # Incoming peers for the desktop app (TCP + uTP/UDP)
    networking.firewall.allowedTCPPorts = [ desktopPeerPort ];
    networking.firewall.allowedUDPPorts = [ desktopPeerPort ];
  }

  (lib.mkIf config.polaris.features.qbittorrent {
    services.qbittorrent = {
      enable = true;
      webuiPort = 8080;
      torrentingPort = 1441;
      serverConfig = {
        LegalNotice.Accepted = true;
        Preferences.WebUI = {
          Username = username;
          Password_PBKDF2 = "@ByteArray(4r3KsT46LcdyfVR2UdqaXQ==:YMH01VI7bcb3Ml6M7FTUIrEVgQJz0sKNXJ988njKBM9LnwkEfWHZSFSY2NFsbviPMP9UJH81P2W3i838hioIKw==)";
        };
      };
    };

    # Incoming peers (TCP + uTP/UDP); the module's openFirewall is TCP-only and also exposes the WebUI
    networking.firewall.allowedTCPPorts = [ config.services.qbittorrent.torrentingPort ];
    networking.firewall.allowedUDPPorts = [ config.services.qbittorrent.torrentingPort ];
  })
]
