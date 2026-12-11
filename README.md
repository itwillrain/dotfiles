# dotfiles

macOS の開発環境を [mise](https://mise.jdx.dev/) で宣言的に管理する dotfiles です。

## Bootstrap

Homebrew と mise だけを先に用意し、リポジトリのルートで bootstrap を実行します。

```shell
brew install mise
# 初回はSSH鍵がまだないためHTTPSでcloneする
git clone https://github.com/itwillrain/dotfiles.git ~/gitserver/github.com/itwillrain/dotfiles
cd ~/gitserver/github.com/itwillrain/dotfiles
mise trust
mise bootstrap --dry-run
mise bootstrap
```

`mise bootstrap` は次の状態に収束させます。

- Homebrew の CLI と主要 GUI アプリ（AeroSpace、AeroKit、Antigravity CLI、CotEditor、ChatGPT/Codex、Raycastを含む）
- Docker CLI、Docker Compose、Colima（Docker Desktopは使用しない）
- Node.js、Python、Go、Deno、AWS CLI、Starship、zoxide
- mise 自身と Fish、Git、Neovim、Karabiner、VS Code の設定リンク
- Finder の最小設定とAeroSpaceのウィンドウ管理設定

実行前の差分は `mise bootstrap --dry-run`、現在の不足は
`mise bootstrap status --missing` で確認できます。既存ファイルと競合する初回移行時だけ、
差分を確認したうえで `mise bootstrap --force-dotfiles` を使ってください。

## SSH keys

SSH 秘密鍵は各端末で作成し、同期やGit管理はしません。
mise が管理するのは公開可能な `~/.ssh/config` だけです。

```shell
ssh-keygen -t ed25519 -a 100 -C "github-mac"
ssh-add --apple-use-keychain ~/.ssh/id_ed25519
pbcopy < ~/.ssh/id_ed25519.pub
```

新しい端末では、表示された公開鍵をGitHubに登録してから、clone先のremoteをSSHへ切り替えます。

```shell
git remote set-url origin git@github.com:itwillrain/dotfiles.git
ssh -T git@github.com
```

端末の紛失時は、GitHubからその端末の公開鍵だけを削除します。

## Maintenance

```shell
mise run check
mise lock --bump
```

開発ツール、Homebrewパッケージ、dotfilesは `mise.toml` で一元管理します。
開発ツールの解決済みバージョンとチェックサムは `mise.lock` に固定し、更新時だけ
`mise lock --bump` を実行します。
VS Code 拡張は `vscode/extensions` を正とし、bootstrap の最後に不足分をインストールします。

## Git リポジトリの配置

対話 Fish で `git clone https://github.com/owner/repo.git` と入力すると、`ghq get` が
`~/gitserver/github.com/owner/repo` に配置します。SSH のリモート URL も使えます。
すでに ghq 管理下にあるリポジトリは、その作業コピーをそのまま使います。
保存先やオプションを指定した場合、ローカルパスを clone する場合、スクリプトから実行する場合は通常の Git で処理します。
URL のみで現在のディレクトリに clone したいときは `command git clone <URL>` を使います。

## Keyboard layout philosophy

ショートカットは、操作の範囲で修飾キーを使い分けます。

- `Command`：現在のアプリ内の操作
- `Option`：アプリをまたぐ操作、Workspaceの切り替え
- `Option + Shift`：フォーカス中のウィンドウの移動

AeroSpaceでは、`Option + 1〜9`でWorkspaceを切り替え、
`Option + Shift + 1〜9`でウィンドウを指定Workspaceへ移動します。
方向移動も同じ考え方で、`Option + H/J/K/L`がフォーカス、
`Option + Shift + H/J/K/L`がウィンドウ移動です。

Cornixの配列は[キーマップと反映手順](keyboards/cornix/README.md)を参照してください。
Fishで`cornix`と入力すると全レイヤー、`cornix 1`で数字・記号を表示します。
編集する設定は`keyboards/cornix/keymap.vil`で、Vialから本体へ読み込みます。

コンテナを使うときは、初回だけColimaを起動します。

```shell
colima start
```

## AI agent workflow

Codex の並列作業とセッション維持に Herdr を使います。
本体は `mise bootstrap` で導入し、初回だけCodex連携を有効化します。

```shell
mise run agents:setup
```

Herdrのセッションとログは端末ローカルとし、Git管理しません。

## Markdown とノートのショートカット

Neovim で開いている Markdown を、Herdr のペインで確認できます。
`<leader>` は LazyVim の標準（Space）です。Herdr の中で Neovim を起動したときだけ、
ペイン操作のキーが動きます。

| キー | 動作 |
| --- | --- |
| `<leader>ml` | 保存して、フロートで leaf を開く |
| `<leader>mw` | 右ペインで `leaf --watch` を開く／閉じる |
| `<leader>mW` | 下ペインで `leaf --watch` を開く／閉じる |
| `<leader>mm` | 下ペインに Mermaid の図を画像で表示する／閉じる |

- `leaf --watch` は保存のたびに自動で再読み込みします。Mermaid は開いたときに一度だけ描画するため、
  図を直したら閉じて開き直してください。
- Mermaid の画像表示には、Kitty graphics 対応の端末（Ghostty）と `chafa`、`mermaid-cli`、
  Google Chrome が必要です。Herdr 側は `terminal.kitty_graphics`（標準で true）で通します。
- Herdr の標準キーで、`prefix+shift+H/J/K/L` がフォーカス中のペインと隣のペインの入れ替えです。

nb のノートは、Fish の関数から操作します。

| コマンド | 動作 |
| --- | --- |
| `today` | 今日の日次ノートを開く（なければテンプレートから作る） |
| `meet <会議名>` | 会議メモをテンプレートから作って開く |
| `memo <内容>` | `メモ.md` に1行追記する（エディタは開かない） |
| `tasks` | 全ノートの未完了タスク（`- [ ]`）を一覧する |
| `know <タグ> <タイトル>` | knowledge ノートをテンプレートから作る |
| `mermaid <file>` | Markdown 内の Mermaid の図を画像で表示する |
