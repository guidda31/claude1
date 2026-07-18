# workspace — 멀티 프로젝트 오케스트레이션

현재 경로(`/home/guidda/workspace`)를 루트로, 여러 프로젝트를 **공통 템플릿에서 파생 생성**하고
**여러 Claude agent 를 동시에** 돌리기 위한 구조입니다.

## 구조

```
workspace/
├─ .scaffold/template/     # 새 프로젝트의 공통 뼈대 (복사 원본)
│  ├─ README.md  CLAUDE.md  TASK.md  .gitignore  src/
├─ scripts/
│  ├─ new-project.sh       # 템플릿에서 새 프로젝트(독립 git repo) 생성
│  ├─ orchestrate.sh       # 각 프로젝트에서 백그라운드 agent 병렬 실행
│  └─ status.sh            # 프로젝트 git 상태 + 백그라운드 agent 상태
├─ workflows/
│  └─ multi-project-kickoff.mjs   # 세션 내 Workflow 오케스트레이션 예시
└─ projects/               # 파생된 프로젝트들 (각각 독립 git repo)
   ├─ proj-a/
   └─ proj-b/
```

## 1. 프로젝트 생성 (공통 템플릿 복사)

```bash
scripts/new-project.sh todo-api "할 일 관리 REST API"
scripts/new-project.sh landing  "제품 소개 랜딩 페이지"
```

- `projects/<이름>/` 에 템플릿을 복사하고 `{{PROJECT_NAME}}` 등 플레이스홀더를 치환합니다.
- 각 프로젝트는 **독립 git 저장소**로 `init` + 최초 커밋까지 완료됩니다.
- 프로젝트가 무엇을 할지는 `projects/<이름>/TASK.md` 에 적으면 됩니다.

## 2. 여러 agent 동시 작업 — 두 가지 방식

### 방식 A) 백그라운드 agent (프로젝트별 독립 세션)

각 프로젝트를 완전히 분리된 세션으로 동시에 진행합니다. 오래 걸리는 독립 작업에 적합합니다.

```bash
# 프로젝트별 TASK.md 를 프롬프트로 백그라운드 agent 병렬 실행
scripts/orchestrate.sh                # 모든 프로젝트
scripts/orchestrate.sh todo-api landing   # 지정만

claude agents        # 실행 중인 agent 상태/로그 확인
scripts/status.sh    # 프로젝트 git 상태 + agent 상태 한눈에
```

### 방식 B) Workflow (한 세션에서 결정적 팬아웃)

이 Claude Code 세션 안에서 `workflows/multi-project-kickoff.mjs` 를 Workflow 도구로 실행합니다.
프로젝트당 agent 1개가 동시에 붙어 초기 구현 초안을 만들고 요약을 돌려줍니다.
세션에서 이렇게 요청하세요:

```
workflows/multi-project-kickoff.mjs 워크플로우를 아래 args 로 실행해줘
args: [
  { "name": "todo-api", "brief": "할 일 관리 REST API. Node + Express." },
  { "name": "landing",  "brief": "제품 소개 랜딩 페이지. 정적 HTML/CSS." }
]
```

> A는 CLI 백그라운드 세션(장시간·완전 분리), B는 세션 내 오케스트레이션(빠른 병렬·결과 취합)에 적합합니다.

## 전형적인 흐름

```bash
scripts/new-project.sh todo-api "할 일 관리 REST API"   # 1) 생성
$EDITOR projects/todo-api/TASK.md                        # 2) 목표 작성
scripts/orchestrate.sh todo-api                          # 3) agent 실행
scripts/status.sh                                        # 4) 진행 확인
```
