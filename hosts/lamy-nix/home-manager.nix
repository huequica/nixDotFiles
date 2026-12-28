{ lib, ... }:
{
  imports = [
    ../../home-manager/cli
    ./claude-remote-control.nix
  ];

  # 1Password がないため、agent とコミット署名を使わない
  programs.ssh.settings."*".IdentityAgent = lib.mkForce null;
  programs.git.settings = {
    "gpg \"ssh\"".program = lib.mkForce "ssh-keygen";
    commit.gpgsign = lib.mkForce false;
  };
}
