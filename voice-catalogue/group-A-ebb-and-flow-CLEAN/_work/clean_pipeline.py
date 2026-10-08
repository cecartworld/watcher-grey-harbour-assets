#!/usr/bin/env python3
"""Group A Ebb And Flow: demucs vocals + two-pass loudnorm -> 16k mono WAV."""
from __future__ import annotations

import csv
import json
import re
import subprocess
import sys
import time
import traceback
from pathlib import Path

import numpy as np
import soundfile as sf
import torch
from demucs.apply import apply_model
from demucs.audio import save_audio
from demucs.pretrained import get_model

SRC_DIR = Path("/workspace/watcher-grey-harbour/voice-catalogue/groups/A-ebb-and-flow-reference/audio")
OUT_ROOT = Path("/workspace/watcher-grey-harbour/voice-catalogue/group-A-ebb-and-flow-CLEAN")
CLEANED = OUT_ROOT / "cleaned"
WORK = OUT_ROOT / "_work" / "demucs-stems"
FAILED_CSV = OUT_ROOT / "failed.csv"
MANIFEST_CSV = OUT_ROOT / "manifest.csv"
LOG = OUT_ROOT / "_work" / "clean_pipeline.log"

TARGET_I = -16.0
TARGET_TP = -1.5
TARGET_LRA = 11.0
OUT_SR = 16000
SILENCE_MEAN_DB = -60.0


def run(cmd: list[str], timeout: int = 300) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)


def load_wav_mono_or_stereo(path: Path) -> tuple[torch.Tensor, int]:
    """Return float32 tensor (channels, time) and sample rate."""
    data, sr = sf.read(str(path), always_2d=True, dtype="float32")  # (time, ch)
    wav = torch.from_numpy(data.T.copy())  # (ch, time)
    return wav, int(sr)


def resample(wav: torch.Tensor, sr_in: int, sr_out: int) -> torch.Tensor:
    if sr_in == sr_out:
        return wav
    # use torch.nn.functional interpolate via linear for simplicity, or soxr via ffmpeg
    # Prefer torchaudio-free: use ffmpeg via temp? Better: use scipy/numpy linear for short clips
    # Use torch resample via torchaudio if available else manual
    n_out = int(round(wav.shape[-1] * sr_out / sr_in))
    wav_f = wav.unsqueeze(0)  # (1, ch, t)
    wav_r = torch.nn.functional.interpolate(wav_f, size=n_out, mode="linear", align_corners=False)
    return wav_r.squeeze(0)


def two_pass_loudnorm(src: Path, dst: Path) -> tuple[bool, str]:
    p1 = run([
        "ffmpeg", "-hide_banner", "-y", "-i", str(src),
        "-af", f"loudnorm=I={TARGET_I}:TP={TARGET_TP}:LRA={TARGET_LRA}:print_format=json",
        "-f", "null", "-",
    ])
    text = (p1.stderr or "") + (p1.stdout or "")
    m = re.search(r"\{[^{}]*\"input_i\"[^{}]*\}", text, re.DOTALL)
    if not m:
        return False, f"loudnorm pass1 no json: {text[-500:]}"
    try:
        stats = json.loads(m.group(0))
    except json.JSONDecodeError as e:
        return False, f"loudnorm json parse: {e}"

    af = (
        f"loudnorm=I={TARGET_I}:TP={TARGET_TP}:LRA={TARGET_LRA}"
        f":measured_I={stats['input_i']}:measured_TP={stats['input_tp']}"
        f":measured_LRA={stats['input_lra']}:measured_thresh={stats['input_thresh']}"
        f":offset={stats['target_offset']}:linear=true"
    )
    p2 = run([
        "ffmpeg", "-hide_banner", "-y", "-i", str(src),
        "-af", af,
        "-ac", "1", "-ar", str(OUT_SR), "-sample_fmt", "s16",
        str(dst),
    ])
    if p2.returncode != 0 or not dst.exists() or dst.stat().st_size < 1000:
        return False, f"loudnorm pass2 rc={p2.returncode}: {(p2.stderr or '')[-400:]}"

    vd = run([
        "ffmpeg", "-hide_banner", "-i", str(dst),
        "-af", "volumedetect", "-f", "null", "-",
    ])
    mm = re.search(r"mean_volume:\s*([-\d.]+)\s*dB", vd.stderr or "")
    if mm and float(mm.group(1)) < SILENCE_MEAN_DB:
        dst.unlink(missing_ok=True)
        return False, f"silent output mean_volume={mm.group(1)} dB"
    return True, "ok"


