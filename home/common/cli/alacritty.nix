{ ... }: {
  programs.alacritty = {
    enable = true;
    settings = {
      font = {
        normal = {
          family = "Iosevka";
        };
        size = 10;
      };
      window.padding = {
        x = 10;
        y = 10;
      };
      colors.primary = {
        background = "#111111";
        foreground = "#e0e0e0";
      };
    };
  };
}
