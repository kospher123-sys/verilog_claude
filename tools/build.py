import os, sys, shutil, glob, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from map import MAP
REPO=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
WORK=os.environ.get('PPTWORK','/home/claude/pptconv')
HW=os.path.join(REPO,'homework')
os.makedirs(HW, exist_ok=True)
slides_txt = {}
rows=[]
for stem, folder, title, datefolder, conf, hasvid in MAP:
    d=os.path.join(HW,folder); sd=os.path.join(d,'slides')
    os.makedirs(sd, exist_ok=True)
    imgs=sorted(glob.glob(os.path.join(WORK,'jpg',stem,'slide-*.jpg')))
    for i,src in enumerate(imgs,1):
        shutil.copy(src, os.path.join(sd, f'slide-{i:02d}.jpg'))
    # 슬라이드 텍스트
    tsrc=os.path.join(WORK,'txt',stem+'.txt')
    if os.path.exists(tsrc): shutil.copy(tsrc, os.path.join(d,'slides.txt'))
    # README
    L=[f"# {folder} — {title}","",
       "| 항목 | 내용 |","|---|---|",
       f"| 슬라이드 | {len(imgs)}장 |",
       f"| 관련 실습 | [`{datefolder}`](../../{datefolder}/) ({conf}) |",
       f"| 원본 PPTX | 레포에 포함하지 않음 (로컬 보관) |"]
    if hasvid:
        L.append("| 영상 | 원본 PPTX 에 보드 동작 영상이 포함돼 있습니다 (레포에는 없음) |")
    L += ["","슬라이드 안의 텍스트는 [`slides.txt`](slides.txt) 에서 검색할 수 있습니다 (이미지는 검색되지 않음).","",
          "## 슬라이드",""]
    for i in range(1,len(imgs)+1):
        L.append(f"![slide {i}](slides/slide-{i:02d}.jpg)")
        L.append("")
    L += ["---","", f"- 관련 실습 폴더: [`{datefolder}`](../../{datefolder}/)",
          "- 과제 전체 목록: [`homework/README.md`](../README.md)",
          "- 전체 인덱스: [`README.md`](../../README.md)",""]
    open(os.path.join(d,'README.md'),'w').write('\n'.join(L))
    size=sum(os.path.getsize(p) for p in glob.glob(os.path.join(sd,'*.jpg')))
    rows.append((folder,title,len(imgs),datefolder,conf,hasvid,size))

# 과제 인덱스
tot=sum(r[6] for r in rows); totn=sum(r[2] for r in rows)
L=["# homework — 수업 제출 과제 발표자료","",
   "수업 중 제출한 과제 발표자료(PPT)를 **슬라이드 이미지로 변환**해 보관한 폴더입니다.","",
   "## 왜 이미지인가",""
   ,"- 원본 PPTX 18개 합계가 **약 449 MB** 입니다. GitHub 은 파일 하나당 100 MB 가 하드 제한이라 2개는 푸시 자체가 불가능합니다.",
   "- 큰 파일의 대부분은 **PPT 에 박아 넣은 보드 동작 MP4 영상**이었습니다 (예: `STOP_WATCH_WATCH` 160 MB 중 149 MB).",
   "- 슬라이드를 100 DPI JPEG 로 렌더링하면 전체가 " + f"**약 {tot/1048576:.0f} MB** 로 줄고, GitHub README 에서 **클릭 없이 바로 보입니다.** PPTX 는 다운로드만 됩니다.",
   "- 이미지는 텍스트 검색이 되지 않으므로, 각 폴더에 슬라이드 텍스트를 `slides.txt` 로 함께 두었습니다.",
   "","원본 PPTX 와 영상은 레포에 넣지 않고 로컬에 보관합니다. 변환은 [`../tools/pptx_to_slides.py`](../tools/pptx_to_slides.py) 로 재현할 수 있습니다.",
   "","## 목록","",
   f"총 {len(rows)}개 과제 · 슬라이드 {totn}장 · {tot/1048576:.1f} MB","",
   "| 과제 | 제목 | 슬라이드 | 관련 실습 | 매핑 | 영상 |","|---|---|---|---|---|---|"]
for folder,title,n,datefolder,conf,hasvid,_ in rows:
    L.append(f"| [`{folder}`]({folder}/) | {title} | {n}장 | [`{datefolder}`](../{datefolder}/) | {conf} | {'O' if hasvid else '-'} |")
L += ["","**매핑** 열이 `추정` 인 항목은 과제 번호와 실습 날짜 폴더의 대응을 슬라이드 제목·내용으로 추측한 것입니다. 틀렸으면 고쳐 주세요.",""]
open(os.path.join(HW,'README.md'),'w').write('\n'.join(L))
print(f"생성 완료: {len(rows)}개 폴더, 슬라이드 {totn}장, {tot/1048576:.1f} MB")
