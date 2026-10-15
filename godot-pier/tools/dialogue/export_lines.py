#!/usr/bin/env python3
"""Export the Watcher's speakable lines for the voice pipeline.

    python3 tools/dialogue/export_lines.py            # dialogue/watcher.json -> dialogue/lines.json
    python3 tools/dialogue/export_lines.py --check    # exit 1 if lines.json is out of date

lines.json is exactly [{"id": "...", "text": "..."}], Watcher lines only, in watcher.json order.
Text is made speakable: each display line break becomes a natural pause (the line's own full stop or comma is kept;
a line with no closing punctuation gets a comma if the next line runs on in lower case, else a full stop),
dashes become commas, ellipses become full stops, and any stage direction in (...) or [...] or markup is refused.
tests/test_dialogue.gd checks the same rules from inside Godot.
"""
import json, re, sys, pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
SRC = ROOT / "dialogue" / "watcher.json"
DST = ROOT / "dialogue" / "lines.json"
BAD = re.compile(r"[\[\]{}<>*_#|~\"()0-9\\]")


def speakable(text: str) -> str:
    parts = [p.strip() for p in text.replace("\r", "").split("\n") if p.strip()]
    out = []
    for i, p in enumerate(parts):
        p = p.replace("\u2026", ".").replace("...", ".")
        p = re.sub(r"\s*[\u2014\u2013]\s*", ", ", p)
        if not re.search(r"[.!?,;:]$", p):
            nxt = parts[i + 1] if i + 1 < len(parts) else ""
            p += "," if nxt[:1].islower() else "."
        out.append(p)
    s = " ".join(out)
    s = re.sub(r"\s+", " ", s).strip()
    if BAD.search(s):
        raise ValueError("not speakable (markup, digits or stage direction): %r" % s)
    return s


def build() -> list:
    doc = json.loads(SRC.read_text(encoding="utf-8"))
    return [{"id": n["id"], "text": speakable(n["text"])} for n in doc["nodes"] if n.get("speaker") == "watcher"]


def main() -> int:
    lines = build()
    text = json.dumps(lines, indent=1, ensure_ascii=False) + "\n"
    if "--check" in sys.argv:
        ok = DST.exists() and DST.read_text(encoding="utf-8") == text
        print("lines.json up to date" if ok else "lines.json is OUT OF DATE: run tools/dialogue/export_lines.py")
        return 0 if ok else 1
    DST.write_text(text, encoding="utf-8")
    print("wrote %s: %d Watcher lines" % (DST, len(lines)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
