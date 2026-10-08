#!/usr/bin/env python3
"""Rebaseline Watcher voice catalogue: Ebb And Flow as Model Reference Voice."""
from __future__ import annotations

import csv
import json
import shutil
from pathlib import Path

import numpy as np
from resemblyzer import VoiceEncoder, preprocess_wav
from sklearn.metrics.pairwise import cosine_similarity

BASE = Path("/workspace/watcher-grey-harbour/voice-catalogue")
WORK = BASE / "_work"
AUDIO = WORK / "audio"
REF_WAV = BASE / "reference" / "ep439-Ebb-And-Flow.wav"

OLD_A = BASE / "groups" / "A-ep1-reference"
OLD_B = BASE / "groups" / "B-other-or-unassigned"
NEW_A = BASE / "groups" / "A-ebb-and-flow-reference"
NEW_B = BASE / "groups" / "B-other-or-unassigned"  # keep same B name; refill
FAILED = BASE / "failed-or-silent"

SIM_GROUP_A = 0.78

MANIFEST_FIELDS = [
    "index",
    "id",
    "title",
    "short_title",
    "wav",
    "transcript_file",
    "similarity_to_ebb_and_flow",
    "similarity_to_ep1_library_students_archived",
    "speech_sec",
    "group",
    "batch",
    "url",
]


def embed(encoder: VoiceEncoder, wav_path: Path) -> np.ndarray:
    wav = preprocess_wav(wav_path)
    if len(wav) < 1600:
        return np.zeros(256, dtype=np.float32)
    return np.asarray(encoder.embed_utterance(wav), dtype=np.float32)


