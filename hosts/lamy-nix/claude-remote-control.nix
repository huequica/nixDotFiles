{
  config,
  lib,
  pkgs,
  ...
}:
{
  systemd.user.tmpfiles.rules = [ "d %h/workspace - - - - -" ];

  systemd.user.services.claude-remote-control = {
    Unit = {
      Description = "Claude Code Remote Control";
      # ネットワーク断が続いても再試行を諦めない
      StartLimitIntervalSec = 0;
    };

    Service = {
      WorkingDirectory = "%h/workspace";
      # セッションから gh や cargo を使えるよう、ログインシェルの環境を引き継ぐ
      ExecStart = "${lib.getExe pkgs.fish} -l -c 'exec ${lib.getExe config.programs.claude-code.package} remote-control'";
      # 約 10 分ネットワークに届かないとプロセスが終了する
      Restart = "always";
      RestartSec = 30;
    };

    Install.WantedBy = [ "default.target" ];
  };
}
