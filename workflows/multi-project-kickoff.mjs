// 여러 프로젝트를 병렬로 킥오프하는 Workflow 예시.
//
// 이 파일은 Claude Code 세션 안에서 Workflow 도구로 실행합니다.
// 실행하려면 세션에서 이렇게 말하세요:
//   "workflows/multi-project-kickoff.mjs 워크플로우를 아래 args 로 실행해줘"
//   args: [
//     { "name": "todo-api", "brief": "할 일 관리 REST API. Node + Express." },
//     { "name": "landing",  "brief": "제품 소개 랜딩 페이지. 정적 HTML/CSS." }
//   ]
//
// 각 프로젝트는 projects/<name> 에 이미 생성돼 있어야 합니다
// (scripts/new-project.sh 로 먼저 만드세요). 프로젝트별로 agent 1개가
// 동시에 붙어 초기 구현 초안을 만들고 요약을 돌려줍니다.

export const meta = {
  name: 'multi-project-kickoff',
  description: '여러 프로젝트를 병렬 agent 로 스캐폴드하고 초기 구현 초안을 생성',
  phases: [{ title: 'Build', detail: '프로젝트당 agent 1개 병렬 실행' }],
}

const projects = Array.isArray(args) ? args : []
if (!projects.length) {
  return { error: 'args 로 [{name, brief}, ...] 형태의 프로젝트 목록을 전달하세요.' }
}

phase('Build')
log(`${projects.length}개 프로젝트를 병렬로 킥오프합니다.`)

const results = await parallel(
  projects.map((p) => () =>
    agent(
      `작업 디렉터리는 projects/${p.name} 이다. 이 디렉터리 밖은 절대 수정하지 마.\n` +
        `목표: ${p.brief}\n\n` +
        `1) 목표에 맞는 기술스택을 고르고 최소 실행 가능한(MVP) 골격을 만든다.\n` +
        `2) 실행 방법을 README.md 에 정리하고 TASK.md 의 체크리스트를 갱신한다.\n` +
        `3) 변경 사항을 커밋한다.\n` +
        `4) 무엇을 만들었는지 한국어 3줄로 요약해 반환한다.`,
      { label: `build:${p.name}`, phase: 'Build' }
    ).then((summary) => ({ name: p.name, summary }))
  )
)

return { projects: results.filter(Boolean) }
