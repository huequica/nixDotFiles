{
  claude-desktop,
  config,
  pkgs,
  ...
}:
let
  # Claude Desktop は起動時に PATH を固定のリスト (/usr/bin, /run/current-system/sw/bin など) で
  # 上書きするため home-manager で入れたブラウザを見つけられない。
  # FHS 環境の /usr/bin に並ぶよう、targetPkgs にブラウザを追加する。
  browsers = [
    (import ./browser/vivaldi.nix pkgs)
  ]
  ++ pkgs.lib.optional config.programs.google-chrome.enable config.programs.google-chrome.finalPackage;

  claude-desktop-fhs =
    claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop-fhs.override
      {
        buildFHSEnv =
          args:
          pkgs.buildFHSEnv (
            args
            // {
              targetPkgs = p: (args.targetPkgs p) ++ browsers;
            }
          );
      };
in
{
  home.packages = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    claude-desktop-fhs
  ];
}
