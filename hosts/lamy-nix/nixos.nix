{ pkgs, username, ... }:
let
  sshKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF94kAj0VX+nU9O01JQri5aZ1XMGb5QmehH57xUSHhsY Develop SSH Key:v2"
  ];
in
{
  imports = [
    ../../modules/core
    ../../modules/lxc
  ];

  # Proxmox の --nameserver は NixOS のコンテナに反映されない
  networking.nameservers = [ "192.168.100.1" ];

  programs.fish.enable = true;
  users.users."${username}" = {
    isNormalUser = true;
    # ログインしていなくても claude-remote-control を動かす
    linger = true;
    shell = pkgs.fish;
    extraGroups = [
      "wheel"
      "docker"
    ];
    openssh.authorizedKeys.keys = sshKeys;
  };

  # nixos-rebuild --target-host で root として反映するため
  users.users.root.openssh.authorizedKeys.keys = sshKeys;

  # DONT TOUCH THIS
  system.stateVersion = "27.05";
}
