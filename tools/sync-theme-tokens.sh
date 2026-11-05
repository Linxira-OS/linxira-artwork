#!/usr/bin/env bash
# 同步 / 校验 Linxira 主题 token 的三份副本。
#
#   tools/sync-theme-tokens.sh           把权威文件写到两个消费方
#   tools/sync-theme-tokens.sh --check   只校验，不一致时退出码 1（CI 用）
#
# 权威文件：<本仓>/tokens/linxira-theme.css
# 消费方（同工作区的并列仓库，可用环境变量覆盖）：
#   SITE_REPO  默认 ../Linxira-OS.github.io
#   WIKI_REPO  默认 ../linxira-wiki
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(dirname "$HERE")"
SRC="$REPO/tokens/linxira-theme.css"
SITE_REPO="${SITE_REPO:-$REPO/../Linxira-OS.github.io}"
WIKI_REPO="${WIKI_REPO:-$REPO/../linxira-wiki}"

TARGETS=(
  "$SITE_REPO/src/styles/linxira-theme.css"
  "$WIKI_REPO/docs/assets/stylesheets/linxira-theme.css"
)

[[ -f "$SRC" ]] || { echo "missing source: $SRC" >&2; exit 1; }

mode="${1:-sync}"
rc=0
for t in "${TARGETS[@]}"; do
  if [[ "$mode" == "--check" ]]; then
    if ! diff -u "$SRC" "$t" >/dev/null 2>&1; then
      echo "DRIFT: $t" >&2
      diff -u "$SRC" "$t" >&2 || true
      rc=1
    fi
  else
    mkdir -p "$(dirname "$t")"
    cp "$SRC" "$t"
    echo "wrote $t"
  fi
done

if [[ "$mode" == "--check" ]]; then
  [[ $rc -eq 0 ]] && echo "tokens: 3 copies in sync"
else
  echo "tokens: synced"
fi
exit $rc
