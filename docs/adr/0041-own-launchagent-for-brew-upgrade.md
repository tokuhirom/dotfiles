# ADR-0041: Homebrew の定期アップグレードを自前の LaunchAgent で行う

## ステータス
採用

## コンテキスト
`setup/setup-mac.sh` で `brew tap homebrew/autoupdate` + `brew autoupdate start --upgrade --clean`
を実行し、Homebrew の定期アップグレードを行っていた。

- この tap は現在 Homebrew 公式 org ではなく、個人リポジトリ (domt4/homebrew-autoupdate) にある。
- Homebrew は公式以外の tap のコマンドに明示的な trust を要求するようになり、
  trust していない状態では `brew autoupdate` の実行が拒否される (自動更新が止まっていた)。
- Homebrew 本体 (7.0 系) には定期的に upgrade する公式機能はない
  (`HOMEBREW_AUTO_UPDATE_SECS` は brew コマンド実行時の `brew update` のみ)。

## 決定
第三者 tap を trust せず、自前のスクリプトと LaunchAgent で置き換える。

- `bin/brew-autoupgrade`: `brew update` → `brew upgrade` → `brew cleanup` を実行する。
- LaunchAgent は mise bootstrap の `[bootstrap.macos.launchd.agents.brew-autoupgrade]`
  (`mise.macos.toml`) で宣言する。24 時間ごと + ログイン時に実行。
  ログは `~/Library/Logs/brew-autoupgrade.log`。
- `setup/setup-mac.sh` から autoupdate の tap / start を削除する。

## 理由
- やっていることは `brew upgrade` を定期実行するだけなので、第三者のコードを trust するほどではない。
- mise bootstrap で宣言すれば dotfiles で管理でき、`mise bootstrap -E macos` で再現できる。

## 結果
- 定期アップグレードが自前の LaunchAgent (`dev.mise.brew-autoupgrade`) で動く。
- 定義を消しても LaunchAgent は残るので、やめるときは
  `mise bootstrap services remove brew-autoupgrade` で削除する。

## 追記 (2026-12-26): Intel Mac では無効化

Homebrew は 2026 年 9 月で Intel Mac (x86_64) のサポートを終了し、bottle を提供しなくなった。
Intel Mac では upgrade がほぼすべてソースビルド (cmake や rust/go ツールチェーンを含む) になり、
24 時間ごとに長時間のビルドが走ってしまうため、`mise.macos.toml` の LaunchAgent 宣言を
コメントアウトし、登録済みの agent も削除した。Apple Silicon で使うときにコメントを外す。

あわせて、mise でも入れている formula (gh, uv, perl, fd, python@3, rakudo) は
Brewfile からコメントアウトし、mise だけで管理する
(その後 ipython, ruby, vim も外し、Homebrew の python / ruby は無くなった)。
