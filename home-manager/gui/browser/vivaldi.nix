# browser/default.nix と claude-desktop.nix で同じ vivaldi を使うため、ビルド定義をここに切り出している
pkgs:
pkgs.vivaldi.overrideAttrs (oldAttrs: {
  dontWrapQtApps = false;
  dontPatchELF = true;
  nativeBuildInputs = oldAttrs.nativeBuildInputs ++ [ pkgs.kdePackages.wrapQtAppsHook ];
})
