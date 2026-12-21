{ pkgs, ... }:
let
  # makemkv の libmmbd を libaacs / libbdplus として見せるための shim
  # KEYDB.cfg に鍵がない Blu-ray も makemkv の復号で VLC から直接再生できるようになる
  mmbd = pkgs.runCommand "libmmbd-shim" { } ''
    mkdir -p $out/lib
    # SONAME が libmmbd.so.0 なのでリンク時の解決用に本体も置く
    ln -s ${pkgs.makemkv}/lib/* $out/lib/
    for name in libaacs libbdplus; do
      ln -s ${pkgs.makemkv}/lib/libmmbd.so.0 $out/lib/$name.so.0
      ln -s ${pkgs.makemkv}/lib/libmmbd.so.0 $out/lib/$name.so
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
          --set MAKEMKVCON ${pkgs.makemkv}/bin/makemkvcon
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
