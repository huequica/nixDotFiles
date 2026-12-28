{ lib, modulesPath, ... }:
{
  imports = [ "${modulesPath}/virtualisation/proxmox-lxc.nix" ];

  proxmoxLXC.manageHostName = true;

  # アドレスは Proxmox が生成する systemd-networkd の設定から受け取る
  networking.networkmanager.enable = lib.mkForce false;

  # 非特権コンテナの ID は 65536 個までで、rootless 用の subuid を割り当てられない
  virtualisation.docker.rootless.enable = lib.mkForce false;

  services.openssh.settings = {
    PasswordAuthentication = false;
    KbdInteractiveAuthentication = false;
    PermitRootLogin = "prohibit-password";
  };
}
