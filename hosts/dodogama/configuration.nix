{ inputs, lib, config, pkgs, ... }: {
  imports = [
    ./hardware-configuration.nix
    ../common/global
    ../common/users/aidan
  ];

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
      PasswordAuthentication = true;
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
