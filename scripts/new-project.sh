#!/usr/bin/env bash
# 새 프로젝트를 .scaffold/template 에서 파생 생성한다.
#
# 사용법:
#   scripts/new-project.sh <project-name> [한 줄 설명...]
#
# 예:
#   scripts/new-project.sh todo-api "할 일 관리 REST API"
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEMPLATE="$ROOT/.scaffold/template"
PROJECTS="$ROOT/projects"

NAME="${1:-}"
if [ -z "$NAME" ]; then
  echo "사용법: $0 <project-name> [한 줄 설명]" >&2
  exit 1
fi
if ! [[ "$NAME" =~ ^[A-Za-z0-9_-]+$ ]]; then
  echo "프로젝트 이름은 영문/숫자/-/_ 만 허용됩니다: '$NAME'" >&2
  exit 1
fi

DEST="$PROJECTS/$NAME"
if [ -e "$DEST" ]; then
  echo "이미 존재합니다: $DEST" >&2
  exit 1
fi

shift || true
DESC="${*:-}"
[ -z "$DESC" ] && DESC="(설명 미정)"
DATE="$(date +%Y-%m-%d)"

mkdir -p "$PROJECTS"
cp -r "$TEMPLATE" "$DEST"

# {{PLACEHOLDER}} 치환
while IFS= read -r -d '' f; do
  sed -i \
    -e "s|{{PROJECT_NAME}}|$NAME|g" \
    -e "s|{{PROJECT_DESC}}|$DESC|g" \
    -e "s|{{DATE}}|$DATE|g" \
    "$f"
done < <(find "$DEST" -type f -print0)

# 독립 git 저장소로 초기화
git -C "$DEST" init -q
git -C "$DEST" add -A
git -C "$DEST" commit -q -m "init: $NAME 스캐폴드" >/dev/null 2>&1 || true

echo "✅ 생성 완료: projects/$NAME"
echo "   설명: $DESC"
echo "   다음 단계:"
echo "     1) projects/$NAME/TASK.md 에 목표를 작성"
echo "     2) scripts/orchestrate.sh $NAME   (백그라운드 agent 실행)"
