#!/bin/bash

# GitHub Releases API: https://api.github.com/repos/godotengine/godot/releases/latest
# Godot Downloads:     https://github.com/godotengine/godot/releases

# Letzte bekannte stable-Version (wird automatisch aktualisiert)
GODOT_VERSION="4.6.2-stable"

# Installationspfade
STABLE_DIR="/home/buckdi/Projekte/godot/engine/godot-4.6_stable"
PRERELEASE_DIR="/home/buckdi/Projekte/godot/engine/godot-4-next"

# Weitere Tool-Links
EXPORT_BUILDER="/home/buckdi/Projekte/godot/godot-tool-sammelsurium/export_builder/export_builder.sh"
CHANGELOG_GEN="/home/buckdi/Projekte/godot/godot-tool-sammelsurium/changelog_generator/generate_changelog.sh"

# ---------------------------------------------------------------------------
# Hilfsfunktionen
# ---------------------------------------------------------------------------

check_deps() {
    local missing=0
    for cmd in curl unzip jq; do
        if ! command -v "$cmd" &>/dev/null; then
            echo "Fehler: '$cmd' ist nicht installiert." >&2
            missing=1
        fi
    done
    [[ $missing -eq 1 ]] && exit 1
}

has_graphical_session() {
    [[ -n "$DISPLAY" || -n "$WAYLAND_DISPLAY" ]]
}

send_desktop_notification() {
    local title="$1"
    local message="$2"

    if ! has_graphical_session; then
        return 0
    fi

    if command -v notify-send &>/dev/null; then
        notify-send "$title" "$message"
        return 0
    fi

    if command -v kdialog &>/dev/null; then
        kdialog --title "$title" --passivepopup "$message" 5 >/dev/null 2>&1 &
        return 0
    fi

    return 0
}

create_link() {
    local src="$1"
    local dst="$2"
    if [ ! -e "$src" ]; then
        echo "Warnung: Quelle nicht gefunden, Link wird übersprungen: $src" >&2
        return 1
    fi
    if [ -L "$dst" ] && [ "$(readlink -f "$dst")" = "$(readlink -f "$src")" ]; then
        echo "Bereits aktuell: $dst"
    else
        mkdir -p "$(dirname "$dst")"
        ln -sf "$src" "$dst"
        echo "Erstellt/Aktualisiert: $dst -> $src"
    fi
}

get_latest_stable() {
    curl -fsSL "https://api.github.com/repos/godotengine/godot/releases/latest" \
        | jq -r '.tag_name'
}

get_latest_prerelease() {
    local channel="$1"  # rc | beta | dev
    curl -fsSL "https://api.github.com/repos/godotengine/godot/releases" \
        | jq -r --arg ch "-${channel}" '[.[] | select(.tag_name | contains($ch))] | first | .tag_name'
}

get_asset_url() {
    local tag="$1"
    curl -fsSL "https://api.github.com/repos/godotengine/godot/releases/tags/${tag}" \
        | jq -r '.assets[] | select(.name | test("linux\\.x86_64\\.zip$")) | .browser_download_url'
}

download_and_extract() {
    local url="$1"
    local dest_dir="$2"
    local version_label="$3"
    local tmpdir
    tmpdir="$(mktemp -d)"
    echo "Lade herunter: $url"
    if ! curl -fSL --progress-bar -o "${tmpdir}/godot.zip" "$url"; then
        echo "Fehler: Download fehlgeschlagen." >&2
        rm -rf "$tmpdir"
        return 1
    fi
    echo "Entpacke nach: $dest_dir"
    mkdir -p "$dest_dir"
    unzip -n "${tmpdir}/godot.zip" -d "$dest_dir"
    rm -rf "$tmpdir"

    send_desktop_notification "Godot Download fertig" "${version_label} wurde nach ${dest_dir} entpackt."
}

selfupdate_version() {
    local new_version="$1"
    local script_path
    script_path="$(readlink -f "$0")"
    sed -i "s/^GODOT_VERSION=\".*\"/GODOT_VERSION=\"${new_version}\"/" "$script_path"
    echo "Script aktualisiert: GODOT_VERSION=\"${new_version}\""
}

