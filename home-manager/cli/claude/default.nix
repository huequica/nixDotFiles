{ pkgs, ... }:
{
  programs.claude-code = {
    enable = true;
    package = pkgs.claude-code;
    context = ./GLOBAL.md;
  };

  home.file.".claude/characters".source = ./characters;
}
