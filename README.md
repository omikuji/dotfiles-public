# dotfiles

zsh・tmux・Neovim・Ghostty の設定ファイル。
`vi` 風のキー操作と、黒地の Monokai 系の配色でそろえています。

個人情報やマシン固有の設定は入れていません。
そういう設定は、リポジトリの外のローカルファイルに書く前提です(下記)。

## 使い方

```sh
git clone https://github.com/omikuji/dotfiles-public.git ~/dotfiles-public
~/dotfiles-public/install.sh
```

`install.sh` はホームディレクトリに**シンボリックリンクを張ります**(既存のファイルは上書き)。
そのあと Neovim を開いて `:PluginInstall` を実行してください。

macOS で必要なアプリとフォント(Homebrew):

```sh
brew install --cask ghostty
brew install tmux neovim
```

フォントは [源ノ角ゴシック Code JP](https://github.com/adobe-fonts/source-han-code-jp/releases) を入れてください。

## 中身

| ファイル | 内容 |
|---|---|
| `zsh/.zshrc` | vi キーバインド、履歴、補完、右プロンプトに git の状態(リポジトリ名・ブランチ・変更の有無)。`rm` は `trash-put` があればゴミ箱へ |
| `zsh/.zshenv` | macOS から ssh したときに日本語が化ける問題(`LC_CTYPE=UTF-8`)の補正 |
| `tmux/.tmux.conf` | prefix は `C-a`。`Shift + 矢印` で prefix なしにペイン移動。コピーモードは vi。OSC 52 でクリップボードを中継 |
| `nvim/init.vim` | Vundle で NERDTree・ALE・vim-lsp・fugitive・gitgutter など。配色は molokai |
| `vim/.vimrc` | Neovim が無い環境用の最小構成。ssh 先でもヤンクを手元のクリップボードへ送る(OSC 52) |
| `vim/.ideavimrc` | JetBrains IDE の IdeaVim 用 |
| `ghostty/config` | Ghostty の設定と配色。フォントは「源ノ角ゴシック Code JP」。`TERM` は ssh 先でも崩れないよう `xterm-256color` |
| `.inputrc` | bash などの readline 用 |

## マシン固有の設定

次のファイルがあれば最後に読み込みます。リポジトリには含めません。

- `~/.zshrc.local` — PATH の追加、エイリアス、環境変数、トークン類
- `~/.tmux.local.conf` — 例: `set-option -g @host_color colour27`(ステータスバーのホスト名の色)

git の設定(`user.name`・`user.email`・署名)はこのリポジトリに入れていません。マシンごとに `~/.gitconfig` を用意してください。

## ライセンス

MIT
