{ username, ... }:
{
  nix-homebrew = {
    enable = true;
    user = username;
    enableRosetta = false;
    autoMigrate = true;
  };

  homebrew = {
    enable = true;
    onActivation.cleanup = "uninstall";

    taps = [
      "omacom/mac"
    ];

    brews = [
      "xcodegen"
      "cliclick"
    ];

    casks = [
      "vlc"
      "vivaldi"
      "scroll-reverser"
      "discord"
      "raycast"
      "1password"
      "azookey"
      "zed"
      "microsoft-teams"
      "obs"
      "claude"
      # macOS と並べて Omarchy をインストール・削除するためのインストーラー
      "omacom/mac/omarchy"
    ];
  };
}
