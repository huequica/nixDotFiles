{ pkgs, ... }:
let
  # nixpkgs の 2.0.0 はドライブ検出で CPU を食い続けて先に進まないため 2.1.0 に上げる
  makemkv = pkgs.makemkv.overrideAttrs (
    finalAttrs: prev: {
      version = "2.1.0";
      passthru = prev.passthru // {
        srcs = {
          bin = pkgs.fetchurl {
            urls = [
              "https://www.makemkv.com/download/makemkv-bin-${finalAttrs.version}.tar.gz"
              "https://www.makemkv.com/download/old/makemkv-bin-${finalAttrs.version}.tar.gz"
            ];
            hash = "sha256-T4udI7ymchGT+vZb6IrPoCUTp6aDy03q+HzxcXDFG3k=";
          };
          oss = pkgs.fetchurl {
            urls = [
              "https://www.makemkv.com/download/makemkv-oss-${finalAttrs.version}.tar.gz"
              "https://www.makemkv.com/download/old/makemkv-oss-${finalAttrs.version}.tar.gz"
            ];
            hash = "sha256-NSEj5HAwskRYF5APRVOUCTXpc0kIMeW64Q3HJJA/MWE=";
          };
        };
      };
    }
  );
  # makemkv の libmmbd を libaacs / libbdplus として見せるための shim
  # KEYDB.cfg に鍵がない Blu-ray も makemkv の復号で VLC から直接再生できるようになる
  mmbd = pkgs.runCommand "libmmbd-shim" { } ''
    mkdir -p $out/lib
    # SONAME が libmmbd.so.0 なのでリンク時の解決用に本体も置く
    ln -s ${makemkv}/lib/* $out/lib/
    for name in libaacs libbdplus; do
      ln -s ${makemkv}/lib/libmmbd.so.0 $out/lib/$name.so.0
      ln -s ${makemkv}/lib/libmmbd.so.0 $out/lib/$name.so
    done
  '';
  # pkgs.libbluray-full と同じ構成で libaacs / libbdplus だけ差し替える
  libbluray-mmbd = pkgs.libbluray.override {
    withAACS = true;
    withBDplus = true;
    withJava = true;
    libaacs = mmbd;
    libbdplus = mmbd;
  };
  # VLC 本体を再ビルドしないよう、 LD_LIBRARY_PATH で libbluray だけ差し替える
  # libmmbd は makemkvcon を PATH ではなく /usr/bin などから探すので MAKEMKVCON で場所を教える
  vlc = pkgs.symlinkJoin {
    name = "vlc-mmbd";
    paths = [ pkgs.vlc ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      for bin in $out/bin/{vlc,cvlc,nvlc,qvlc,rvlc,svlc}; do
        [ -e "$bin" ] || continue
        wrapProgram "$bin" \
          --prefix LD_LIBRARY_PATH : ${libbluray-mmbd}/lib \
          --set MAKEMKVCON ${makemkv}/bin/makemkvcon
      done
      # vlc.desktop の Exec / TryExec は元の vlc を絶対パスで指しているため、
      # そのままだとランチャーから起動したときにラッパーを経由しない
      desktop=$out/share/applications/vlc.desktop
      if [ -L "$desktop" ]; then
        rm "$desktop"
        sed "s|${pkgs.vlc}/bin/vlc|$out/bin/vlc|g" ${pkgs.vlc}/share/applications/vlc.desktop > "$desktop"
      fi
    '';
  };
in
{
  # vlc は darwin 未対応のため mac では homebrew cask を利用する (hosts/huequica-m-darwin/darwin.nix)
  home.packages =
    with pkgs;
    [
      pear-desktop
    ]
    ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
      vlc
      makemkv
    ];
}
