#!/bin/bash
# dolphin-copy-paths とショートカット登録を取り除く。
set -euo pipefail

timeout 20 python3 - <<'EOF' || echo "ショートカットの解除に失敗しました（システム設定から削除してください）"
import dbus
ga = dbus.Interface(dbus.SessionBus().get_object("org.kde.kglobalaccel", "/kglobalaccel"),
                    "org.kde.KGlobalAccel")
ga.unregister("dolphin-copy-paths.desktop", "_launch", timeout=5)
print("ショートカットを解除しました")
EOF

rm -f "$HOME/.local/bin/dolphin-copy-paths" \
      "$HOME/.local/share/kio/servicemenus/copy-full-paths.desktop" \
      "$HOME/.local/share/applications/dolphin-copy-paths.desktop"
kbuildsycoca6 >/dev/null 2>&1 || true
echo "アンインストールしました"
