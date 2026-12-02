#!/usr/bin/env python3
"""
과제 발표자료(PPTX)를 슬라이드 JPEG + 텍스트로 변환해 homework/ 에 넣는다.

왜 필요한가: PPTX 원본은 보드 동작 MP4 가 박혀 있어 100~160MB 가 되고,
GitHub 은 파일당 100MB 가 하드 제한이다. 슬라이드만 이미지로 뽑으면 1/50 로 줄고
README 에서 바로 보인다.

필요한 것: libreoffice(soffice), poppler-utils(pdftoppm), python-pptx

사용법:
    python3 tools/pptx_to_slides.py <pptx 가 있는 폴더> [작업폴더]

처리 순서:
    1. PPTX 사본에서 동영상(mp4 등)의 내용만 비운다 (경로·rels 는 유지 → LibreOffice 가 정상 변환)
    2. soffice 로 PDF 변환
    3. pdftoppm 으로 100 DPI JPEG(quality 72) 렌더링
    4. python-pptx 로 슬라이드 텍스트 추출 (이미지는 검색이 안 되므로 slides.txt 로 함께 보관)

그 다음 tools/map.py 의 MAP 에 (원본 stem, HW 폴더명, 제목, 관련 날짜 폴더, 확신도, 영상 여부)
를 추가하고 tools/build.py 를 돌리면 homework/ 구조와 README 가 생성된다.
"""
import os, sys, glob, shutil, subprocess, zipfile

VIDEO_EXT = ('.mp4', '.avi', '.mov', '.wmv', '.m4v', '.mkv', '.webm')
DPI, QUALITY = 100, 72


def strip_videos(src, dst):
    """동영상 파트의 내용만 비운 사본을 만든다. 제거한 (경로, 크기) 목록을 돌려준다."""
    removed = []
    with zipfile.ZipFile(src) as zin, zipfile.ZipFile(dst, 'w', zipfile.ZIP_DEFLATED) as zout:
        for it in zin.infolist():
            data = zin.read(it.filename)
            if it.filename.lower().endswith(VIDEO_EXT):
                removed.append((it.filename, len(data)))
                data = b''
            zout.writestr(it, data)
    return removed


def extract_text(pptx_path, out_path):
    from pptx import Presentation
    pres = Presentation(pptx_path)
    with open(out_path, 'w') as fh:
        for i, slide in enumerate(pres.slides, 1):
            fh.write(f'--- slide {i} ---\n')
            for sh in slide.shapes:
                if sh.has_text_frame and sh.text_frame.text.strip():
                    fh.write(sh.text_frame.text.strip() + '\n')
                if sh.has_table:
                    for row in sh.table.rows:
                        cells = [c.text.strip() for c in row.cells]
                        if any(cells):
                            fh.write(' | '.join(cells) + '\n')
            fh.write('\n')


def main(srcdir, workdir='pptwork'):
    for d in ('nov', 'pdf', 'jpg', 'txt'):
        os.makedirs(os.path.join(workdir, d), exist_ok=True)
    files = sorted(glob.glob(os.path.join(srcdir, '*.pptx')))
    if not files:
        sys.exit(f'PPTX 가 없습니다: {srcdir}')

    for src in files:
        stem = os.path.splitext(os.path.basename(src))[0]
        nov = os.path.join(workdir, 'nov', stem + '.pptx')
        removed = strip_videos(src, nov)
        o, n = os.path.getsize(src), os.path.getsize(nov)
        tag = f'영상 {len(removed)}개 제거' if removed else '영상 없음'
        print(f'{o/1048576:8.1f} MB -> {n/1048576:7.2f} MB  {tag:14s} {stem}')

    subprocess.run(['soffice', '--headless', '--convert-to', 'pdf',
                    '--outdir', os.path.join(workdir, 'pdf')]
                   + glob.glob(os.path.join(workdir, 'nov', '*.pptx')),
                   check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    for pdf in sorted(glob.glob(os.path.join(workdir, 'pdf', '*.pdf'))):
        stem = os.path.splitext(os.path.basename(pdf))[0]
        outdir = os.path.join(workdir, 'jpg', stem)
        os.makedirs(outdir, exist_ok=True)
        subprocess.run(['pdftoppm', '-jpeg', '-jpegopt', f'quality={QUALITY}',
                        '-r', str(DPI), pdf, os.path.join(outdir, 'slide')], check=False)
        extract_text(os.path.join(workdir, 'nov', stem + '.pptx'),
                     os.path.join(workdir, 'txt', stem + '.txt'))
        print(f'  {len(glob.glob(os.path.join(outdir, "*.jpg"))):3d}장  {stem}')


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    main(*sys.argv[1:3])
