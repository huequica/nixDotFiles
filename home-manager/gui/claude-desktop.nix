{ claude-desktop, pkgs, ... }:
{
  home.packages = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop-fhs
  ];
}
