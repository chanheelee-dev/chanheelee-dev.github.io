# 개발 환경 설정 가이드

## 사전 요구사항

-   Ruby (>= 3.0)
-   Bundler
-   pre-commit (`brew install pre-commit` 또는 `uv tool install pre-commit`)
-   Netlify CLI (선택)

## 로컬 개발 서버 실행

```bash
bundle install
bundle exec jekyll serve
```

브라우저에서 `http://localhost:4000` 접속.

## 디렉토리 구조

```bash
.
├── _config.yml         # Jekyll 설정
├── Gemfile             # Ruby 의존성
├── netlify.toml        # Netlify 빌드 설정
├── .github/workflows/  # GitHub Actions 배포
├── README.md           # 방문자용 소개
├── DEV.md              # 이 파일
├── content/
│   ├── essays/         # 에세이 landing page와 주제별 디렉토리
│   └── projects/       # 프로젝트 landing page와 프로젝트별 디렉토리
├── resume/             # 이력서 페이지
├── apps/               # 스탠드얼론 웹 앱과 정적 asset
├── code/               # 코드 landing page 원본과 비공개 소스 코드
└── _site/              # 빌드 결과물 (gitignored)
```

## 페이지 링크 스펙

`content/`, `resume/`, `apps/`, `code/` 아래에서 공개하는 HTML/Markdown 페이지는
파일 경로와 무관한 UUID 기반 identity를 사용한다.

```yaml
---
content_id: 7d99c3e8-8c14-4aec-a347-0fe12c2bb421
aliases:
  - /projects/marketing-ltv
nav_section: projects
---
```

-   `content_id`: 소문자 UUIDv4. 페이지를 처음 만들 때 한 번 생성하고 파일을 이동하거나
    이름을 바꾸거나 내용을 수정해도 절대 변경하지 않는다.
-   `aliases`: 사람이 읽을 수 있는 경로와 과거 경로의 목록. 하나 이상 필요하며 모든
    페이지에서 유일해야 한다.
-   `nav_section`: 공통 내비게이션의 활성 항목. `home`, `projects`, `essays`, `apps`,
    `resume` 중 페이지에 맞는 값을 사용한다.

위 예시의 본문은 아래 canonical URL에 생성된다.

```text
/pages/7d99c3e8-8c14-4aec-a347-0fe12c2bb421/
```

`/projects/marketing-ltv` 같은 alias에는 canonical URL로 보내는 redirect 문서가
생성된다. `/pages/` namespace는 canonical 페이지 전용이므로 alias로 사용할 수 없다.
사이트 내부 링크와 내비게이션은 redirect를 거치지 않도록 항상 canonical UUID URL을
사용한다.

### Content 디렉토리 구성

`content/` 아래의 글은 주제별 디렉토리로 묶는다. 주 문서는 `index.md`로 두고,
관련된 세부 문서와 이미지 같은 asset은 같은 디렉토리에 둔다. 섹션 landing page인
`content/index.md`, `content/essays/index.md`, `content/projects/index.md`는 현재 위치를
유지한다.

```text
content/
├── index.md
├── essays/
│   ├── index.md
│   └── <essay>/
│       ├── index.md
│       └── <asset>
└── projects/
    ├── index.md
    └── <project>/
        ├── index.md
        ├── <supporting-document>.md
        └── <asset>
```

문서 위치와 이름은 공개 URL을 결정하지 않는다. 파일을 이동할 때 기존
`content_id`, `aliases`, `nav_section`을 그대로 유지하고, 같은 디렉토리의 asset은
상대 경로로 참조한다.

### 새 페이지 추가

UUID는 다음처럼 생성한다.

```bash
ruby -r securerandom -e 'puts SecureRandom.uuid'
```

1.  페이지 front matter에 새 `content_id`와 하나 이상의 `aliases`를 추가한다.
2.  다른 페이지에서 연결할 때 `/pages/<content_id>/`를 사용한다.
3.  `bundle exec jekyll build`로 identity와 route 검사를 실행한다.

빌드는 UUID 형식 오류, 누락된 identity/alias, UUID 또는 alias 중복, 예약된
`/pages/` alias를 발견하면 실패한다.

### 페이지 이동과 alias 변경

