# 글감

쓰던 글을 저장해 두고 나중에 같은 주제에서 이어 쓴다. `writing/` 아래에 주제별 디렉터리를 하나씩 둔다.

```text
writing/
└── <topic>/
    ├── purpose.md
    ├── draft.md
    ├── structure.md
    └── references/
```

-   `purpose.md`: 글의 목적, 주요 타겟 audience, 컨텐츠 전략 등을 자유롭게 작성.
-   `draft.md`: 본문 컨텐츠
-   `structure.md`: 본문의 논리적인 구조 구상.
-   `references/`: 참고자료 모음
    -   (예시) 링크(외부 URL, 내부 컨텐츠 상대경로),

다시 쓰기 시작할 때는 같은 주제의 디렉터리를 열어 세 파일을 읽고, 바뀐 내용을 해당 파일에 저장한다.

`writing/`은 사이트 빌드에서 제외한다. 공개 저장소에 커밋한 글감은 GitHub에서 볼 수 있다.
