pkgs:
pkgs.vivaldi.overrideAttrs (oldAttrs: {
  dontWrapQtApps = false;
  dontPatchELF = true;
  nativeBuildInputs = oldAttrs.nativeBuildInputs ++ [ pkgs.kdePackages.wrapQtAppsHook ];

  # nixpkgs の desktop ファイルは `Exec=vivaldi` で、起動元の PATH から vivaldi を探す。
  # Claude Desktop は起動時に PATH を固定のリストで上書きするため、そこから KDE (KIO) 経由で
  # URL を開くと vivaldi が見つからない。どの PATH からでも起動できるよう絶対パスにする。
  postInstall = (oldAttrs.postInstall or "") + ''
    substituteInPlace "$out"/share/applications/*.desktop \
      --replace-fail 'Exec=vivaldi' "Exec=$out/bin/vivaldi"
  '';
})
