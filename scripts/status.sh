#!/usr/bin/env bash
# 실행 중인 백그라운드 agent 상태 + 각 프로젝트 git 상태 요약.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECTS="$ROOT/projects"

echo "=== 프로젝트별 git 상태 ==="
if [ -d "$PROJECTS" ]; then
  for d in "$PROJECTS"/*/; do
    [ -d "$d" ] || continue
    name="$(basename "$d")"
    if [ -d "$d/.git" ]; then
      changes="$(git -C "$d" status -s | wc -l | tr -d ' ')"
      last="$(git -C "$d" log -1 --pretty=format:'%h %s' 2>/dev/null || echo '커밋 없음')"
      echo "  • $name — 변경 $changes개 | 최근: $last"
    else
      echo "  • $name — (git repo 아님)"
    fi
  done
else
  echo "  projects/ 없음"
fi

echo
echo "=== 백그라운드 agent ==="
claude agents 2>/dev/null || echo "  claude agents 실행 실패 (수동으로 'claude agents' 실행)"
