# dolphin-copy-paths

KDE Dolphin で選択したファイルのフルパスを、まとめてクリップボードにコピーするスクリプトです。

Dolphin 標準の「場所をコピー」（Ctrl+Alt+C）は、複数選択しても先頭の 1 件しかコピーしません。
このスクリプトを使うと、選択したすべてのファイルのパスが 1 行に 1 件ずつコピーされます。
Windows エクスプローラーの「パスのコピー」（Ctrl+Shift+C）に近い使い方ができます。

```
/home/user/Documents/report.pdf
/home/user/Documents/写真 1.jpg
```

## 使い方

| 操作 | 動作 |
|---|---|
| **Meta+Shift+C** | 前面の Dolphin で選択中のファイルのパスをコピーする |
| 右クリック →「フルパスをコピー」 | 右クリックしたファイルのパスをコピーする |

Meta は Windows キーです。
コピーすると「パスをコピー」という通知が出ます。

## インストール

```bash
git clone https://github.com/novelsavage/dolphin-copy-paths.git
cd dolphin-copy-paths
./install.sh
```

別のキーに割り当てるときは、キーを引数で指定します。

```bash
./install.sh "Meta+Alt+C"
```

指定したキーが既に別の機能に使われているときは、登録せずに終了します。
Ctrl+Shift+C はグローバルショートカットになるため、ターミナルやブラウザなど、ほかのアプリの Ctrl+Shift+C が使えなくなります。

アンインストールは `./uninstall.sh` です。

## 動作環境

- KDE Plasma 6（Wayland で確認。Dolphin 25.12.3 / Plasma 6.6.7）
- Klipper（Plasma 標準のクリップボード管理）が動いていること
- `qdbus6`、`python3`、`python3-dbus`、`python3-pyqt6`（PyQt6 はインストール時のキー名の解釈にだけ使います）

## 仕組み

Dolphin の右クリックメニューに追加した項目には、キーボードショートカットを割り当てられません。
そのため、ショートカットでは次の手順でパスを取り出します。

1. D-Bus で Dolphin のウィンドウを調べ、前面にあるウィンドウを見つける
2. そのウィンドウにコピー操作（Ctrl+C 相当）を実行させる
3. Klipper に入った `file://` 形式の URL を、フルパスの文字列に直して書き戻す

## 制限

- Dolphin が前面にないときは何もしません。
- コピー操作を経由するため、それまでクリップボードにあった内容は上書きされます。ファイルを選ばずに押したときは元の文字列に戻しますが、画像など文字以外の内容は戻りません。
- `smb://` などローカル以外の場所は、URL のままコピーします。
