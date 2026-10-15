#!/usr/bin/env python3
"""Watcher TTS server: a tiny local HTTP server that speaks text in CEC's Watcher voice clone.

Free and local. CPU only. It reuses the VoiceStudio / OmniVoice install on this box, with the
same voice profile and settings that produced the approved pier-pirate narration
(VoiceStudio profile 71e02957, POST /v1/audio/speech with defaults):

  model        k2-fsa/OmniVoice (HF cache), device cpu. VoiceStudio loads it as float16; this server
               defaults to bfloat16 (same weights, ~2x faster on this AVX512/AMX CPU; --dtype float16
               gives the exact VoiceStudio numerics)
  reference    /workspace/VoiceStudio/omnivoice_data/voices/71e02957.wav (curated Group A, ep439 "Ebb And Flow")
  ref_text     "Folks come and go. Same tie, different day. ..." (the profile transcript)
  generate     language="en", num_step=16, guidance_scale=2.0, speed=1.0, denoise=True,
               preprocess_prompt=True, postprocess_output=True, no seed, no instruct
  post         VoiceStudio text normalisation (normalize_for_tts), mastering chain
               (highpass 60 Hz + 1.5:1 compressor) and peak-normalise to -2 dBFS
  output       24 kHz mono 16-bit WAV

The model stays loaded between requests. One generation runs at a time (a lock), so the CPU is
not split between requests.

Endpoints (127.0.0.1 only):
  GET  /health                      -> {"ok": true, "loaded": true, ...}
  POST /tts      {"text": "..."}    -> audio/wav of the whole text  (raw text/plain body also works)
  POST /tts      {"text": "...", "chunk": true}
                                    -> audio/wav of the FIRST sentence, with headers
                                       X-Job-Id and X-Chunks. The other sentences keep generating
                                       in the background; fetch them in order with
  GET  /chunk?job=<id>&i=<n>        -> audio/wav of sentence n (blocks until it is ready)
Optional JSON fields: "num_step" (int), "speed" (float), "seed" (int), "ref" ("full" | "short").

Run:  tools/watcher_tts/start_tts.sh   (or see --help)
"""
import argparse
import io
import json
import logging
import os
import re
import sys
import threading
import time
import uuid
import wave
from collections import OrderedDict
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs, urlparse

VS_ROOT = os.environ.get("VOICESTUDIO_ROOT", "/workspace/VoiceStudio")
os.environ.setdefault("OMNIVOICE_DATA_DIR", os.path.join(VS_ROOT, "omnivoice_data"))
os.environ.setdefault("OMNIVOICE_DEVICE", "cpu")
os.environ.setdefault("HF_HUB_OFFLINE", "1")          # never download anything at runtime
os.environ.setdefault("TRANSFORMERS_OFFLINE", "1")
sys.path.insert(0, os.path.join(VS_ROOT, "backend"))
sys.path.insert(0, VS_ROOT)

DEFAULT_REF_AUDIO = os.path.join(VS_ROOT, "omnivoice_data", "voices", "71e02957.wav")
DEFAULT_REF_TEXT = ("Folks come and go. Same tie, different day. Can't help but watch them float past. "
                    "Wonder where they're headed. Wonder if I'll ever follow.")

log = logging.getLogger("watcher_tts")


def split_sentences(text: str) -> list[str]:
    parts = re.findall(r"[^.!?…]+[.!?…]+[\"')\]]*|[^.!?…]+$", text.strip())
    out = [p.strip() for p in parts if p.strip()]
    # merge very short fragments ("No." / "Hm.") into the next sentence so the model gets context
    merged: list[str] = []
    for p in out:
        if merged and len(re.sub(r"\W", "", merged[-1])) < 8:
            merged[-1] = merged[-1] + " " + p
        else:
            merged.append(p)
    return merged or [text.strip()]


