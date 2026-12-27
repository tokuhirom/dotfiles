# ADR-0046: vim-plug をやめ、mise の repos で vim プラグインを管理する

## ステータス
採用

## コンテキスト
vim プラグインは vim-plug で管理し、commit hash で固定していた (ADR-0016)。
vim-plug 本体はリポジトリに同梱していた (ADR-0017)。
一方、マシンのセットアップは mise bootstrap に一本化している (ADR-0027) が、
vim プラグインだけは `:PlugInstall` を別に実行する必要があった。

mise の `[bootstrap.repos]` は、git リポジトリを commit hash で固定して取得できる。

## 決定
- プラグインは `mise.toml` の `[bootstrap.repos]` で `~/.vim/pack/plugins/opt/` に取得する
- 読み込みは Vim 標準の `packadd!` を `.vimrc` に書いて行う
- vim-plug (`config/.vim/autoload/`) を削除する
- editorconfig-vim は Vim 9.1 に同梱されているものに切り替える

## 理由
- プラグインは 10 個程度で、遅延読み込みなど vim-plug 固有の機能を使っていない
- 同梱・更新する外部コードが 1 つ減る
- `./setup.sh` だけでプラグインまで揃う
- `pack/*/start/` ではなく `opt/` と `packadd!` を使うのは、読み込み順が vim-plug と同じになり、
  ファイル判定の挙動が変わらないため。設定から外したプラグインが勝手に読み込まれることもない

## 結果
- commit の固定 (ADR-0016) は続ける。固定する場所が `.vimrc` から `mise.toml` に移る
- プラグインの追加・削除では `mise.toml` と `.vimrc` の両方を変更する
- 取得済みのディレクトリは自動では消えないので、削除時は手動で消す
- 古い Vim (editorconfig を同梱していない版) では editorconfig が効かない