-   원본 파일을 이동하거나 이름을 바꿀 때 front matter를 그대로 옮긴다.
-   읽기 쉬운 경로를 바꿀 때 새 경로를 `aliases`에 추가하고 기존 경로도 유지한다.
    기존 경로를 의도적으로 폐기할 때만 목록에서 제거한다.
-   페이지를 삭제할 때 다른 문서의 UUID 링크와 alias 사용 여부를 먼저 확인한다.
    다른 페이지에 identity를 재사용하지 않는다.

### Apps와 code

스탠드얼론 app HTML도 front matter가 필요하다. 본문이 UUID 경로에서 렌더링되므로
CSS, JavaScript, WASM 같은 asset은 `/apps/<app>/...` 형태의 절대 경로로 참조한다.
app HTML에는 `{{ site.url }}{{ page.url }}`을 사용하는 canonical link를 둔다.

`apps/**/README.md`는 저장소 문서이므로 사이트에서 제외된다. `code/`의 Python,
notebook, lockfile 등도 배포하지 않는다. `code/`에서 공개할 landing page가
필요하면 front matter가 있는 HTML 또는 Markdown 페이지로 만들고 같은 identity
규격을 적용한다.

## 빌드

```bash
bundle exec jekyll build
```

빌드 결과물은 `_site/`에 생성된다.

## Markdown 린팅

마크다운 파일은 [markdownlint-cli2](https://github.com/DavidAnson/markdownlint-cli2)로 검사한다.
pre-commit hook이 commit 시점에 자동 실행한다 (격리된 Node 환경에서 동작).

### 최초 셋업 (clone 후 1회)

```bash
pre-commit install
```

### 수동 실행

```bash
# 전체 마크다운 린팅
pre-commit run --all-files

# 변경된 파일만 (commit 직전 자동 실행되는 것과 동일)
pre-commit run markdownlint-cli2
```

자동 수정(`--fix`)을 쓰려면 markdownlint-cli2 자체도 설치해야 한다 (선택):

```bash
brew install markdownlint-cli2
markdownlint-cli2 --fix "**/*.md"
```

### 룰 설정

`.markdownlint-cli2.jsonc`에서 관리한다. 들여쓰기는 [Google docguide 스타일](https://google.github.io/styleguide/docguide/style.html) 적용
(unordered list `-` 뒤 3칸, ordered list `1.` 뒤 2칸, nested 4칸).

주요 비활성/완화 항목:

-   `MD013` (line-length): 200자로 완화. 코드 블록·테이블은 검사 제외
-   `MD025` (single-h1): frontmatter title + 본문 H1 사용을 위해 OFF
-   `MD060` (table-column-style): 한글 폭 계산 부정확으로 OFF

룰 추가/조정은 [markdownlint 룰 문서](https://github.com/DavidAnson/markdownlint/blob/main/doc/Rules.md) 참고.

## 브랜치 Preview (Netlify)

메인 사이트는 GitHub Pages(`https://chanheelee-dev.github.io`)가 담당하고,
Netlify는 `preview/*` 브랜치 전용 preview URL 생성에만 사용한다.

```bash
# 현재 브랜치를 preview 브랜치로 push
git push origin <현재브랜치>:preview/<이름>

# 예시
git push origin feat/new-post:preview/new-post
```

push 후 약 1~2분 내 Netlify가 빌드하여 고유 URL 생성. URL은 Netlify 대시보드에서 확인.

> `preview/` prefix가 없는 브랜치는 Netlify에 배포되지 않는다.

### Netlify CLI로 빌드 로그 확인

```bash
# 설치 (최초 1회)
npm install -g netlify-cli

# 인증 및 레포 연결 (최초 1회, repo root에서 실행)
netlify login
netlify link

# 빌드 로그 스트리밍
netlify logs:deploy
```

### Fallback: 로컬 터널 (Netlify 미작동 시)

```bash
bundle exec jekyll serve
ngrok http 4000
```

ngrok URL로 모바일 등 외부 네트워크에서 접근 가능. 단, 노트북이 켜져 있어야 한다.

## 수식 렌더링

MathJax를 사용한다. `_config.yml`에 설정되어 있으며, 마크다운에서 `$$...$$` 문법으로 수식을 작성한다.
