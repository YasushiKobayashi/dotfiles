#!/usr/bin/env bash
# Claude Code PostToolUse hook: gh pr create の直後に作成された PR へ自分（@me）をアサインする。
#
# - gh pr create の出力から PR URL を拾い、gh pr edit <URL> --add-assignee @me を実行する
#   （cwd に依存しないので worktree で作った PR でも効く）
# - 既にアサイン済み・URL が拾えない場合は何もしない
#
# 上書き用の環境変数:
#   CLAUDE_PR_ASSIGNEE        アサイン先（既定: @me）
#   CLAUDE_PR_SKIP_ASSIGN=1   このフックを無効化

set -uo pipefail

PATH="$HOME/.local/share/aquaproj-aqua/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"

[[ "${CLAUDE_PR_SKIP_ASSIGN:-}" == "1" ]] && exit 0

input=$(cat)

command=$(printf '%s' "$input" | jq -r '.tool_input.command // ""')
[[ "$command" == *"gh pr create"* ]] || exit 0

# Bash ツールの出力（stdout/stderr）から PR URL を拾う
output=$(printf '%s' "$input" | jq -r '[.tool_response.stdout?, .tool_response.stderr?, (.tool_response | strings)] | map(select(. != null)) | join("\n")' 2>/dev/null)
url=$(printf '%s' "$output" | grep -oE 'https://github\.com/[^/[:space:]]+/[^/[:space:]]+/pull/[0-9]+' | tail -n 1)
[[ -n "$url" ]] || exit 0

assignee="${CLAUDE_PR_ASSIGNEE:-@me}"
if err=$(gh pr edit "$url" --add-assignee "$assignee" 2>&1 >/dev/null); then
  jq -n --arg msg "PR に ${assignee} をアサインしました: ${url}" '{systemMessage: $msg}'
else
  jq -n --arg msg "PR へのアサインに失敗しました（${url}）: ${err}" '{systemMessage: $msg}'
fi
exit 0
