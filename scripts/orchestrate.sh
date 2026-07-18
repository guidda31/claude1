#!/usr/bin/env bash
# projects/ 아래 각 프로젝트에서 TASK.md 를 프롬프트로 삼아
# 백그라운드 Claude agent 를 병렬 실행한다. (여러 프로젝트 동시 작업)
#
# 사용법:
#   scripts/orchestrate.sh                 # 모든 프로젝트
#   scripts/orchestrate.sh todo-api blog   # 지정한 프로젝트만
#
# 실행 후 관리:
#   claude agents        # 실행 중인 백그라운드 agent 목록/상태
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROJECTS="$ROOT/projects"

if ! command -v claude >/dev/null 2>&1; then
  echo "claude CLI 를 찾을 수 없습니다." >&2
  exit 1
fi

# 대상 목록 결정
declare -a TARGETS=()
if [ "$#" -gt 0 ]; then
  TARGETS=("$@")
else
  for d in "$PROJECTS"/*/; do
    [ -d "$d" ] && TARGETS+=("$(basename "$d")")
  done
fi

if [ "${#TARGETS[@]}" -eq 0 ]; then
  echo "실행할 프로젝트가 없습니다. 먼저 scripts/new-project.sh 로 생성하세요." >&2
  exit 1
fi

launched=0
for name in "${TARGETS[@]}"; do
  dir="$PROJECTS/$name"
  task="$dir/TASK.md"
  if [ ! -d "$dir" ];  then echo "⏭  건너뜀(폴더 없음): $name"; continue; fi
  if [ ! -f "$task" ]; then echo "⏭  건너뜀(TASK.md 없음): $name"; continue; fi

  prompt="다음 지시서에 따라 이 프로젝트를 진행해줘. 이 디렉터리 밖은 수정하지 마.

$(cat "$task")"

  echo "▶  [$name] 백그라운드 agent 실행"
  ( cd "$dir" && claude --bg "$prompt" ) || echo "⚠  [$name] 실행 실패"
  launched=$((launched + 1))
done

echo
echo "총 $launched 개 agent 실행됨."
echo "상태 확인:  claude agents"
