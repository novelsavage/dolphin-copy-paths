#!/bin/bash
# dolphin-copy-paths をインストールし、グローバルショートカットを登録する。
# 使い方: ./install.sh [ショートカット]   例: ./install.sh "Meta+Shift+C"（既定）
set -euo pipefail

SHORTCUT="${1:-Meta+Shift+C}"
SRC="$(cd "$(dirname "$0")" && pwd)"
BIN="$HOME/.local/bin/dolphin-copy-paths"
SERVICEMENU="$HOME/.local/share/kio/servicemenus/copy-full-paths.desktop"
LAUNCHER="$HOME/.local/share/applications/dolphin-copy-paths.desktop"

install -Dm755 "$SRC/dolphin-copy-paths" "$BIN"

mkdir -p "$(dirname "$SERVICEMENU")" "$(dirname "$LAUNCHER")"
cat > "$SERVICEMENU" <<EOF
[Desktop Entry]
Type=Service
MimeType=all/all;
X-KDE-Protocols=file
Actions=copyFullPaths

[Desktop Action copyFullPaths]
Name=フルパスをコピー
Icon=edit-copy
Exec=$BIN %F
EOF
chmod +x "$SERVICEMENU"

cat > "$LAUNCHER" <<EOF
[Desktop Entry]
Type=Application
Name=Dolphin: 選択ファイルのフルパスをコピー
Exec=$BIN
Icon=edit-copy
NoDisplay=true
X-KDE-GlobalAccel-CommandShortcut=true
EOF

kbuildsycoca6 >/dev/null 2>&1 || true

# kglobalaccel に D-Bus で登録する（設定ファイルを直接書くと反映されないため）
timeout 20 python3 - "$SHORTCUT" <<'EOF'
import sys
import dbus
from PyQt6.QtGui import QKeySequence

seq = QKeySequence(sys.argv[1])
if seq.isEmpty():
    sys.exit(f"ショートカットを解釈できません: {sys.argv[1]}")
key = seq[0].toCombined()

ga = dbus.Interface(dbus.SessionBus().get_object("org.kde.kglobalaccel", "/kglobalaccel"),
                    "org.kde.KGlobalAccel")
name = "Dolphin: 選択ファイルのフルパスをコピー"
aid = dbus.Array(["dolphin-copy-paths.desktop", "_launch", name, name], signature="s")

owner = list(ga.action(key, timeout=5))
if owner and owner[0] != "dolphin-copy-paths.desktop":
    sys.exit(f"{sys.argv[1]} は既に使われています: {owner[0]} / {owner[3] if len(owner) > 3 else owner[1]}")

ga.doRegister(aid, timeout=5)
keys = dbus.Array([dbus.Struct((dbus.Array([key, 0, 0, 0], signature="i"),), signature="ai")],
                  signature="(ai)")
ga.setShortcutKeys(aid, keys, dbus.UInt32(0x4), timeout=5)  # 0x4 = NoAutoloading
print(f"ショートカット {sys.argv[1]} を登録しました")
EOF

echo "インストールしました: $BIN"
