{ config, lib, ... }:
let
  homeLan = "192.168.1.0/24";
in
{
  networking.firewall = {
    enable = true;
    trustedInterfaces = [ "tailscale0" ];
    allowedTCPPorts = lib.optionals config.polaris.features.jellyfin [ 8096 ];
    allowedTCPPortRanges = lib.mkForce [ ];
    allowedUDPPortRanges = lib.mkForce [ ];

    # Trust the home LAN (LAN co-op games, discovery broadcasts)
    extraCommands = ''
      iptables -A nixos-fw -s ${homeLan} -j nixos-fw-accept
    '';
    extraStopCommands = ''
      iptables -D nixos-fw -s ${homeLan} -j nixos-fw-accept || true
    '';
  };
}
