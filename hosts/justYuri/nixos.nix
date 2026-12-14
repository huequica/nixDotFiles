{
  config,
  pkgs,
  username,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix

    ../../modules/core
    ../../modules/desktop
    ../../modules/bluetooth
    ../../modules/fingerprint
  ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # makemkv が光学ドライブを /dev/sg* 経由で扱うために必要
  boot.kernelModules = [ "sg" ];

  programs.fish.enable = true;
  users.users."${username}" = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [
      "networkmanager"
      "wheel"
      "audio"
      "video"
      "docker"
      "cdrom"
    ];
  };

  services.xserver.xkb = {
    layout = "jp";
    variant = "";
  };

  # DONT TOUCH THIS
  system.stateVersion = "24.05";
}