def load_manifest(path: Path) -> list[dict]:
    rows = []
    if not path.exists():
        return rows
    with open(path, encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if line:
                rows.append(json.loads(line))
    return rows


def write_manifests(group_dir: Path, rows: list[dict]):
    rows = sorted(rows, key=lambda r: int(r["index"]))
    csv_path = group_dir / "manifest.csv"
    jsonl_path = group_dir / "manifest.jsonl"
    with open(csv_path, "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=MANIFEST_FIELDS, extrasaction="ignore")
        w.writeheader()
        for r in rows:
            w.writerow(r)
    with open(jsonl_path, "w", encoding="utf-8") as f:
        for r in rows:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")


def link_or_copy(src: Path, dst: Path):
    dst.parent.mkdir(parents=True, exist_ok=True)
    if dst.exists() or dst.is_symlink():
        dst.unlink()
    try:
        dst.hardlink_to(src)
    except OSError:
        try:
            dst.symlink_to(src.resolve())
        except OSError:
            shutil.copy2(src, dst)


def main():
    assert REF_WAV.exists(), f"missing reference {REF_WAV}"

    superseded_early = BASE / "groups" / "A-ep1-reference-SUPERSEDED"
    a_manifest = OLD_A / "manifest.jsonl"
    if not a_manifest.exists() and (superseded_early / "manifest.jsonl").exists():
        a_manifest = superseded_early / "manifest.jsonl"
    # Fall back to archived copies
    archive_dir_early = WORK / "archive-pre-ebb-rebaseline"
    if not a_manifest.exists() and (archive_dir_early / "old-A-manifest.jsonl").exists():
        a_manifest = archive_dir_early / "old-A-manifest.jsonl"
    b_manifest = OLD_B / "manifest.jsonl"
    if not b_manifest.exists() and (archive_dir_early / "old-B-manifest.jsonl").exists():
        b_manifest = archive_dir_early / "old-B-manifest.jsonl"

    old_a = load_manifest(a_manifest)
    old_b = load_manifest(b_manifest)
    all_old = {int(r["index"]): r for r in old_a + old_b}
    print(f"Loaded old speaking rows: {len(all_old)} (A={len(old_a)} B={len(old_b)}) from {a_manifest} / {b_manifest}")

    # Archive old A folder contents note; move aside if new A doesn't exist yet
    superseded = BASE / "groups" / "A-ep1-reference-SUPERSEDED"
    if OLD_A.exists() and not superseded.exists():
        OLD_A.rename(superseded)
        (superseded / "SUPERSEDED.md").write_text(
            "# SUPERSEDED\n\n"
            "This folder used **Library Students** (ep001 / `pWMZa1Lc7DU`) as the Model Reference Voice.\n"
            "CEC correction: **Ebb And Flow** (ep439 / `Ii0GPplYMSE`) is the correct Model Reference Voice.\n"
            "Current groups: `A-ebb-and-flow-reference/` and `B-other-or-unassigned/`.\n"
            "Old manifests here preserve `similarity_to_ep1` for comparison.\n",
            encoding="utf-8",
        )
        print(f"Renamed {OLD_A.name} -> {superseded.name}")
    elif OLD_A.exists() and superseded.exists():
        # already superseded somehow
        print("Superseded folder already exists; leaving OLD_A")

    # Archive old manifests + B transcripts before clearing B
    archive_dir = WORK / "archive-pre-ebb-rebaseline"
    archive_dir.mkdir(parents=True, exist_ok=True)
    for label, src in [("A", superseded if superseded.exists() else OLD_A), ("B", NEW_B)]:
        for name in ("manifest.csv", "manifest.jsonl"):
            pp = src / name
            if pp.exists():
                shutil.copy2(pp, archive_dir / f"old-{label}-{name}")

    # Preserve B transcripts (A transcripts live under superseded rename)
    b_transcript_archive = archive_dir / "B-transcripts"
    if (NEW_B / "transcripts").exists() and not b_transcript_archive.exists():
        shutil.copytree(NEW_B / "transcripts", b_transcript_archive)
        print(f"Archived B transcripts -> {b_transcript_archive}")

    # Wipe B audio/transcripts/manifests carefully (keep dir)
    if NEW_B.exists():
        for sub in ("audio", "transcripts"):
            d = NEW_B / sub
            if d.exists():
                shutil.rmtree(d)
        for name in ("manifest.csv", "manifest.jsonl"):
            pp = NEW_B / name
            if pp.exists():
                pp.unlink()
    NEW_A.mkdir(parents=True, exist_ok=True)
    for g in (NEW_A, NEW_B):
        (g / "audio").mkdir(parents=True, exist_ok=True)
        (g / "transcripts").mkdir(parents=True, exist_ok=True)

    print("Loading Resemblyzer VoiceEncoder (CPU)...")
    encoder = VoiceEncoder(device="cpu")
    ref_emb = embed(encoder, REF_WAV)
    print(f"Reference embed ok from {REF_WAV.name}")

    results = []
    moves = []
    for idx in sorted(all_old.keys()):
        row = all_old[idx]
        vid = row["id"]
        wav_name = Path(row["wav"]).name  # e.g. ep439-Ii0GPplYMSE.wav
        wav_src = AUDIO / wav_name
        if not wav_src.exists():
            # fallback search
            candidates = list(AUDIO.glob(f"ep{idx:03d}-*.wav"))
            if not candidates:
                raise FileNotFoundError(f"missing wav for index {idx} id {vid}")
            wav_src = candidates[0]
            wav_name = wav_src.name

        # transcript: find in superseded A or old B archive paths
        t_name = Path(row["transcript_file"]).name
        t_src = None
        for root in (superseded, archive_dir, BASE / "groups"):
            # search
            pass
        for cand in [
            superseded / "transcripts" / t_name,
            archive_dir / "B-transcripts" / t_name,
            WORK / "transcripts" / t_name if (WORK / "transcripts").exists() else None,
        ]:
            if cand and cand.exists():
                t_src = cand
                break

        if t_src is None:
            hits = list(BASE.rglob(t_name))
            hits = [h for h in hits if "A-ebb-and-flow" not in str(h)]
            if hits:
                t_src = hits[0]

        old_sim = row.get("similarity_to_ep1")
        old_group = row.get("group", "")
        if old_group.startswith("A"):
            old_label = "A"
        elif old_group.startswith("B"):
            old_label = "B"
        else:
            old_label = old_group

        emb = embed(encoder, wav_src)
        sim = float(cosine_similarity(ref_emb.reshape(1, -1), emb.reshape(1, -1))[0, 0])
        new_label = "A" if sim >= SIM_GROUP_A else "B"
        new_group = "A-ebb-and-flow-reference" if new_label == "A" else "B-other-or-unassigned"
        dest = NEW_A if new_label == "A" else NEW_B

        link_or_copy(wav_src, dest / "audio" / wav_name)
        if t_src and t_src.exists():
            link_or_copy(t_src, dest / "transcripts" / t_name)
        else:
            # write stub pointing to missing
            stub = dest / "transcripts" / t_name
            stub.write_text(
                f"# index: {idx}\n# id: {vid}\n# NOTE: transcript file not found during rebaseline; see superseded/archive\n",
                encoding="utf-8",
            )

        new_row = {
            "index": int(row["index"]),
            "id": row["id"],
            "title": row["title"],
            "short_title": row.get("short_title", ""),
            "wav": f"audio/{wav_name}",
            "transcript_file": f"transcripts/{t_name}",
            "similarity_to_ebb_and_flow": round(sim, 4),
            "similarity_to_ep1_library_students_archived": old_sim,
            "speech_sec": row.get("speech_sec"),
            "group": new_group,
            "batch": row.get("batch"),
            "url": row.get("url"),
        }
        results.append(new_row)

        if old_label != new_label:
            moves.append(
                {
                    "index": int(row["index"]),
                    "id": row["id"],
                    "short_title": row.get("short_title", ""),
                    "move": f"{old_label}->{new_label}",
                    "sim_old_ep1": old_sim,
                    "sim_new_ebb": round(sim, 4),
                }
            )

        if idx % 50 == 0 or idx in (1, 435, 436, 438, 439):
            print(f"  ep{idx:03d} sim={sim:.4f} -> {new_label}  ({row.get('short_title','')})")

    a_rows = [r for r in results if r["group"].startswith("A")]
    b_rows = [r for r in results if r["group"].startswith("B")]
    write_manifests(NEW_A, a_rows)
    write_manifests(NEW_B, b_rows)

    # Combined all-speaking results
    all_path = WORK / "rebaseline-ebb-and-flow-all.jsonl"
    with open(all_path, "w", encoding="utf-8") as f:
        for r in sorted(results, key=lambda x: int(x["index"])):
            f.write(json.dumps(r, ensure_ascii=False) + "\n")

    moves_csv = WORK / "rebaseline-moves.csv"
    with open(moves_csv, "w", newline="", encoding="utf-8") as f:
        fields = ["index", "id", "short_title", "move", "sim_old_ep1", "sim_new_ebb"]
        w = csv.DictWriter(f, fieldnames=fields)
        w.writeheader()
        for m in sorted(moves, key=lambda x: x["index"]):
            w.writerow(m)

    moves_jsonl = WORK / "rebaseline-moves.jsonl"
    with open(moves_jsonl, "w", encoding="utf-8") as f:
        for m in sorted(moves, key=lambda x: x["index"]):
            f.write(json.dumps(m, ensure_ascii=False) + "\n")

    summary = {
        "before": {"A": 369, "B": 65, "silent": 5},
        "after": {"A": len(a_rows), "B": len(b_rows), "silent": 5},
        "moves_count": len(moves),
        "moves_a_to_b": sum(1 for m in moves if m["move"] == "A->B"),
        "moves_b_to_a": sum(1 for m in moves if m["move"] == "B->A"),
        "key_titles": {},
    }
    key_ids = {
        "Ebb And Flow": "Ii0GPplYMSE",
        "Sea Surprises": "-oIpR9-nFVY",
        "Sky Ships": "mVevBlO2_7A",
        "Breathe While You Can": "kUjov3e0B5w",
        "Library Students": "pWMZa1Lc7DU",
    }
    by_id = {r["id"]: r for r in results}
    for title, vid in key_ids.items():
        r = by_id[vid]
        summary["key_titles"][title] = {
            "index": r["index"],
            "id": r["id"],
            "group": r["group"],
            "similarity_to_ebb_and_flow": r["similarity_to_ebb_and_flow"],
            "similarity_to_ep1_archived": r["similarity_to_ep1_library_students_archived"],
        }

    with open(WORK / "rebaseline-summary.json", "w", encoding="utf-8") as f:
        json.dump(summary, f, indent=2)

    print("\n=== DONE ===")
    print(json.dumps(summary, indent=2))
    print(f"Moves: {len(moves)} -> {moves_csv}")
    print(f"A={len(a_rows)} B={len(b_rows)}")


if __name__ == "__main__":
    main()
