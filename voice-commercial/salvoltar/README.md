# Salvoltar voice sample (test, 2026-10-07 PT)

Line: "It is all gonna change! Salvoltar says so!"  (no fortunes yet; they wait for CEC's approval)

- TTS: Qwen3-TTS-12Hz-1.7B-VoiceDesign (Apache-2.0), CPU bf16, seed 44, English. Voice description in takes/salvoltar_vd.py
  (deep old man, gravelly, slow and majestic, Catalan/Spanish accent with rolled Rs, sing-song lilt, carnival fortune machine).
  Two earlier descriptions (more "booming/theatrical") came out high-pitched (median F0 200-350 Hz) and were dropped.
- Brass-grille effect: takes/fx.sh (ffmpeg): band-pass ~300 Hz-3.5 kHz, honky mid boost, soft/hard clip + bit crush,
  short metallic comb echoes (3-12 ms), sparse velvet-noise crackle. Variants: mild, medium, heavy.
- Output: salvoltar-brass-{mild,medium,heavy}.mp3, 192 kbps, loudnorm I=-16 LUFS, TP -1.5 dBTP.
