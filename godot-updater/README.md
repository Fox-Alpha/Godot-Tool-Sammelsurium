# godot-updater

Bash-Skript zum automatischen Herunterladen und Installieren der aktuellen Godot-Engine von GitHub Releases.

## Funktionen

- Ermittelt automatisch die neueste Version via GitHub API
- Unterstützt `stable`, `rc`, `beta` und `dev` Channels
- Lädt das Linux-Binary herunter und entpackt es in den konfigurierten Pfad
- Setzt Symlinks in `~/.local/bin/` für schnellen Zugriff
- Aktualisiert die lokale Versionsvariable im Skript selbst
- Sendet eine Desktop-Benachrichtigung nach erfolgreichem Download (KDE/Wayland/X11)

## Abhängigkeiten

```bash
# Debian/Ubuntu
sudo apt install curl unzip jq libnotify-bin
```

`libnotify-bin` stellt `notify-send` bereit. Alternativ wird `kdialog` verwendet, falls vorhanden.

## Verwendung

```bash
# Stabile Version aktualisieren (Standard)
./godot-updater.sh

# Pre-Release Channel
./godot-updater.sh rc
./godot-updater.sh beta
./godot-updater.sh dev
```

Nach dem Download sind folgende Symlinks gesetzt:

| Symlink                  | Ziel                          |
|--------------------------|-------------------------------|
| `~/.local/bin/godot`     | Stable Binary                 |
| `~/.local/bin/gd4`       | Stable Binary                 |
| `~/.local/bin/gd4nxt`    | Pre-Release Binary            |
| `~/.local/bin/export_builder` | export_builder.sh        |
| `~/.local/bin/gitchggen` | generate_changelog.sh         |

## Konfiguration

Die Installationspfade und Tool-Pfade sind direkt im Skript als Variablen definiert:

```bash
GODOT_VERSION="4.6.2-stable"   # wird automatisch aktualisiert
STABLE_DIR="/pfad/zu/godot-stable"
PRERELEASE_DIR="/pfad/zu/godot-next"
```

## Automatische Ausführung mit systemd (wöchentlich)

Die mitgelieferten Unit-Dateien richten einen wöchentlichen User-Timer ein.

### Voraussetzung

Die Dateien liegen unter:
```
~/.config/systemd/user/godot-updater.service
~/.config/systemd/user/godot-updater.timer
```

### Timer aktivieren

```bash
systemctl --user daemon-reload
systemctl --user enable --now godot-updater.timer
```

### Status prüfen

```bash
# Timer-Status und nächste Ausführung
systemctl --user status godot-updater.timer

# Logs des letzten Laufs
journalctl --user -u godot-updater.service
```

### Timer deaktivieren

```bash
systemctl --user disable --now godot-updater.timer
```

### Manuell ausführen (ohne Wartezeit)

```bash
systemctl --user start godot-updater.service
```

> **Hinweis:** `Persistent=true` im Timer sorgt dafür, dass ein verpasster Lauf (z. B. PC war ausgeschaltet) beim nächsten Start nachgeholt wird. Der Timer feuert standardmäßig jeden Montag um 00:00.
