#!/usr/bin/env bash
# 한 프로젝트를 git worktree 로 격리해 agent 작업을 돌리고,
# 완료되면 기준 브랜치로 병합한 뒤 worktree/임시 브랜치를 정리한다.
#
# 흐름:  worktree 생성 → 격리 브랜치에서 agent 작업 → 기준 브랜치로 병합 → 정리
#
# 사용법:
#   scripts/worktree-run.sh <project-name> [프롬프트...]
#     - 프롬프트 생략 시 projects/<name>/TASK.md 를 프롬프트로 사용
#
# 옵션(환경변수):
#   KEEP_WORKTREE=1   병합 후에도 worktree/브랜치를 남겨둔다 (디버깅용)
#   NO_MERGE=1        병합하지 않고 격리 브랜치에 작업만 남긴다
#   NO_FF=1           fast-forward 대신 병합 커밋을 만든다
#
# 예:
#   scripts/worktree-run.sh todo-api
#   NO_MERGE=1 scripts/worktree-run.sh todo-api "로그인 기능만 먼저 붙여줘"
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECTS="$ROOT/projects"

NAME="${1:-}"
if [ -z "$NAME" ]; then
  echo "사용법: $0 <project-name> [프롬프트...]" >&2
  exit 1
fi
shift || true

DIR="$PROJECTS/$NAME"
if [ ! -d "$DIR/.git" ]; then
  echo "git 프로젝트가 아닙니다: $DIR (먼저 scripts/new-project.sh 로 생성)" >&2
  exit 1
fi
if ! command -v claude >/dev/null 2>&1; then
  echo "claude CLI 를 찾을 수 없습니다." >&2
  exit 1
fi

# ── 프롬프트 결정 ────────────────────────────────────────
if [ "$#" -gt 0 ]; then
  PROMPT="$*"
elif [ -f "$DIR/TASK.md" ]; then
  PROMPT="다음 지시서에 따라 이 프로젝트를 진행하고, 작업을 커밋해줘. 이 디렉터리 밖은 수정하지 마.

$(cat "$DIR/TASK.md")"
else
  echo "프롬프트도 없고 $DIR/TASK.md 도 없습니다." >&2
  exit 1
fi

# ── 기준 브랜치 확인 (clean 상태여야 병합 가능) ──────────
BASE="$(git -C "$DIR" symbolic-ref --short HEAD)"
if [ -n "$(git -C "$DIR" status --porcelain)" ]; then
  echo "기준 브랜치($BASE)에 커밋되지 않은 변경이 있습니다. 먼저 정리하세요." >&2
  git -C "$DIR" status -s >&2
  exit 1
fi

# ── worktree / 브랜치 이름 ───────────────────────────────
TS="$(date +%Y%m%d-%H%M%S)"
BRANCH="wt-${NAME}-${TS}"
WT="$ROOT/.worktrees/${NAME}-${TS}"

echo "▶  [$NAME] worktree 생성: $BRANCH"
mkdir -p "$ROOT/.worktrees"
git -C "$DIR" worktree add -q -b "$BRANCH" "$WT" "$BASE"

# 실패 시 worktree 를 남겨 디버깅할 수 있게 안내
cleanup_on_fail() {
  echo "⚠  실패했습니다. worktree 는 검사용으로 남겨둡니다: $WT (브랜치 $BRANCH)" >&2
}
trap cleanup_on_fail ERR

# ── 격리된 worktree 에서 agent 작업 (완료까지 대기) ──────
echo "▶  [$NAME] agent 작업 시작 (worktree 내부)"
( cd "$WT" && claude -p "$PROMPT" )

# 커밋 안 하고 변경만 남겼다면 보완 커밋
if [ -n "$(git -C "$WT" status --porcelain)" ]; then
  echo "▶  [$NAME] 미커밋 변경 발견 → 자동 커밋"
  git -C "$WT" add -A
  git -C "$WT" commit -q -m "wt: $NAME 자동 작업 ($TS)"
fi

# 새 커밋이 있는지 확인
NEW_COMMITS="$(git -C "$DIR" rev-list --count "$BASE..$BRANCH")"
echo "▶  [$NAME] 격리 브랜치에 새 커밋 $NEW_COMMITS 개"

trap - ERR

# ── 병합 ────────────────────────────────────────────────
if [ "${NO_MERGE:-0}" = "1" ]; then
  echo "⏸  NO_MERGE=1 → 병합 생략. 브랜치 $BRANCH 에 작업이 남아 있습니다."
  echo "   나중에 병합:  git -C $DIR merge $BRANCH"
  exit 0
fi

if [ "$NEW_COMMITS" -eq 0 ]; then
  echo "ℹ  변경 사항이 없어 병합하지 않습니다."
else
  echo "▶  [$NAME] $BASE ← $BRANCH 병합"
  if [ "${NO_FF:-0}" = "1" ]; then
    git -C "$DIR" merge --no-ff -q -m "merge: $BRANCH → $BASE" "$BRANCH"
  else
    # fast-forward 우선, 불가하면 병합 커밋으로 대체
    git -C "$DIR" merge --ff-only -q "$BRANCH" 2>/dev/null \
      || git -C "$DIR" merge --no-ff -q -m "merge: $BRANCH → $BASE" "$BRANCH"
  fi
fi

# ── 정리 ────────────────────────────────────────────────
if [ "${KEEP_WORKTREE:-0}" = "1" ]; then
  echo "⏸  KEEP_WORKTREE=1 → worktree/브랜치 유지: $WT ($BRANCH)"
else
  echo "▶  [$NAME] worktree/브랜치 정리"
  git -C "$DIR" worktree remove --force "$WT"
  git -C "$DIR" branch -D "$BRANCH" >/dev/null 2>&1 || true
fi

echo
echo "✅ [$NAME] 완료 — $BASE $(git -C "$DIR" rev-parse --short HEAD)"
git -C "$DIR" log --oneline -3
