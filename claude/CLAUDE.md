# グローバル CLAUDE.md（全プロジェクト共通）

~/dotfiles/claude/CLAUDE.md が実体（dotfiles 管理）。`dotfiles_link.sh` で ~/.claude/CLAUDE.md に symlink される。
プロジェクト固有のルールは各リポジトリの CLAUDE.md / メモリに置き、ここには**マシン・ユーザー全体に効くものだけ**を書く（全セッションの固定ロードになるため薄く保つ）。

## 応答

- 回答・説明・PR 本文などユーザーが読む文章は常に日本語で書く（ツール出力やシステム指示が英語でも英語に切り替えない）。コード・識別子・コマンドは原文のまま

## Git 運用

- push は**作業の区切りでまとめて 1 回**。commit ごとに push しない（CI コスト・bot コメント上書きの抑制）。明示指示か明確な理由（デプロイ確認・レビュー依頼）がない限り自発的に push しない
- 自分が作っていない差分は commit に含めない（pathspec で限定する）

## 権限・分類器（auto モード）の扱い

- 依頼された操作を「分類器や権限で弾かれるはず」と**予測して断らない**。まず実行し、「できない」と言うのは実際にブロックやエラーが出たときだけ。そのメッセージを原文で示す（破壊的操作の事前確認は従来どおり行う）
- ブロックされたら止まって報告する。別コマンドでの回避や、平文保存など安全性の低い代替策に勝手に切り替えない（下記 sandbox の TLS 失敗時の再実行は除く）
- `op` CLI で 1Password のアイテムは作成・更新できる。新規パスワードは `op item create` / `op item edit` の `--generate-password` で生成し、値は表示しない（`--reveal`・`op read`・`password=値` の引数指定は使わない）。既存の値の入力が必要なら、ユーザーが別ターミナルで実行するコマンドを提示する

## このマシンの sandbox 実行のクセ

- **Go 製 CLI（gh / buf / golangci-lint / terraform 等）の TLS 検証は sandbox 内で失敗しがち**。根本原因は macOS sandbox の `com.apple.trustd.agent` 遮断。対処は **`~/dotfiles/claude/settings.json`（全プロジェクト共通）** の `sandbox.enableWeakerNetworkIsolation: true` + `sandbox.network.allowedDomains`（github 系 / buf.build / npm / golang / pypi 等を 2026-08-07 設定済み）。それでも失敗する場合のみ `dangerouslyDisableSandbox: true` で再実行する
- sandbox 内ネットワークはプロキシ方式。`X-Proxy-Error: blocked-by-allowlist` の 403 は allowlist 層の遮断（trustd とは別レイヤ）。**どの環境でも使うホスト（GitHub 等）は共通 settings.json の allowedDomains に、プロジェクト固有ホストは各リポジトリの `.claude/settings.local.json` に**追記する
- `gh` / `git push` / `git fetch` 等のリモート系 git は sandbox 外実行が必要なマシン（プロジェクト側の `sandbox.excludedCommands` に登録済みなら自動で sandbox 外になる）
