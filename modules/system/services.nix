{ config, pkgs, ... }:
{
  # Cloudflare WARP tray icon: register the package's own user unit, then enable it
  systemd.packages = [ config.services.cloudflare-warp.package ];
  systemd.user.services.warp-taskbar.wantedBy = [ "graphical-session.target" ];

  # Services to start
  services = {
    libinput.enable = true; # Input Handling
    fstrim.enable = true; # SSD Optimizer
    gvfs.enable = true; # For Mounting USB & More
    openssh = {
      enable = true; # Enable SSH
      openFirewall = false;
    };
    blueman.enable = false; # Bluetooth Support
    tumbler.enable = true; # Image/video preview
    gnome.gnome-keyring.enable = true;
    upower.enable = true; # Power management (required for DMS battery monitoring)
    usbmuxd.enable = true;
    udisks2.enable = true;
    cloudflare-warp.enable = true;

    scx-loader = {
      enable = true;
      config.default_sched = "scx_lavd";
    };
    ananicy = {
      enable = true;
      package = pkgs.ananicy-cpp;
      rulesProvider = pkgs.ananicy-rules-cachyos;
    };

    smartd = {
      enable = true;
      autodetect = true;
    };
    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      wireplumber.enable = true; # Enable WirePlumber session manager
    };
  };
}
