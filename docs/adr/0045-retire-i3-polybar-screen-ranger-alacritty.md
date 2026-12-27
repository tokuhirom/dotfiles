# ADR-0045: i3 / polybar / screen / ranger / alacritty の利用をやめる

## ステータス
採用

## コンテキスト
dotfiles の棚卸しで、i3 / polybar / screen / ranger / alacritty を使っていないことを確認した。
一方で、設定のリンクは張られたままで、セットアップ時に alacritty のテーマの取得や、
Pop!_OS への i3 関連パッケージのインストールも行われていた。

## 決定
- これらの設定を mise の `[dotfiles]` から外す
- `setup/setup-alacritty.sh` を削除し、bootstrap から呼ばないようにする
- `setup/setup-popos-desktop.sh` から i3 関連パッケージのインストールを外す
- 設定ファイルの実体 (`config/` 配下) は残す
- Arch Linux 用の `setup/setup-arch.sh` と `config/.xinitrc` は変更しない

## 理由
- 使わないツールのために、セットアップで外部のリポジトリやパッケージを取得する必要はない
- 設定ファイルはまた使う可能性があるため、リポジトリの方針どおり残す
- Arch Linux はそのうち使う可能性があり、そのときに構成を見直せばよい

## 結果
- セットアップで取得・インストールするものが減る
- 適用済みのマシンの symlink やインストール済みのパッケージは、必要に応じて手動で削除する
