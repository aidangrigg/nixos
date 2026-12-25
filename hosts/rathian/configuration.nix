{inputs, lib, config, pkgs, ...}: {
  imports = [
    ./hardware-configuration.nix

    ../common/pipewire.nix
    ../common/syncthing.nix
    ../common/global
    ../common/desktop/xmonad

    ../common/hardware/cups.nix
    ../common/hardware/wireless.nix

    ../common/users/aidan
  ];

  networking = {
    hostName = "rathian";
    networkmanager.enable = true;
    enableIPv6 = true;
    firewall = {
      enable = true;
      allowedTCPPorts = [  ];
      allowedUDPPorts = [  ];
      allowedTCPPortRanges = [ { from = 16571; to = 16604; } ];
      allowedUDPPortRanges = [ { from = 16571; to = 16604; } ];
    };
  };

  environment.systemPackages = (with pkgs; [
    htop
    vim
    wget
    which
    borgbackup
  ]);

  services.upower.enable = true;
  services.tlp.enable = true;
  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;

  services.tailscale.enable = true;

  system.stateVersion = "24.05";
}

