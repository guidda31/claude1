# HANDOFF — 이 워크스페이스 이어받기

> 다른 세션/다른 기기에서 이 작업을 이어가려면 **이 파일 하나만 읽으면** 전체 맥락이 복원됩니다.
> (원본 세션 제목이 "text.txt 파일 생성"이라 찾기 어려운 문제를 우회하기 위한 핸드오프 문서)

## 이 저장소는 무엇인가
`/home/guidda/workspace` = **멀티 프로젝트 오케스트레이션 워크스페이스**.
현재 경로를 루트로, 여러 프로젝트를 공통 템플릿에서 파생 생성하고 여러 Claude agent 를 동시에 돌리기 위한 구조.
- 원격: github.com/guidda31/claude1  (루트 repo)
- 상세 사용법: [`README.md`](./README.md)

## 구조 / 스크립트 요약
- `.scaffold/template/` — 새 프로젝트 공통 뼈대 (README/CLAUDE/TASK/.gitignore/src)
- `scripts/new-project.sh <이름> "설명"` — 템플릿에서 독립 git repo 프로젝트 생성
- `scripts/orchestrate.sh [이름...]` — 프로젝트별 TASK.md 를 프롬프트로 백그라운드 agent 병렬 실행
- `scripts/worktree-run.sh <이름>` — worktree 격리 → agent 작업 → 병합 → 정리 (옵션: NO_MERGE/KEEP_WORKTREE/NO_FF)
- `scripts/status.sh` — 프로젝트 git 상태 + 백그라운드 agent 상태
- `workflows/multi-project-kickoff.mjs` — 세션 내 Workflow 팬아웃 예시
- `projects/` — 파생 프로젝트들(각자 독립 git repo, 루트에서 .gitignore)

검증 완료: new-project / orchestrate / worktree-run 모두 실제 실행으로 동작 확인됨.

## 지금 진행 중인 본 과제: "LLM 으로 개인 수익화"
- 성격: **본업(DMC Media, 광고/마케팅)과 무관한 개인 독립 프로젝트.** 회사 도메인·고객·데이터는 쓰지 않는다.
- 활용 엣지: (1) 기술력(Claude Code·worktree·오케스트레이션) (2) 한국 시장·언어(현지화 해자) (3) 개인 니치(미정)
- 합의된 대전제: 돈은 모델이 아니라 **엣지 + 유통**에서 나온다. **만들기 전에 수요부터 싸게 검증**한다(랜딩/컨시어지/선결제).

### 후보 주제 (검토됨)
1. 스마트스토어·쿠팡 셀러 자동화 SaaS (상품명·상세·리뷰응대) — 한국시장+반복, 지불의사↑
2. 한국 SMB CS·예약 자동응대 (카카오·네이버) — ROI, 지불의사↑
3. 니치 MCP 서버/에이전트 도구 — 기술+파도, 수익화 얇음
4. AI 앱 보일러플레이트·템플릿 판매 — 현금 빠름, 저가경쟁
5. 빌드인퍼블릭 → 유료 뉴스레터·강의·컨설팅 — 장기 복리 유통 자산
6. 한국 SMB AI 자동화 대행(리테이너) — 현금 가장 빠름, 시간 판매

### 추천 조합
현금·검증(#6/#4) → 본진 SaaS(#1/#2) → 유통 엔진(#5).

### ⛔ 다음 액션 (여기서 멈춰 있음)
사용자에게 아래 3가지를 물어본 상태 — **답이 오면 후보 2~3개 확정 후 수요검증 프로브를 scaffold** 한다:
1. 개인적으로 몰입하는 취미/관심사/커뮤니티?
2. 최근 "귀찮아서 누가 대신 해줬으면" 한 반복 작업?
3. B2C vs B2B 선호?

> 병렬 프로토타이핑 = "앱 3개 완성"이 아니라 **수요검증 프로브 병렬 실행**(랜딩 1장 + 선결제 + 컨시어지). 반응 있는 1개만 실제 개발.

## 다른 세션에서 이어받는 법
```bash
# 1) 이 저장소를 받는다 (다른 기기라면)
git clone https://github.com/guidda31/claude1.git workspace && cd workspace
# 이미 있으면:  cd ~/workspace && git pull

# 2) 새 Claude 세션을 '찾기 쉬운 이름'으로 시작
claude -n "LLM 수익화 프로젝트"

# 3) 세션에서 이 파일을 읽게 한다
#    "HANDOFF.md 읽고 이어서 진행해줘"
```
- 예전 세션을 그대로 다시 열려면: `claude --resume` (목록에서 선택) 또는 `claude --continue`(최근 대화)
- 이 프로젝트 디렉터리의 메모리에도 맥락이 저장돼 자동 로드됨(`personal-llm-venture`).
