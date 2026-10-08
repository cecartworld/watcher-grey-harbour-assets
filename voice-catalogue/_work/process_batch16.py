#!/usr/bin/env python3
"""Process voice-catalogue batch 16 (playlist indices 376-400). Appends to group manifests."""
from __future__ import annotations

import csv
import json
import re
import shutil
from pathlib import Path

import numpy as np
import soundfile as sf
from faster_whisper import WhisperModel
from resemblyzer import VoiceEncoder, preprocess_wav
from sklearn.metrics.pairwise import cosine_similarity

BASE = Path("/workspace/watcher-grey-harbour/voice-catalogue")
WORK = BASE / "_work"
AUDIO = WORK / "audio"
REF_WAV = BASE / "reference" / "ep001-Library-Students.wav"
GROUP_A = BASE / "groups" / "A-ep1-reference"
GROUP_B = BASE / "groups" / "B-other-or-unassigned"
FAILED = BASE / "failed-or-silent"

SIM_GROUP_A = 0.78
MIN_TRANSCRIPT_CHARS = 8
MIN_SPEECH_SEC = 0.4
RMS_FLOOR = 1e-4

WHISPER_MODEL = "base"
DEVICE = "cpu"
COMPUTE_TYPE = "int8"

MANIFEST_FIELDS = [
    "index",
    "id",
    "title",
    "short_title",
    "wav",
    "transcript_file",
    "similarity_to_ep1",
    "speech_sec",
    "group",
    "batch",
    "url",
]


def load_episodes(lo=376, hi=400):
    eps = []
    with open(WORK / "public-episodes.jsonl") as f:
        for line in f:
            e = json.loads(line)
            if lo <= e["index"] <= hi:
                eps.append(e)
    return sorted(eps, key=lambda x: x["index"])


def short_title(title: str) -> str:
    m = re.search(r'["""]([^"""]+)["""]', title)
    if m:
        return m.group(1).strip()
    t = title
    for prefix in [
        "The Watcher Of Grey Harbour - ",
        "The Watcher of Grey Harbour - ",
        "The Watcher Of Grey Harbour- ",
        "The Watcher Of Grey Harbour ",
    ]:
        if t.startswith(prefix):
            t = t[len(prefix) :]
    t = t.split("#")[0].strip()
    if t.lower().startswith("by cec"):
        t = ""
    t = re.sub(r"\s*by CEC.*$", "", t, flags=re.I).strip()
    return t or title[:60]


def rms_energy(wav_path: Path) -> float:
    data, sr = sf.read(str(wav_path), dtype="float32")
    if data.ndim > 1:
        data = data.mean(axis=1)
    return float(np.sqrt(np.mean(data**2)))


def transcribe(model: WhisperModel, wav_path: Path):
    segments, info = model.transcribe(
        str(wav_path),
        language="en",
        vad_filter=True,
        vad_parameters=dict(min_silence_duration_ms=300),
        beam_size=1,
    )
    parts = []
    speech_sec = 0.0
    for seg in segments:
        text = (seg.text or "").strip()
        if text:
            parts.append(text)
            speech_sec += max(0.0, float(seg.end) - float(seg.start))
    transcript = " ".join(parts).strip()
    return transcript, speech_sec, float(getattr(info, "duration", 0) or 0)


def embed(encoder: VoiceEncoder, wav_path: Path) -> np.ndarray:
    wav = preprocess_wav(wav_path)
    if len(wav) < 1600:
        return np.zeros(256, dtype=np.float32)
    emb = encoder.embed_utterance(wav)
    return np.asarray(emb, dtype=np.float32)


def ensure_group_dirs(g: Path):
    (g / "audio").mkdir(parents=True, exist_ok=True)
    (g / "transcripts").mkdir(parents=True, exist_ok=True)


def load_existing_manifest(group_dir: Path) -> list[dict]:
    jsonl_path = group_dir / "manifest.jsonl"
    rows = []
    if jsonl_path.exists():
        with open(jsonl_path, encoding="utf-8") as f:
            for line in f:
                line = line.strip()
                if line:
                    rows.append(json.loads(line))
    return rows


def write_manifests(group_dir: Path, rows: list[dict]):
    rows = sorted(rows, key=lambda r: r["index"])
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


