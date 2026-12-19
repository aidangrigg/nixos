# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  inputs,
  lib,
  config,
  pkgs,
  ...
}: {
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

    nixpkgs = {
    # You can add overlays here
    overlays = [
      # If you want to use overlays exported from other flakes:
      # neovim-nightly-overlay.overlays.default

      # Or define it inline, for example:
      # (final: prev: {
      #   hi = final.hello.overrideAttrs (oldAttrs: {
      #     patches = [ ./change-hello-to-hi.patch ];
      #   });
      # })
    ];
    # Configure your nixpkgs instance
    config = {
      # Disable if you don't want unfree packages
      allowUnfree = true;
    };
  };

  nix = let
    flakeInputs = lib.filterAttrs (_: lib.isType "flake") inputs;
  in {
    settings = {
      # Enable flakes and new 'nix' command
      experimental-features = [
        "nix-command"
        "flakes"
      ]
      # Opinionated: disable global registry
      flake-registry = "";
      # Workaround for https://github.com/NixOS/nix/issues/9574
      nix-path = config.nix.nixPath;
    };
    # Opinionated: disable channels
    channel.enable = false;

    # Opinionated: make flake registry and nix path match flake inputs
    registry = lib.mapAttrs (_: flake: {inherit flake;}) flakeInputs;
    nixPath = lib.mapAttrsToList (n: _: "${n}=flake:${n}") flakeInputs;
  };

  boot.initrd.luks.devices.root = {
    device = "/dev/sda2";
    preLVM = true;
  };

  # Use the systemd-boot EFI boot loader.
  boot.loader = {
    systemd-boot.enable = true;
    efi.canTouchEfiVariables = true;
  };

  networking = {
    hostName = "rathian";
    networkmanager.enable = true;
  };

  programs.nh = {
    enable = true;
  };

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # audio
  security.rtkit.enable = true; # Enable RealtimeKit for audio purposes

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  time.timeZone = "Australia/Sydney";
  programs.nix-ld.enable = true;

  xdg.portal = {
    enable = true;
    wlr.enable = true;
    config = {
      common = {
        default = "wlr";
      };
    };
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
    wlr.settings.screencast = {
      output_name = "eDP-1";
      chooser_type = "simple";
      chooser_cmd = "${pkgs.slurp}/bin/slurp -f %o -or";
    };
  };

  i18n = {
    defaultLocale = "en_AU.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_AU.UTF-8";
      LC_IDENTIFICATION = "en_AU.UTF-8";
      LC_MEASUREMENT = "en_AU.UTF-8";
      LC_MONETARY = "en_AU.UTF-8";
      LC_NAME = "en_AU.UTF-8";
      LC_NUMERIC = "en_AU.UTF-8";
      LC_PAPER = "en_AU.UTF-8";
      LC_TELEPHONE = "en_AU.UTF-8";
      LC_TIME = "en_AU.UTF-8";
    };
  };

  environment.systemPackages = (with pkgs; [
    firefox
    git
    htop
    vim
    wget
    which
    bluetuith
  ]);

  users.users.aidan = {
    createHome = true;
    extraGroups = ["wheel" "video" "audio" "disk" "networkmanager" "dialout"];
    group = "users";
    isNormalUser = true;
  };

  services.displayManager = {
    ly.enable = true;
    defaultSession = "none+xmonad";
  };

  services.upower.enable = true;

  # wm and dm
  services.xserver = {
    enable = true;
    xkb = {
      layout = "us";
      options = "ctrl:swapcaps";
      variant = "";
    };

    autoRepeatDelay = 250;
    autoRepeatInterval = 50;

    dpi = 96;

    windowManager.xmonad = {
      enable = true;
    };
  };

  # screen lock
  programs.i3lock = {
    enable = true;
    package = pkgs.i3lock-fancy-rapid;
  };

  programs.dconf.enable = true;

  services.libinput.mouse.accelProfile = "flat";

  programs.git = {
    enable = true;
    prompt.enable = true;
  };

  networking.enableIPv6 = true;

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [  ];
    allowedUDPPorts = [  ];
    allowedTCPPortRanges = [ { from = 16571; to = 16604; } ];
    allowedUDPPortRanges = [ { from = 16571; to = 16604; } ];
  };

  services.tailscale.enable = true;

  # Enable CUPS to print documents.
  services.printing.enable = true;

  services.tlp.enable = true;

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "24.05"; # Did you read the comment?
}

