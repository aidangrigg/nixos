{
  services.syncthing = {
    enable = true;
    openDefaultPorts = true;

    user = "aidan";
    configDir = "/home/aidan/.config/syncthing";

    settings = {
      devices = {
        "phone" = { id = "G37LSOA-KN5CZ6R-H4CQB4L-2HBU7L4-ZL5R5X2-CTP3P5A-UJB77CI-IGOHJQU"; };
        "eink" = { id = "KMZ6USV-MWHW2HM-NT4XZY3-7IMMGST-U6RCNL5-ZNEI2X6-HFQYHH7-JTWMJAK"; };
      };

      folders = {
        "general" = {
          path = "/home/aidan/sync";
          devices = [ "phone" ];
        };
        "books" = {
          path = "/home/aidan/media/books";
          devices = [ "phone" "eink" ];
        };
      };
    };
  };
}