# ---------------------------------------------------------------------------
# Channel-Auswahl
# ---------------------------------------------------------------------------

CHANNEL="${1:-stable}"

case "$CHANNEL" in
    stable|rc|beta|dev) ;;
    *)
        echo "Fehler: Ungültiger Channel '${CHANNEL}'. Erlaubt: stable, rc, beta, dev" >&2
        echo "Verwendung: $(basename "$0") [stable|rc|beta|dev]" >&2
        exit 1
        ;;
esac

# ---------------------------------------------------------------------------
# Abhängigkeiten
# ---------------------------------------------------------------------------

check_deps

# ---------------------------------------------------------------------------
# Stabile Version
# ---------------------------------------------------------------------------

if [[ "$CHANNEL" == "stable" ]]; then
    echo "=== Channel: stable ==="
    LATEST_VERSION="$(get_latest_stable)"
    if [[ -z "$LATEST_VERSION" || "$LATEST_VERSION" == "null" ]]; then
        echo "Fehler: Konnte aktuelle stable-Version nicht ermitteln." >&2
        exit 1
    fi
    echo "Neueste stable-Version: $LATEST_VERSION"

    STABLE_BIN="${STABLE_DIR}/Godot_v${LATEST_VERSION}_linux.x86_64"

    if [[ -f "$STABLE_BIN" ]]; then
        echo "Binary bereits vorhanden: $STABLE_BIN"
    else
        echo "Neue Version verfügbar: $LATEST_VERSION (lokal: $GODOT_VERSION)"
        ASSET_URL="$(get_asset_url "$LATEST_VERSION")"
        if [[ -z "$ASSET_URL" || "$ASSET_URL" == "null" ]]; then
            echo "Fehler: Download-URL nicht gefunden für $LATEST_VERSION." >&2
            exit 1
        fi
        download_and_extract "$ASSET_URL" "$STABLE_DIR" "$LATEST_VERSION"
        chmod +x "$STABLE_BIN"
        selfupdate_version "$LATEST_VERSION"
    fi

    create_link "$STABLE_BIN"   ~/.local/bin/gd4
    create_link "$STABLE_BIN"   ~/.local/bin/godot

# ---------------------------------------------------------------------------
# Pre-Release (rc / beta / dev)
# ---------------------------------------------------------------------------

else
    echo "=== Channel: ${CHANNEL} ==="
    LATEST_VERSION="$(get_latest_prerelease "$CHANNEL")"
    if [[ -z "$LATEST_VERSION" || "$LATEST_VERSION" == "null" ]]; then
        echo "Fehler: Keine ${CHANNEL}-Version gefunden." >&2
        exit 1
    fi
    echo "Neueste ${CHANNEL}-Version: $LATEST_VERSION"

    PRERELEASE_BIN="${PRERELEASE_DIR}/Godot_v${LATEST_VERSION}_linux.x86_64"

    if [[ -f "$PRERELEASE_BIN" ]]; then
        echo "Binary bereits vorhanden: $PRERELEASE_BIN"
    else
        ASSET_URL="$(get_asset_url "$LATEST_VERSION")"
        if [[ -z "$ASSET_URL" || "$ASSET_URL" == "null" ]]; then
            echo "Fehler: Download-URL nicht gefunden für $LATEST_VERSION." >&2
            exit 1
        fi
        download_and_extract "$ASSET_URL" "$PRERELEASE_DIR" "$LATEST_VERSION"
        chmod +x "$PRERELEASE_BIN"
    fi

    create_link "$PRERELEASE_BIN" ~/.local/bin/gd4nxt
fi

# ---------------------------------------------------------------------------
# Gemeinsame Tool-Links (immer setzen)
# ---------------------------------------------------------------------------

create_link "$EXPORT_BUILDER" ~/.local/bin/export_builder
create_link "$CHANGELOG_GEN"  ~/.local/bin/gitchggen

echo "Fertig."
