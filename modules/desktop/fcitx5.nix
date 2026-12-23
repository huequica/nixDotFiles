{ inputs, pkgs, ... }:
{
  nixpkgs.overlays = [ inputs.meltype.overlays.default ];

  i18n.inputMethod = {
    type = "fcitx5";
    enable = true;
    fcitx5.waylandFrontend = true;

    fcitx5.addons = with pkgs; [
      fcitx5-meltype
      fcitx5-mozc
      fcitx5-gtk
      fcitx5-skk
    ];
  };
}
