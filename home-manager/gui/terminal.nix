{ pkgs, ... }:
{
  programs.ghostty = {
    enable = true;
    package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;

    enableFishIntegration = true;
    settings = {
      # U+FE0F が付かないテキスト表示既定の絵文字 (✝ ❤ ☺ ✔ など) を
      # 内蔵のモノクロ Noto Emoji ではなくカラー絵文字フォントで描画させる
      font-codepoint-map = "U+2600-U+27BF=Noto Color Emoji";
    };
  };
}
