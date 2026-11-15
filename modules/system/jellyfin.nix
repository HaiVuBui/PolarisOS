{ config, lib, ... }:
lib.mkIf config.polaris.features.jellyfin {
  services.jellyfin.enable = true;

  # GPU access for hardware transcoding
  users.users.jellyfin.extraGroups = [
    "video"
    "render"
  ];
}