class Voice:
    def __init__(self, args):
        self.args = args
        self.lock = threading.Lock()
        self.model = None
        self.prompt = None
        self.sr = 24000
        self.cache: "OrderedDict[str, bytes]" = OrderedDict()

    def load(self):
        import torch
        if self.args.threads > 0:
            torch.set_num_threads(self.args.threads)
        from omnivoice.models.omnivoice import OmniVoice
        from services.text_normalization import normalize_for_tts
        from services.audio_dsp import apply_mastering, normalize_audio
        self._normalize_text = normalize_for_tts
        self._master = apply_mastering
        self._peak = normalize_audio
        dtype = {"float16": torch.float16, "bfloat16": torch.bfloat16, "float32": torch.float32}[self.args.dtype]
        t0 = time.time()
        self.model = OmniVoice.from_pretrained(self.args.checkpoint, device_map="cpu", dtype=dtype, load_asr=False)
        self.model.eval()
        self.sr = int(getattr(self.model, "sampling_rate", 24000) or 24000)
        t1 = time.time()
        self.prompt = self.model.create_voice_clone_prompt(self.args.ref_audio, ref_text=self.args.ref_text,
                                                           preprocess_prompt=True)
        # Optional faster variant: the first N seconds of the same reference (a shorter prompt means a
        # shorter sequence for every decoding step). Selected per request with "ref": "short".
        self.prompts = {"full": self.prompt}
        if self.args.short_ref_seconds > 0:
            import torchaudio
            w, sr = torchaudio.load(self.args.ref_audio)
            self.prompts["short"] = self.model.create_voice_clone_prompt(
                (w[:, : int(self.args.short_ref_seconds * sr)], sr), ref_text=self.args.short_ref_text,
                preprocess_prompt=True)
        log.info("model loaded in %.1fs (%s, %d threads), voice prompt in %.1fs", t1 - t0, self.args.dtype,
                 torch.get_num_threads(), time.time() - t1)
        if self.args.trim_encoder:
            # The voice prompts are encoded now; synthesis only needs the tokenizer's DECODE path
            # (quantizer, fc2, acoustic_decoder). Dropping the encoders/HuBERT saves ~0.7 GB of RAM.
            at = self.model.audio_tokenizer
            for name in ("acoustic_encoder", "encoder_semantic", "decoder_semantic", "semantic_model", "fc", "fc1"):
                if hasattr(at, name):
                    setattr(at, name, None)
        try:  # hand the fp32 load buffers back to the OS (keeps RSS near the bf16 weights)
            import ctypes, gc
            gc.collect()
            ctypes.CDLL("libc.so.6").malloc_trim(0)
        except Exception:  # noqa: BLE001
            pass
        if self.args.warmup:
            t2 = time.time()
            self.synth("The fog is in.")
            log.info("warm-up generation %.1fs", time.time() - t2)

    def synth(self, text: str, num_step=None, speed=None, seed=None, ref=None) -> bytes:
        import torch
        num_step = int(num_step or self.args.num_step)
        speed = float(speed or self.args.speed)
        ref = ref if ref in self.prompts else self.args.ref
        key = f"{num_step}|{speed}|{seed}|{ref}|{text}"
        if key in self.cache:
            self.cache.move_to_end(key)
            return self.cache[key]
        norm = self._normalize_text(text, self.args.language)
        with self.lock:
            t0 = time.time()
            if seed is not None:
                torch.manual_seed(int(seed))
            wav = self.model.generate(
                text=norm, language=self.args.language, voice_clone_prompt=self.prompts[ref],
                num_step=num_step, guidance_scale=self.args.guidance_scale, speed=speed,
                denoise=True, postprocess_output=True, preprocess_prompt=True,
            )[0]
            wav = wav.detach().to(torch.float32).cpu()
            wav = self._master(wav, sample_rate=self.sr)
            wav = self._peak(wav, target_dBFS=-2.0)
            dt = time.time() - t0
        pcm = (wav.reshape(-1).clamp(-1, 1) * 32767).round().to(torch.int16).numpy().tobytes()
        buf = io.BytesIO()
        with wave.open(buf, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(self.sr)
            w.writeframes(pcm)
        data = buf.getvalue()
        dur = len(pcm) / 2 / self.sr
        log.info("synth %.2fs for %.2fs audio (RTF %.2f, steps %d, ref %s): %r", dt, dur, dt / max(dur, 1e-3),
                 num_step, ref, text)
        self.cache[key] = data
        while len(self.cache) > 64:
            self.cache.popitem(last=False)
        return data


class Job:
    def __init__(self, sentences):
        self.sentences = sentences
        self.results: list = [None] * len(sentences)
        self.errors: list = [None] * len(sentences)
        self.events = [threading.Event() for _ in sentences]
        self.created = time.time()


VOICE: Voice = None  # type: ignore
JOBS: "OrderedDict[str, Job]" = OrderedDict()
JOBS_LOCK = threading.Lock()


def run_job(job: Job, opts: dict, start: int):
    for i in range(start, len(job.sentences)):
        try:
            job.results[i] = VOICE.synth(job.sentences[i], opts.get("num_step"), opts.get("speed"), opts.get("seed"), opts.get("ref"))
        except Exception as e:  # noqa: BLE001
            log.exception("chunk %d failed", i)
            job.errors[i] = str(e)
        job.events[i].set()


class Handler(BaseHTTPRequestHandler):
    server_version = "WatcherTTS/1.0"

    def log_message(self, fmt, *a):
        log.debug("%s " + fmt, self.address_string(), *a)

    def _send(self, code, body: bytes, ctype="application/json", headers=None):
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Expose-Headers", "X-Job-Id, X-Chunks, X-Synth-Ms")
        for k, v in (headers or {}).items():
            self.send_header(k, str(v))
        self.end_headers()
        self.wfile.write(body)

    def _json(self, code, obj):
        self._send(code, json.dumps(obj).encode())

    def do_OPTIONS(self):
        self.send_response(204)
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.end_headers()

    def do_GET(self):
        u = urlparse(self.path)
        if u.path == "/health":
            return self._json(200, {"ok": VOICE.prompt is not None, "loaded": VOICE.prompt is not None,
                                    "voice": "watcher (VoiceStudio profile 71e02957)",
                                    "num_step": VOICE.args.num_step, "dtype": VOICE.args.dtype,
                                    "sample_rate": VOICE.sr})
        if u.path == "/chunk":
            q = parse_qs(u.query)
            jid = q.get("job", [""])[0]
            i = int(q.get("i", ["0"])[0])
            with JOBS_LOCK:
                job = JOBS.get(jid)
            if job is None or not (0 <= i < len(job.sentences)):
                return self._json(404, {"error": "unknown job or chunk"})
            if not job.events[i].wait(timeout=VOICE.args.chunk_wait):
                return self._json(504, {"error": "chunk not ready"})
            if job.errors[i]:
                return self._json(500, {"error": job.errors[i]})
            return self._send(200, job.results[i], "audio/wav",
                              {"X-Job-Id": jid, "X-Chunks": len(job.sentences), "X-Chunk-Text": ""})
        self._json(404, {"error": "not found"})

    def do_POST(self):
        u = urlparse(self.path)
        if u.path not in ("/tts", "/v1/audio/speech"):
            return self._json(404, {"error": "not found"})
        n = int(self.headers.get("Content-Length", "0") or 0)
        raw = self.rfile.read(n) if n else b""
        opts: dict = {}
        try:
            if "json" in (self.headers.get("Content-Type") or "") or raw[:1] == b"{":
                opts = json.loads(raw.decode("utf-8"))
                text = str(opts.get("text") or opts.get("input") or "")
            else:
                text = raw.decode("utf-8")
        except Exception as e:  # noqa: BLE001
            return self._json(400, {"error": f"bad body: {e}"})
        text = " ".join(text.split())[:600]
        if not text:
            return self._json(400, {"error": "empty text"})
        if VOICE.prompt is None:
            return self._json(503, {"error": "model still loading"})
        t0 = time.time()
        try:
            if opts.get("chunk"):
                sentences = split_sentences(text)
                job = Job(sentences)
                jid = uuid.uuid4().hex[:12]
                with JOBS_LOCK:
                    JOBS[jid] = job
                    while len(JOBS) > 32:
                        JOBS.popitem(last=False)
                job.results[0] = VOICE.synth(sentences[0], opts.get("num_step"), opts.get("speed"), opts.get("seed"), opts.get("ref"))
                job.events[0].set()
                if len(sentences) > 1:
                    threading.Thread(target=run_job, args=(job, opts, 1), daemon=True).start()
                return self._send(200, job.results[0], "audio/wav",
                                  {"X-Job-Id": jid, "X-Chunks": len(sentences),
                                   "X-Synth-Ms": int((time.time() - t0) * 1000)})
            data = VOICE.synth(text, opts.get("num_step"), opts.get("speed"), opts.get("seed"), opts.get("ref"))
            return self._send(200, data, "audio/wav", {"X-Chunks": 1, "X-Synth-Ms": int((time.time() - t0) * 1000)})
        except Exception as e:  # noqa: BLE001
            log.exception("synthesis failed")
            return self._json(500, {"error": str(e)})


def main():
    global VOICE
    ap = argparse.ArgumentParser(description="Local Watcher-voice TTS server (OmniVoice clone, CPU).")
    ap.add_argument("--host", default="127.0.0.1")
    ap.add_argument("--port", type=int, default=int(os.environ.get("WATCHER_TTS_PORT", "8765")))
    ap.add_argument("--checkpoint", default="k2-fsa/OmniVoice")
    ap.add_argument("--ref-audio", default=DEFAULT_REF_AUDIO)
    ap.add_argument("--ref-text", default=DEFAULT_REF_TEXT)
    ap.add_argument("--language", default="en")
    ap.add_argument("--ref", default=os.environ.get("WATCHER_TTS_REF", "full"), choices=["full", "short"],
                    help="default reference prompt: full (approved, ~10 s) or short (first --short-ref-seconds)")
    ap.add_argument("--short-ref-seconds", type=float, default=5.74)
    ap.add_argument("--short-ref-text", default="Folks come and go. Same tie, different day. "
                                                "Can't help but watch them float past.")
    ap.add_argument("--num-step", type=int, default=int(os.environ.get("WATCHER_TTS_STEPS", "16")),
                    help="iterative unmasking steps; 16 = the VoiceStudio default used for the approved narration")
    ap.add_argument("--guidance-scale", type=float, default=2.0)
    ap.add_argument("--speed", type=float, default=1.0)
    ap.add_argument("--dtype", default=os.environ.get("WATCHER_TTS_DTYPE", "bfloat16"),
                    choices=["float16", "bfloat16", "float32"],
                    help="bfloat16 (default, fastest here); float16 = what VoiceStudio uses")
    ap.add_argument("--threads", type=int, default=int(os.environ.get("WATCHER_TTS_THREADS", "0")),
                    help="torch CPU threads (0 = torch default)")
    ap.add_argument("--chunk-wait", type=float, default=120.0)
    ap.add_argument("--no-trim-encoder", dest="trim_encoder", action="store_false",
                    help="keep the audio-tokenizer encoders loaded (only needed to build new voice prompts)")
    ap.add_argument("--no-warmup", dest="warmup", action="store_false")
    ap.add_argument("-v", "--verbose", action="store_true")
    args = ap.parse_args()
    logging.basicConfig(level=logging.DEBUG if args.verbose else logging.INFO,
                        format="%(asctime)s %(levelname)s [%(name)s] %(message)s")
    for noisy in ("omnivoice", "transformers", "huggingface_hub", "httpx"):
        logging.getLogger(noisy).setLevel(logging.WARNING)
    VOICE = Voice(args)
    srv = ThreadingHTTPServer((args.host, args.port), Handler)
    srv.daemon_threads = True
    log.info("listening on http://%s:%d (loading the model...)", args.host, args.port)
    threading.Thread(target=srv.serve_forever, daemon=True).start()
    VOICE.load()
    log.info("ready: POST http://%s:%d/tts", args.host, args.port)
    try:
        while True:
            time.sleep(3600)
    except KeyboardInterrupt:
        srv.shutdown()


if __name__ == "__main__":
    main()