def is_silent_tensor(wav: torch.Tensor, thresh: float = 1e-4) -> bool:
    return float(wav.abs().mean()) < thresh


def write_csvs(manifest_rows, failed_rows):
    with MANIFEST_CSV.open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["index", "id", "filename", "status", "notes"])
        w.writeheader()
        w.writerows(manifest_rows)
    with FAILED_CSV.open("w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["index", "id", "filename", "error"])
        w.writeheader()
        w.writerows(failed_rows)


def main() -> int:
    CLEANED.mkdir(parents=True, exist_ok=True)
    WORK.mkdir(parents=True, exist_ok=True)

    files = sorted(SRC_DIR.glob("*.wav"))
    print(f"Found {len(files)} source WAVs", flush=True)
    if len(files) != 324:
        print(f"WARNING: expected 324, got {len(files)}", flush=True)

    device = "cuda" if torch.cuda.is_available() else "cpu"
    print(f"Loading htdemucs on {device}...", flush=True)
    model = get_model("htdemucs")
    model.to(device)
    model.eval()
    print(f"sources={model.sources} samplerate={model.samplerate}", flush=True)

    manifest_rows = []
    failed_rows = []
    t0 = time.time()
    ok_count = 0
    fail_count = 0

    for idx, src in enumerate(files, start=1):
        basename = src.name
        stem = src.stem
        cleaned_path = CLEANED / basename
        notes = ""
        status = "ok"
        t_clip = time.time()

        try:
            if cleaned_path.exists() and cleaned_path.stat().st_size > 1000:
                status = "ok"
                notes = "resumed-existing"
                ok_count += 1
                manifest_rows.append({
                    "index": idx, "id": stem, "filename": basename,
                    "status": status, "notes": notes,
                })
                print(f"[{idx}/{len(files)}] SKIP existing {basename}", flush=True)
                continue

            wav, sr = load_wav_mono_or_stereo(src)
            if is_silent_tensor(wav):
                raise RuntimeError("source silent/empty")

            if sr != model.samplerate:
                wav = resample(wav, sr, model.samplerate)
            if wav.shape[0] == 1:
                wav = wav.repeat(2, 1)
            elif wav.shape[0] > 2:
                wav = wav[:2]
            wav_b = wav.unsqueeze(0).to(device)

            with torch.no_grad():
                sources = apply_model(model, wav_b, device=device, split=True, overlap=0.25)

            source_names = list(model.sources)
            if "vocals" not in source_names:
                raise RuntimeError(f"no vocals stem in {source_names}")
            vocals = sources[0, source_names.index("vocals")].cpu()

            if is_silent_tensor(vocals):
                raise RuntimeError("empty vocals stem")

            stem_path = WORK / f"{stem}-vocals.wav"
            save_audio(vocals, str(stem_path), model.samplerate)

            ok, msg = two_pass_loudnorm(stem_path, cleaned_path)
            stem_path.unlink(missing_ok=True)
            if not ok:
                raise RuntimeError(msg)

            notes = f"demucs+loudnorm {time.time()-t_clip:.1f}s"
            ok_count += 1
            print(
                f"[{idx}/{len(files)}] OK {basename} "
                f"({time.time()-t_clip:.1f}s, ok={ok_count} fail={fail_count}, "
                f"elapsed={time.time()-t0:.0f}s)",
                flush=True,
            )
        except Exception as e:
            status = "failed"
            notes = f"{type(e).__name__}: {e}"
            fail_count += 1
            cleaned_path.unlink(missing_ok=True)
            failed_rows.append({
                "index": idx, "id": stem, "filename": basename, "error": notes,
            })
            print(f"[{idx}/{len(files)}] FAIL {basename}: {notes}", flush=True)
            traceback.print_exc()

        manifest_rows.append({
            "index": idx, "id": stem, "filename": basename,
            "status": status, "notes": notes,
        })

        if idx % 10 == 0 or idx == len(files):
            write_csvs(manifest_rows, failed_rows)

    write_csvs(manifest_rows, failed_rows)
    print(f"DONE ok={ok_count} fail={fail_count} elapsed={time.time()-t0:.0f}s", flush=True)
    return 0 if fail_count == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
