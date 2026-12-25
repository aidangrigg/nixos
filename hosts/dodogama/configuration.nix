{ inputs, lib, config, pkgs, ... }: {
  imports = [
    ./hardware-configuration.nix
    ../common/global
    ../common/users/aidan
  ];

  nix.settings.trusted-users = [ "root" "aidan" ];

  networking = {
    hostName = "dodogama";
    networkmanager = {
      enable = true;
    };
    firewall = {
      allowedTCPPorts = [ ];
      allowedUDPPorts = [ ];
    };
  };

  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = false;
    };
  };

  environment.systemPackages = (with pkgs; [
    htop
    vim
    wget
    which
  ]);

  system.stateVersion = "26.11";
}
