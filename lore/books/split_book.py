#!/usr/bin/env python3
"""Split a big book PDF into numbered page-range pieces under a size limit,
extract text per piece (pdftotext, plus tesseract OCR for image-only pages),
and write a README.md listing the pieces.

Usage: split_book.py SOURCE.pdf OUTDIR [--limit-mb 95] [--title "Book title"] [--drive-id ID]
Pieces:  OUTDIR/part-01_p001-060.pdf, text in OUTDIR/text/part-01_p001-060.txt
Needs: qpdf, pdfinfo, pdftotext, pdftoppm, tesseract (all installed on the box).
"""
import argparse, math, os, subprocess, sys, tempfile

def run(*a, **k):
    return subprocess.run(a, check=True, capture_output=True, text=True, **k).stdout

def pages(pdf):
    for line in run("pdfinfo", pdf).splitlines():
        if line.startswith("Pages:"):
            return int(line.split()[1])
    raise SystemExit("no page count")

def make_piece(src, a, b, out):
    subprocess.run(["qpdf", "--empty", "--pages", src, f"{a}-{b}", "--", out], check=True)
    return os.path.getsize(out)

def text_for(piece, first_page, n, tmpd):
    chunks = []
    for i in range(1, n + 1):
        t = run("pdftotext", "-layout", "-f", str(i), "-l", str(i), piece, "-")
        how = "text"
        if len(t.strip()) < 20:  # image-only page -> OCR
            img = os.path.join(tmpd, "pg")
            subprocess.run(["pdftoppm", "-r", "200", "-gray", "-f", str(i), "-l", str(i),
                            "-singlefile", "-png", piece, img], check=True)
            t = run("tesseract", img + ".png", "-", "--psm", "3")
            os.remove(img + ".png")
            how = "ocr"
        chunks.append(f"=== book page {first_page + i - 1:03d} ({how}) ===\n{t.strip()}\n")
    return "\n".join(chunks)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src"); ap.add_argument("outdir")
    ap.add_argument("--limit-mb", type=float, default=95)
    ap.add_argument("--title", default=""); ap.add_argument("--drive-id", default="")
    ap.add_argument("--no-text", action="store_true")
    a = ap.parse_args()
    limit = int(a.limit_mb * 1024 * 1024)
    os.makedirs(os.path.join(a.outdir, "text"), exist_ok=True)
    total, size = pages(a.src), os.path.getsize(a.src)
    est = math.ceil(size / limit)
    per = max(1, math.ceil(total / est))
    rows, start, k = [], 1, 1
    while start <= total:
        end = min(total, start + per - 1)
        while True:
            tmp = os.path.join(a.outdir, f".tmp-part.pdf")
            sz = make_piece(a.src, start, end, tmp)
            if sz < limit or end == start:
                break
            end = start + max(0, int((end - start) * 0.85))
        name = f"part-{k:02d}_p{start:03d}-{end:03d}"
        os.replace(tmp, os.path.join(a.outdir, name + ".pdf"))
        rows.append((name, start, end, sz))
        print(f"{name}.pdf  {sz/1048576:.1f} MiB", flush=True)
        start, k = end + 1, k + 1
    if not a.no_text:
        with tempfile.TemporaryDirectory() as td:
            for name, s, e, _ in rows:
                txt = text_for(os.path.join(a.outdir, name + ".pdf"), s, e - s + 1, td)
                open(os.path.join(a.outdir, "text", name + ".txt"), "w").write(txt)
    with open(os.path.join(a.outdir, "README.md"), "w") as f:
        f.write(f"# {a.title or os.path.basename(a.src)}\n\n")
        if a.drive_id: f.write(f"Drive file ID: `{a.drive_id}`\n\n")
        f.write(f"Source: {os.path.basename(a.src)}, {size:,} bytes ({size/1048576:.1f} MiB), {total} pages.\n")
        f.write(f"Split into {len(rows)} pieces, each under {a.limit_mb:g} MiB.\n\n")
        f.write("| Piece | Pages | Size | Text |\n|---|---|---|---|\n")
        for name, s, e, sz in rows:
            f.write(f"| {name}.pdf | {s}-{e} | {sz/1048576:.1f} MiB | text/{name}.txt |\n")
    print("done")

if __name__ == "__main__":
    main()
