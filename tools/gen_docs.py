import os, sys, hashlib, collections, datetime
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from meta import META, SIM_OVERRIDE
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)

def srcs(d):
    rtl, tb, ver = [], [], []
    for dp,_,fns in os.walk(d):
        for fn in fns:
            if not fn.endswith(('.v','.sv')): continue
            rel=os.path.relpath(os.path.join(dp,fn),d).replace('\\','/')
            if '/versions/' in '/'+rel: ver.append(rel)
            elif fn.startswith('tb_') or '/sim_1/' in '/'+rel: tb.append(rel)
            else: rtl.append(rel)
    return sorted(rtl), sorted(tb), sorted(ver)

# ---------- module map ----------
byname=collections.defaultdict(list); byhash=collections.defaultdict(list)
SKIP_TOP = {'.git','showcase','lib','tools','docs'}
for dp,dns,fns in os.walk('.'):
    parts = dp.split(os.sep)
    if len(parts) > 1 and parts[1] in SKIP_TOP: continue
    for fn in fns:
        if not fn.endswith(('.v','.sv')): continue
        p=os.path.join(dp,fn)[2:].replace('\\','/')
        proj=p.split('/')[0]
        byname[fn].append(proj)
        h=hashlib.md5(open(p,'rb').read()).hexdigest()
        byhash[(fn,h)].append(proj)
libfiles={f for f in os.listdir('lib/rtl')}
rows=[]
for fn,projs in byname.items():
    if len(projs)<2: continue
    variants=len([1 for (n,_h),v in byhash.items() if n==fn])
    rows.append((len(projs),fn,sorted(set(projs)),variants))
rows.sort(key=lambda r:(-r[0],r[1]))
ml=["# 모듈 중복 맵","",
    "같은 이름의 모듈이 여러 프로젝트에 복사되어 있습니다. Vivado 프로젝트마다 소스를 복사해 쓴 결과이며,",
    "**프로젝트별로 수정된 사본일 수 있으므로 의도적으로 유지**합니다. 어떤 프로젝트가 어떤 모듈을 썼는지 확인하는 용도입니다.",
    "","- **사본 수**: 날짜 폴더 전체에서 같은 파일명이 나타난 횟수 (`lib/`, `showcase/` 제외)",
    "- **내용 변형**: 그중 내용이 서로 다른 버전의 개수 (1이면 전부 동일, 2 이상이면 프로젝트별로 수정됨)",
    "- **lib/ 원본**: `lib/rtl/`에 임포트용 원본이 있는지",
    "",f"<sub>자동 생성: `tools/gen_module_map.py` · 기준일 {datetime.date.today()}</sub>","",
    "| 모듈 | 사본 수 | 내용 변형 | lib/ 원본 | 등장 프로젝트 |","|---|---|---|---|---|"]
for cnt,fn,projs,variants in rows:
    mark='O' if fn in libfiles else '-'
    ml.append(f"| `{fn}` | {cnt} | {variants} | {mark} | {', '.join(projs)} |")
os.makedirs('docs',exist_ok=True)
open('docs/module_map.md','w').write('\n'.join(ml)+'\n')

# ---------- per-folder README (없을 때만 생성) ----------
skipped = []
SIM={'Verilog':'Vivado xsim','SystemVerilog':'Vivado xsim'}
for folder,topic,lang,origin,status in META:
    rtl,tb,ver=srcs(folder)
    dt=f"{folder[:4]}-{folder[4:6]}-{folder[6:8]}"
    L=[f"# {folder} — {topic}","",
       "| 항목 | 내용 |","|---|---|",f"| 날짜 | {dt} |",f"| 언어 | {lang} |",
       f"| 출처 | {origin} |",f"| 상태 | {status} |",f"| 시뮬레이터 | {SIM_OVERRIDE.get(folder, SIM[lang])} |","",
       "## 설계 개요","","<!-- TODO: 무엇을 설계했고 무엇을 검증했는지. 커버한 기능 목록. -->","",
       "## 파일",""]
    if rtl:
        L.append("### RTL"); L+= [f"- `{p}`" for p in rtl]; L.append("")
    if tb:
        L.append("### Testbench"); L+= [f"- `{p}`" for p in tb]; L.append("")
    if ver:
        L.append("### 버전 기록 (`versions/`)"); L+= [f"- `{p}`" for p in ver]
        L.append(""); L.append("수정 이유와 배운 점은 [`versions/CHANGELOG.md`](versions/CHANGELOG.md) 참고."); L.append("")
    L+=["## 검증 결과","","<!-- TODO: 파형·콘솔 캡처를 docs/ 에 넣고 아래처럼 임베드",
        "![파형](docs/wave_01.png)","-->","",
        "## 배운 점","","<!-- TODO -->","","---","",
        "- 이 폴더의 모듈이 다른 프로젝트와 겹치는지: [`docs/module_map.md`](../docs/module_map.md)",
        "- 전체 인덱스: [`README.md`](../README.md)",""]
    rp = os.path.join(folder,'README.md')
    if os.path.exists(rp):
        skipped.append(folder)          # 사람이 채운 내용을 덮어쓰지 않는다
        continue
    open(rp,'w').write('\n'.join(L))
print("module_map rows:",len(rows),"| readmes created:",len(META)-len(skipped),"| kept:",len(skipped))

# ---------- root README ----------
rows=[]
for folder,topic,lang,origin,status in META:
    dt=f"{folder[:4]}-{folder[4:6]}-{folder[6:8]}"
    lg='SV' if lang=='SystemVerilog' else 'V'
    note='UVM' if folder in SIM_OVERRIDE else ''
    rows.append(f"| {dt} | [`{folder}`]({folder}/) | {topic} | {lg} | {origin} | {status} | {note} |")
tpl=open(os.path.join('docs','templates','root_README.md')).read()
open('README.md','w').write(tpl.replace('<!--INDEX-->', "\n".join(rows)))
print("root README rows:", len(rows))
