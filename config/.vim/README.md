# .vim

## プラグインのセキュリティ監査

commit 固定している全 vim プラグインのソースコード監査記録は
[AUDIT.md](AUDIT.md) を参照 (ADR-0025)。

## プラグインの管理 (ADR-0046)

vim-plug は使わず、mise の `[bootstrap.repos]` と Vim 標準のパッケージ機能で管理する。

- 取得元と commit hash: `mise.toml` の `[bootstrap.repos]`
- 読み込むプラグインの選択: `.vimrc` の `packadd!`
- 取得先: `~/.vim/pack/plugins/opt/<プラグイン名>`

editorconfig は Vim 9.1 に同梱されているものを使う。

### 取得と状態確認

```bash
cd ~/dotfiles
mise bootstrap repos apply     # 未取得のものを取得し、指定の commit に合わせる
mise bootstrap repos status    # 状態を確認する
```

`./setup.sh` でも取得される。

### 追加

1. ソースコードを確認し、commit hash を決めて `mise.toml` に書く
2. `.vimrc` に `silent! packadd! <プラグイン名>` を足す
3. `mise bootstrap repos apply` を実行する

### 更新

upstream の差分を確認した上で、`mise.toml` の `ref` を書き換えて
`mise bootstrap repos apply` を実行する。必要に応じて [AUDIT.md](AUDIT.md) も更新する。

### 削除

`mise.toml` と `.vimrc` から行を消す。mise は取得済みのディレクトリを消さないので、
`~/.vim/pack/plugins/opt/<プラグイン名>` は手動で削除する
(`.vimrc` から消せば、残っていても読み込まれない)。