def append_failed_list(failed_rows: list[dict]):
    list_path = FAILED / "LIST.md"
    existing = list_path.read_text(encoding="utf-8") if list_path.exists() else ""
    # Keep header; rebuild table from existing data rows + new, unique by index
    header_lines = [
        "# Failed or silent",
        "",
        "Episodes with no Watcher dialogue, muted, music-only, or extract/ASR failure.",
        "",
        "| index | id | title | reason |",
        "|-------|----|-------|--------|",
    ]
    by_index = {}
    for line in existing.splitlines():
        if line.startswith("|") and not line.startswith("| index") and not line.startswith("|---"):
            parts = [p.strip() for p in line.strip("|").split("|")]
            if len(parts) >= 4 and parts[0].isdigit():
                by_index[int(parts[0])] = line
    for fr in failed_rows:
        t = (fr.get("short_title") or fr.get("title") or "").replace("|", "/")
        reason = fr.get("reason", "").replace("|", "/")
        by_index[fr["index"]] = f"| {fr['index']} | `{fr['id']}` | {t} | {reason} |"
    lines = header_lines + [by_index[k] for k in sorted(by_index)] + [""]
    list_path.write_text("\n".join(lines), encoding="utf-8")


def main():
    ensure_group_dirs(GROUP_A)
    ensure_group_dirs(GROUP_B)
    FAILED.mkdir(parents=True, exist_ok=True)

    print("Loading Whisper model:", WHISPER_MODEL)
    model = WhisperModel(WHISPER_MODEL, device=DEVICE, compute_type=COMPUTE_TYPE)
    print("Loading Resemblyzer VoiceEncoder (CPU)...")
    encoder = VoiceEncoder(device="cpu")

    print("Embedding reference:", REF_WAV)
    ref_emb = embed(encoder, REF_WAV)
    ref_norm = float(np.linalg.norm(ref_emb))
    print(f"  ref embedding L2={ref_norm:.4f}")

    eps = load_episodes(376, 400)
    results = []
    failed_rows = []
    group_a_new = []
    group_b_new = []

    existing_a = load_existing_manifest(GROUP_A)
    existing_b = load_existing_manifest(GROUP_B)
    existing_a_ids = {r["id"] for r in existing_a}
    existing_b_ids = {r["id"] for r in existing_b}

    for e in eps:
        idx = e["index"]
        vid = e["id"]
        title = e["title"]
        st = short_title(title)
        wav = AUDIO / f"ep{idx:03d}-{vid}.wav"
        print(f"\n=== ep{idx:03d} {vid} | {st} ===")

        row_base = {
            "index": idx,
            "id": vid,
            "title": title,
            "short_title": st,
            "url": e.get("url", ""),
            "batch": "voice-16",
            "source_mp4": e.get("filepath", ""),
        }

        if not wav.exists():
            reason = "extract_fail: wav missing"
            print("  FAIL:", reason)
            failed_rows.append({**row_base, "reason": reason})
            results.append({**row_base, "status": "fail", "reason": reason})
            continue

        energy = rms_energy(wav)
        print(f"  RMS={energy:.6f}")

        try:
            transcript, speech_sec, duration = transcribe(model, wav)
        except Exception as ex:
            reason = f"asr_fail: {type(ex).__name__}: {ex}"
            print("  FAIL:", reason)
            failed_rows.append({**row_base, "reason": reason})
            results.append({**row_base, "status": "fail", "reason": reason})
            continue

        print(f"  speech_sec={speech_sec:.2f} duration={duration:.2f}")
        print(f"  transcript: {transcript[:160]!r}")

        if (
            energy < RMS_FLOOR
            or speech_sec < MIN_SPEECH_SEC
            or len(transcript) < MIN_TRANSCRIPT_CHARS
        ):
            if energy < RMS_FLOOR:
                reason = "silent: near-zero audio energy"
            elif speech_sec < MIN_SPEECH_SEC and len(transcript) < MIN_TRANSCRIPT_CHARS:
                reason = "no_speech_or_music_only: ASR empty / negligible speech"
            elif len(transcript) < MIN_TRANSCRIPT_CHARS:
                reason = "no_dialogue: ASR returned negligible text"
            else:
                reason = "no_speech_or_music_only: negligible voiced duration"
            print("  -> failed-or-silent:", reason)
            failed_rows.append(
                {
                    **row_base,
                    "reason": reason,
                    "transcript": transcript,
                    "speech_sec": round(speech_sec, 3),
                    "rms": energy,
                }
            )
            results.append(
                {
                    **row_base,
                    "status": "silent",
                    "reason": reason,
                    "transcript": transcript,
                    "speech_sec": round(speech_sec, 3),
                    "rms": energy,
                }
            )
            continue

        try:
            emb = embed(encoder, wav)
            sim = float(cosine_similarity(ref_emb.reshape(1, -1), emb.reshape(1, -1))[0, 0])
        except Exception as ex:
            reason = f"embed_fail: {type(ex).__name__}: {ex}"
            print("  FAIL:", reason)
            failed_rows.append({**row_base, "reason": reason, "transcript": transcript})
            results.append({**row_base, "status": "fail", "reason": reason})
            continue

        print(f"  similarity_to_ep1={sim:.4f}")

        if sim >= SIM_GROUP_A:
            group = "A-ep1-reference"
            group_dir = GROUP_A
            target_list = group_a_new
        else:
            group = "B-other-or-unassigned"
            group_dir = GROUP_B
            target_list = group_b_new

        wav_name = f"ep{idx:03d}-{vid}.wav"
        tx_name = f"ep{idx:03d}-{vid}.txt"
        dest_wav = group_dir / "audio" / wav_name
        shutil.copy2(wav, dest_wav)
        tx_path = group_dir / "transcripts" / tx_name
        tx_body = (
            f"# ep{idx:03d} | {st}\n"
            f"# id: {vid}\n"
            f"# url: {e.get('url','')}\n"
            f"# similarity_to_ep1: {sim:.4f}\n"
            f"# group: {group}\n"
            f"# ASR: faster-whisper/{WHISPER_MODEL} (auto; not speaker-diarized)\n"
            f"\n{transcript}\n"
        )
        tx_path.write_text(tx_body, encoding="utf-8")

        manifest_row = {
            **row_base,
            "wav": f"audio/{wav_name}",
            "transcript_file": f"transcripts/{tx_name}",
            "similarity_to_ep1": round(sim, 4),
            "speech_sec": round(speech_sec, 3),
            "group": group,
            "transcript": transcript,
        }
        target_list.append(manifest_row)
        results.append({**manifest_row, "status": "ok"})
        print(f"  -> {group}")

    # Merge + rewrite manifests (keep prior rows, add batch-16)
    merged_a = [r for r in existing_a if r["id"] not in {x["id"] for x in group_a_new}]
    merged_a.extend(group_a_new)
    merged_b = [r for r in existing_b if r["id"] not in {x["id"] for x in group_b_new}]
    merged_b.extend(group_b_new)
    write_manifests(GROUP_A, merged_a)
    write_manifests(GROUP_B, merged_b)

    append_failed_list(failed_rows)

    out_jsonl = WORK / "batch-16-results.jsonl"
    with open(out_jsonl, "w", encoding="utf-8") as f:
        for r in results:
            f.write(json.dumps(r, ensure_ascii=False) + "\n")

    print("\n=== SUMMARY ===")
    print(f"processed: {len(eps)}")
    print(f"Group A this batch: {len(group_a_new)}")
    print(f"Group B this batch: {len(group_b_new)}")
    print(f"failed/silent this batch: {len(failed_rows)}")
    print(f"cumulative A: {len(merged_a)} B: {len(merged_b)}")
    print("similarities:")
    for r in results:
        if r.get("status") == "ok":
            print(f"  ep{r['index']:03d} sim={r['similarity_to_ep1']:.4f} {r['group']} | {r['short_title']}")
        else:
            print(f"  ep{r['index']:03d} {r.get('status')} {r.get('reason')} | {r.get('short_title')}")

    meta = {
        "batch": "voice-16",
        "indices": "376-400",
        "processed": len(eps),
        "group_a": len(group_a_new),
        "group_b": len(group_b_new),
        "failed_or_silent": len(failed_rows),
        "cumulative_group_a": len(merged_a),
        "cumulative_group_b": len(merged_b),
        "cumulative_failed_or_silent": 3 + len(failed_rows),
        "sim_threshold_group_a": SIM_GROUP_A,
        "whisper_model": WHISPER_MODEL,
        "embedding": "resemblyzer VoiceEncoder",
        "ep1_title": "Library Students",
        "ep1_id": "pWMZa1Lc7DU",
        "failed": failed_rows,
        "group_a_ids": [r["id"] for r in group_a_new],
        "group_b_ids": [r["id"] for r in group_b_new],
        "similarities": [
            {
                "index": r["index"],
                "id": r["id"],
                "sim": r.get("similarity_to_ep1"),
                "group": r.get("group"),
                "short_title": r.get("short_title"),
                "status": r.get("status"),
                "reason": r.get("reason"),
            }
            for r in results
        ],
    }
    (WORK / "batch-16-meta.json").write_text(json.dumps(meta, indent=2, ensure_ascii=False), encoding="utf-8")
    print("Wrote", out_jsonl)
    print("Wrote", WORK / "batch-16-meta.json")


if __name__ == "__main__":
    main()
