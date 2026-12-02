# 레포 운영 수칙

2026-12-02 재구성 중 실제로 터진 사고 3건에서 나온 수칙입니다. 재발을 막는 것이 목적입니다.

---

## 1. `git pull` 전에 무엇이 바뀔지 먼저 본다

**터진 일** 재구성 결과를 로컬에 반영하려고 `pull` 했더니 **발표자료 PPT 3개(791 KB)와 `CLAUDE.md`, `.claude/settings.json`, `.vscode/settings.json` 이 디스크에서 지워졌다.**

**원인** `.xpr` 백업·복원에만 신경 쓰고, **원격에 이미 있던 삭제 커밋**(`e851d93` "Remove pptx and editor/AI config files")을 확인하지 않았다. 로컬은 그 커밋의 부모에 있었으므로 pull 이 그 삭제까지 한꺼번에 적용했다.

**수칙**

```powershell
git fetch
git diff --stat HEAD origin/main      # delete 항목에 지워지면 안 되는 게 있는지 본다
git pull
```

`git fetch` 는 받아올 내용만 가져오고 **작업 폴더는 건드리지 않는다.** 이 레포는 push 가 주 방향이고 pull 은 드물기 때문에, 이 확인이 자주 할 일은 아니다.

**복구 방법** 삭제 커밋의 부모에서 되살린다.

```powershell
git checkout <삭제커밋>^ -- "되살릴경로1" "되살릴경로2"
git reset                             # 스테이징만 해제, 파일은 디스크에 남는다
```

`.gitignore` 에 들어 있는 경로면 다시 커밋되지 않는다.

---

## 2. 추적 해제 커밋을 받을 때만 `sync_local.ps1` 을 쓴다

**상황** `.gitignore` 에 패턴을 추가하면서 **기존에 추적 중이던 파일을 git 에서 삭제**하는 커밋은, pull 할 때 그 파일을 디스크에서도 지운다. `.xpr` 26개가 그런 경우였다 — 로컬에서는 실제 작업 파일이다.

**수칙** 그런 커밋을 받을 때만:

```powershell
powershell -ExecutionPolicy Bypass -File .\tools\sync_local.ps1
```

`.xpr` / `.wcfg` 를 `%TEMP%` 에 백업 → pull → 복원한다. **평소 pull 에는 쓰지 않는다.** 이제 `.xpr` 은 `.gitignore` 에 있으므로 git 이 더는 건드리지 않는다.

백업 폴더는 **Vivado 로 프로젝트 하나를 열어 정상 동작을 확인한 뒤** 지운다.

---

## 3. 커밋 전에 `git status` 로 무엇이 들어가는지 본다

**터진 일 (2건)**

- `tools/__pycache__/meta.cpython-313.pyc` — `gen_docs.py` 를 돌린 뒤 생긴 캐시가 커밋됨
- `20261001_adder/고근영_HW1_8bit_adder.pptx` (10.87 MB) — 슬라이드 이미지와 중복인 원본이 커밋됨

**수칙** 큰 파일이나 생성물은 커밋 전에 확인한다.

```powershell
git status --short
git diff --cached --stat | Select-Object -Last 3
```

**큰 파일은 한 번 커밋하면 되돌리기 어렵다.** `git rm` 으로 지워도 **히스토리에는 그대로 남아** clone 할 때마다 전송된다. 지금 `.git` 이 35 MB 인데 그중 10 MB 가 이미 지운 PPTX 다. 완전히 없애려면 `git filter-repo` 로 히스토리를 다시 써야 하고, 커밋 해시가 전부 바뀌어 로컬을 강제로 맞춰야 한다. **10 MB 라면 그냥 두는 게 낫지만, 100 MB 라면 그렇지 않다.**

### GitHub 용량 한도

| | 값 |
|---|---|
| 파일 하나 | **100 MB 초과 시 푸시 거부** · 50 MB 부터 경고 |
| 레포 권장 | 1 GB 미만 |
| 현재 | 작업 트리 34 MB · `.git` 35 MB |

---

## 4. 생성 스크립트는 사람이 쓴 내용을 덮어쓰지 않는다

**터진 일** `tools/gen_docs.py` 가 날짜 폴더 README 를 **매번 새로 써서**, `설계 개요` · `배운 점` 을 채우고 재생성하면 전부 날아갈 구조였다.

**수칙** 생성 스크립트를 고칠 때는 "이미 있는 파일을 어떻게 하는가"를 먼저 정한다.

| 파일 | 동작 |
|---|---|
| 날짜 폴더 `README.md` | **없을 때만 생성** (있으면 건너뜀) |
| 루트 `README.md` | 매번 재생성 — 내용은 `docs/templates/root_README.md` + `tools/meta.py` 에서 나온다 |
| `docs/module_map.md` | 매번 재생성 (파일 해시로 계산) |
| `docs/todo.md` | 매번 재생성 (각 파일의 TODO 주석을 수집) |
| `versions/CHANGELOG.md` | 생성하지 않음 — 직접 작성 |

재생성 후 `git status` 가 비어 있어야 정상이다(멱등). 비어 있지 않으면 스크립트가 무언가를 바꾼 것이므로 내용을 확인한다.

**루트 README 를 고칠 때는** `README.md` 가 아니라 `docs/templates/root_README.md` 를 고친다. 인덱스 표의 행은 `tools/meta.py` 의 `META` 에서 나온다.

---

## 5. 새 실습 폴더를 추가하는 순서

1. 로컬에 `YYYYMMDD_주제/` 를 만들고 작업한다
2. `tools/meta.py` 의 `META` 에 한 줄 추가: `(폴더명, 주제, 언어, 출처, 상태)`
   - VCS 등 다른 시뮬레이터면 `SIM_OVERRIDE` 에도 추가
3. `python3 tools/gen_docs.py` — 폴더 README 생성 + 루트 인덱스 · module_map · todo 갱신
4. README 의 `설계 개요` 를 채운다 (`배운 점` 은 나중에 채워도 된다)
5. `git status` 확인 후 커밋

## 6. 과제 PPT 를 추가하는 순서

1. `python3 tools/pptx_to_slides.py <PPTX 가 있는 폴더>` — 영상 제거 → PDF → JPEG + 텍스트
2. `tools/map.py` 의 `MAP` 에 한 줄 추가: `(원본 stem, HW 폴더명, 제목, 관련 날짜 폴더, 확신도, 영상 여부)`
3. `python3 tools/build.py` — `homework/` 폴더 · README · 인덱스 생성
4. **PPTX 원본은 커밋하지 않는다** (`.gitignore` 의 `*.pptx`)
