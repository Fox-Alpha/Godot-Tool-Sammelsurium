# generate_changelog.sh

Bash-Script zur automatischen Generierung eines Markdown-Changelogs aus der Git-Historie.  
Die Commits werden nach Datum gruppiert und innerhalb jedes Datums nach Typ sortiert.

## Voraussetzungen

- Bash
- Python 3
- Git-Repository (das Script muss innerhalb eines Repos ausgeführt werden)

## Usage

```bash
./generate_changelog.sh [Pfad/zu/Datei_oder_Verzeichnis] [Ziel/CHANGELOG.md]
```

### Parameter

| Parameter | Beschreibung | Standard |
|---|---|---|
| `$1` (optional) | Pfad zu einer Datei oder einem Verzeichnis, oder `-` als Platzhalter für das gesamte Repo (nützlich wenn nur `$2` gesetzt werden soll). Wird nichts angegeben, werden alle Commits im Repository berücksichtigt. | *(kein Filter — gesamtes Repo)* |
| `$2` (optional) | Ausgabepfad für die generierte Markdown-Datei. | Abhängig von `$1` — siehe Tabelle unten |

### Standard-Ausgabepfade

| Aufruf | Ausgabepfad |
|---|---|
| Kein Argument | `../docs/CHANGELOG.md` |
| `-` (Platzhalter) | `../docs/CHANGELOG.md` |
| Verzeichnis `foo/` | `../docs/CHANGELOG_foo.md` |
| Datei `bar.sh` | `../docs/CHANGELOG_bar.md` |

> Die Pfade sind relativ zum Verzeichnis, aus dem das Script aufgerufen wird.

## Commit-Typen und Sortierung

Die Ausgabe sortiert Commits innerhalb eines Datums nach folgendem Schema (entsprechend dem [Git Styleguide](../styleguides/git.md)):

`Add` → `Fix` → `Upd` → `Chg` → `Del` → `Docs` → `Ref` → `Mve` → `Rem` → `Ren` → sonstige

Commits, die keinem dieser Typen zugeordnet werden können, erscheinen am Ende jedes Datumsblocks.

## Beispiele

### 1. Gesamtes Repository (kein Argument)

```bash
cd /mein/projekt
bash tools/generate_changelog.sh
```

Erzeugt: `../docs/CHANGELOG.md` mit allen Commits des Repos.

---

### 2. Nur ein Unterverzeichnis

```bash
cd /mein/projekt
bash tools/generate_changelog.sh src/player/
```

Erzeugt: `../docs/CHANGELOG_player.md` mit allen Commits, die Dateien in `src/player/` betreffen.

---

### 3. Nur eine bestimmte Datei

```bash
cd /mein/projekt
bash tools/generate_changelog.sh src/player/player.gd
```

Erzeugt: `../docs/CHANGELOG_player.md` mit allen Commits, die `player.gd` betreffen.

---

### 4. Gesamtes Repository mit benutzerdefiniertem Ausgabepfad

```bash
cd /mein/projekt
bash tools/generate_changelog.sh - releases/CHANGELOG_v1.0.md
```

Das `-` steht als Platzhalter für "alle Dateien im Repo" und ermöglicht so die Angabe eines eigenen Ausgabepfads ohne einen Filter zu setzen.

---

### 5. Benutzerdefinierter Ausgabepfad

```bash
cd /mein/projekt
bash tools/generate_changelog.sh src/player/ docs/changelogs/player_history.md
```

Erzeugt: `docs/changelogs/player_history.md` — das Verzeichnis wird automatisch angelegt, falls es noch nicht existiert.

## Ausgabe-Format

```markdown
# Changelog für src/player/

Die folgenden Einträge wurden automatisch aus der Git-Historie generiert. ...

## 2026-04-19

- Add: initial player movement system [a1b2c3d](https://github.com/.../commit/a1b2c3d)
- Fix: collision not detected on steep slopes [d4e5f6a](...)
- Upd: rework jump parameters for Godot 4.3 [...]
- Chg: increase default speed from 200 to 250 [...]
```

Links zu Commits werden automatisch generiert, wenn eine Remote-URL konfiguriert ist (`git remote get-url origin`).
