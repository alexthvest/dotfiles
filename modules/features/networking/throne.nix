{
  flake.modules.nixos.throne =
    { config, pkgs, ... }:
    {
      programs.throne = {
        enable = true;
        tunMode.enable = true;
      };

      systemd.user.services.throne = {
        description = "Throne proxy manager";
        after = [ "niri.service" ];
        wantedBy = [ "graphical-session.target" ];
        partOf = [ "graphical-session.target" ];

        # Throne stores preferences and profiles together. Only manage the toggle.
        preStart = ''
          ${pkgs.python3}/bin/python3 - <<'PY'
          import os
          import sqlite3
          from pathlib import Path

          root = Path(os.getenv("XDG_CONFIG_HOME") or Path.home() / ".config")
          directory = root / "Throne" / "config"
          directory.mkdir(mode=0o700, parents=True, exist_ok=True)
          with sqlite3.connect(directory / "throne.db") as db:
              db.execute("CREATE TABLE IF NOT EXISTS settings (key TEXT PRIMARY KEY, value TEXT NOT NULL)")
              db.execute("INSERT OR REPLACE INTO settings (key, value) VALUES ('remember_enable', 'true')")
          PY
        '';

        serviceConfig.ExecStart = "${config.programs.throne.package}/bin/Throne -tray";
      };
    };
}
