# Watcher voice: commercial-licence replacement for OmniVoice

Date: 2026-10-01 (PT). Box: CPU-only, 16 GB RAM shared with other agents. All renders are zero-shot clones from the
same prompt that VoiceStudio profile `71e02957` uses:

- reference `ref/watcher-ref-71e02957-16k.wav` (byte-identical to `/workspace/VoiceStudio/omnivoice_data/voices/71e02957.wav`
  and to `voice-catalogue/voicestudio-watcher-refs/00-ep439-Ebb-And-Flow.wav`; 9.9 s, 16 kHz, demucs vocals)
- ref_text `ref/watcher-ref.txt`: "Folks come and go. Same tie, different day. Can't help but watch them float past. Wonder where they're headed. Wonder if I'll ever follow."
- 4 test lines in `lines.json`: L1 and L2 are Watcher lines from `godot-pier/scripts/llm_client.gd`, L3 is pier-pirate narration
  (`watcher-pier-pirate.srt`), and L4 is a long 5-sentence line (about 15–19 s).
- The OmniVoice A/B renders were made on the live `watcher_tts_server.py` (same settings as the approved narration:
  num_step 16, guidance 2.0, denoise, mastering, bf16, seed 42) just before that server was OOM-killed.

## Recommendation

**Qwen3-TTS-12Hz-1.7B-Base (Alibaba Qwen). Code and weights are both Apache-2.0.**

- Speaker similarity to CEC's Group A voice is at least as good as OmniVoice: ECAPA 0.734 vs 0.708 against a held-out centroid
  of 12 curated Group A clips, and Resemblyzer 0.851 vs 0.834. Its intelligibility is the best of the free engines (WER 1.2%, the same as
  OmniVoice). It is also the cleanest audio of the four (SQUIM PESQ estimate 2.93 vs 2.40 for OmniVoice), with no clipping and no background bed.
- How close it is to OmniVoice itself: Resemblyzer 0.885 and ECAPA 0.649 against OmniVoice's render of the same line. That is
  "same speaker family, different rendering". OmniVoice's specific delivery (the approved narration) scores 0.60 ECAPA for Qwen vs 0.81 for
  OmniVoice's own output. The main audible difference is **pacing**: Qwen reads about 25% faster than OmniVoice's slow, pause-heavy Watcher
  delivery (L4 14.2 s vs 18.8 s; longest pause 0.11 s vs about 0.6–1.1 s between sentences). For pre-rendered game audio, fix this by rendering
  sentence by sentence and inserting 0.6–0.9 s gaps, or by time-stretching about 0.85x (sox/rubberband) in the build step.
- Loudness: it comes out at about -20.7 LUFS, so normalise to the game's target in the build step (the OmniVoice chain was highpass,
  compressor and -2 dBFS peak, about -17 LUFS).
- Speed on this shared CPU: about 6x slower than real time (about 85 s for the 14 s long line) with peak RSS about 5.9 GB in bf16. Pre-rendering
  1,000 lines of about 4 s each would take about 7 h of CPU here (one job at a time). The 0.6B-Base model (same licence) is the fallback if RAM is tight. It was not tested.
- Runner-up: **VoxCPM 1.5** (OpenBMB, Apache-2.0). It has the best Resemblyzer and closest-to-OmniVoice ECAPA scores (0.865 / 0.681), but it copies the
  reference's acoustic conditions. The spectrogram (`spectrograms/voxcpm15-L4.png`) shows a continuous tonal bed (music/demucs residue
  lines at about 0.4/0.8/1.6/2.4/3.2/6.8 kHz) that never drops to silence (longest pause 0.00 s at a 40 dB floor), and it scores the lowest SQUIM
  PESQ (1.71). It would need a cleaner reference clip. Its model card also says "research and development purposes only... not recommended for
  production without rigorous testing". That is advice, not a licence term: the licence is Apache-2.0.
- **Chatterbox** (Resemble AI, MIT) is usable but the weakest match (ECAPA 0.656 vs Group A, 0.547 vs the approved narration). It is the most
  rushed (3.8 words/s, almost no inter-sentence pauses), its true peak exceeds 0 dBFS with a few clipped samples (it needs a limiter), and every
  output carries Resemble's imperceptible PerTh watermark. That is fine to ship, but it is worth knowing. A slower `cfg_weight 0.3` variant was rendered for L1–L3
  (`samples/chatterbox-cfg03/`). Its L4 render and its scoring were OOM-killed (see below), so it is unscored.

## Scores (mean of the 4 lines)

Speaker similarity is cosine similarity. "Group A" = centroid of the 12 curated alternates in `voice-catalogue/voicestudio-watcher-refs`
(01–13, excluding the prompt clip 00). These are other recordings of the same voice, so this is the fairest "is this CEC's Watcher" score.
For scale: the prompt clip vs that centroid = ECAPA 0.821 / Resemblyzer 0.968, and the approved OmniVoice narration vs the centroid =
ECAPA 0.713 / Resemblyzer 0.854. WER = the better of faster-whisper medium.en and small.en (0.5 s silence pads; both models occasionally blank or truncate
an unpadded or long clip). SQUIM = TorchAudio's reference-free PESQ estimator, used as an artifact proxy. Pause = longest gap below a 40 dB floor (mean over
the 4 lines). RTF = synth time / audio time on this contended 8-core CPU (4 threads).

| Engine | ECAPA vs Group A (held-out) | Resemblyzer vs Group A | ECAPA vs OmniVoice same line | Resemblyzer vs OmniVoice same line | ECAPA vs approved narration | WER | LUFS | True peak dBFS | SQUIM PESQ (est.) | Longest pause s | Words/s | RTF on this CPU |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| OmniVoice (current, CC-BY-NC) | 0.708 | 0.834 | 1.000 | 1.000 | 0.807 | 1.2% | -17.0 | -2.0 | 2.40 | 0.59 | 3.63 | 3.1 (warm server, incl. queueing) |
| Qwen3-TTS 1.7B Base | 0.734 | 0.851 | 0.649 | 0.885 | 0.602 | 1.2% | -20.7 | -2.5 | 2.93 | 0.11 | 3.62 | 6.1 |
| VoxCPM 1.5 | 0.717 | 0.865 | 0.681 | 0.883 | 0.649 | 3.4% | -16.9 | -0.6 | 1.71 | 0.00 | 2.97 | 6.1 |
| Chatterbox (EN) | 0.656 | 0.852 | 0.604 | 0.847 | 0.547 | 3.5% | -16.2 | 0.1 | 2.88 | 0.04 | 3.77 | 4.8 |

### Per line

| Line | Engine | dur s | ECAPA Group A | ECAPA vs Omni | WER | LUFS | TP | ASR (better of medium.en/small.en) |
|---|---|---|---|---|---|---|---|---|
| L1-watcher-receipts | omnivoice | 4.8 | 0.602 | 1.000 | 0% | -17.5 | -1.9 | The tide keeps the receipts, little ghost. Yours is not due yet. |
| L1-watcher-receipts | qwen3tts-1.7b | 3.84 | 0.800 | 0.624 | 0% | -20.5 | -2.0 | The tide keeps the receipts, little ghost. Yours is not due yet. |
| L1-watcher-receipts | voxcpm15 | 4.32 | 0.607 | 0.628 | 0% | -17.5 | -0.9 | The tide keeps the receipts, little ghost. Yours is not due yet. |
| L1-watcher-receipts | chatterbox | 3.74 | 0.532 | 0.517 | 0% | -15.6 | 0.3 | The tide keeps the receipts, little ghost. Yours is not due yet. |
| L2-watcher-bureau | omnivoice | 7.48 | 0.691 | 1.000 | 5% | -16.8 | -2.0 | Stand still too long and the Bureau of Sand will bill you for it. Even the drowned pay in Groton here. |
| L2-watcher-bureau | qwen3tts-1.7b | 5.68 | 0.704 | 0.574 | 5% | -21.7 | -3.5 | Stand still too long and the Bureau of Sand will bill you for it, even the drowned pay in Groton here. |
| L2-watcher-bureau | voxcpm15 | 6.56 | 0.800 | 0.651 | 5% | -16.2 | -0.4 | Stand still too long and the Bureau of Sand will bill you for it. Even the drowned pay in Groton here. |
| L2-watcher-bureau | chatterbox | 4.14 | 0.692 | 0.571 | 5% | -16.2 | 0.1 | Stand still too long and the Bureau of Sand will bill you for it. Even the drowned pay in Groton here. |
| L3-pier-pirate | omnivoice | 5.11 | 0.728 | 1.000 | 0% | -16.6 | -2.0 | Sometimes the sea brings you answers to questions you never asked. |
| L3-pier-pirate | qwen3tts-1.7b | 2.96 | 0.680 | 0.645 | 0% | -19.8 | -2.2 | Sometimes the sea brings you answers to questions you never asked. |
| L3-pier-pirate | voxcpm15 | 4.16 | 0.702 | 0.637 | 0% | -17.6 | -0.8 | Sometimes the sea brings you answers to questions you never asked. |
| L3-pier-pirate | chatterbox | 3.5 | 0.670 | 0.575 | 9% | -17.2 | -0.2 | Sometimes the sea brings you answers to questions you never ask. |
| L4-long | omnivoice | 18.77 | 0.809 | 1.000 | 0% | -17.2 | -2.0 | Sometimes the sea brings you answers to questions you never asked. Sometimes the answers arrive through unexpected vessels. The key to life is the key inside you, and I have many. Return when ready, pale one. The crate says so, and the crate has never lied. |
| L4-long | qwen3tts-1.7b | 14.24 | 0.753 | 0.755 | 0% | -20.9 | -2.3 | Sometimes the sea brings you answers to questions you never asked. Sometimes the answers arrive through unexpected vessels. The key to life is the key inside you, and I have many. Return when ready, pale one. The crate says so, and the crate has never lied. |
| L4-long | voxcpm15 | 16.96 | 0.757 | 0.808 | 9% | -16.3 | -0.4 | Sometimes the sea brings you answers to questions you never ask. Sometimes the answers arrive through unexpected answers. The key to life is the key inside you, and I have many. Return when ready. the crate says so, and the crate has never lied. |
| L4-long | chatterbox | 14.74 | 0.731 | 0.751 | 0% | -16.0 | 0.2 | Sometimes the sea brings you answers to questions you never asked. Sometimes the answers arrive through unexpected vessels. The key to life is the key inside you and I have many. Return when ready, pale one. The crate says so and the crate has never lied. |


("Groten" is an invented harbour word, so every engine's "Groton" is the ASR, not the TTS.)

### Listen-style check (spectrograms in `spectrograms/`, plus ASR, timing and loudness proxies; no human listening was possible here)

| Engine | Artifacts / character |
|---|---|
| OmniVoice | Clean silences between sentences (denoised and mastered), full-band output, slow and deliberate pacing. This is the approved benchmark. |
| Qwen3-TTS 1.7B | Clean, no clipping, no noise bed, stable on the long line. Faster pacing, short pauses, quieter (-20.7 LUFS). L3 is noticeably quick (3.0 s vs 5.1 s). |
| VoxCPM 1.5 | Persistent tonal/music bed copied from the reference, grows on the long line. 44.1 kHz output but band-limited content. One word substitution on L4. |
| Chatterbox | Rushed pacing, near-zero pauses, true peak +0.1 to +0.3 dBFS (clipping on L1/L4), adds HF "air" above the 8 kHz the reference has. Watermarked. |

## Licences (checked 2026-10-01 from the repo LICENSE files and the HF model-card metadata)

| Engine | Code | Weights | Commercial? | Notes |
|---|---|---|---|---|
| **Qwen3-TTS 12Hz 1.7B/0.6B Base** | Apache-2.0 https://github.com/QwenLM/Qwen3-TTS/blob/main/LICENSE | Apache-2.0 https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-Base (also 0.6B-Base, Tokenizer-12Hz) | **Yes** | Keep the Apache NOTICE/licence in the credits. |
| **VoxCPM 1.5 / VoxCPM2** | Apache-2.0 https://github.com/OpenBMB/VoxCPM/blob/main/LICENSE | Apache-2.0 https://huggingface.co/openbmb/VoxCPM1.5 , https://huggingface.co/openbmb/VoxCPM2 | **Yes** | The card recommends testing before production. VoxCPM2 (2B, 48 kHz) was not tested: it is too big for the free RAM here. |
| **Chatterbox / Multilingual V3 / Turbo** | MIT https://github.com/resemble-ai/chatterbox/blob/master/LICENSE | MIT https://huggingface.co/ResembleAI/chatterbox , https://huggingface.co/ResembleAI/chatterbox-turbo | **Yes** | PerTh watermark (MIT, https://github.com/resemble-ai/Perth) is applied to every output. |
| Piper (train your own voice) | GPL-3.0 for current piper1-gpl https://github.com/OHF-Voice/piper1-gpl (COPYING). The old rhasspy/piper was MIT and is archived. | Checkpoints MIT https://huggingface.co/datasets/rhasspy/piper-checkpoints . The base voice's data licence matters: **john-medium = public domain (LibriVox), from kristin = public domain** (used here). **lessac = Blizzard-2013 research-only licence** https://www.cstr.ed.ac.uk/projects/blizzard/2013/lessac_blizzard2013/license.html , so do not use lessac or voices fine-tuned from it (e.g. joe) as a base. ryan and hfc_* are CC-BY-NC-SA. | Yes, with the right base | GPL covers the tool, not the WAVs you render. Pre-rendered audio ships no GPL code. Running Piper live on Switch would be a GPL problem. |
| StyleTTS2 | MIT https://github.com/yl4579/StyleTTS2 | LibriTTS checkpoint: custom condition (disclose that the audio is synthetic unless you have permission for the voice) | Conditional | Inference uses a GPL phonemizer. A fine-tune needs a GPU. Not tested. |
| Kokoro-82M | Apache-2.0 | Apache-2.0 https://huggingface.co/hexgrad/Kokoro-82M | Yes | **No voice cloning**, so it cannot be the Watcher. |
| Other permissive options seen, not tested | Zonos v0.1 (Apache-2.0, https://huggingface.co/Zyphra/Zonos-v0.1-transformer), GLM-TTS (MIT, https://huggingface.co/zai-org/GLM-TTS), Kyutai Pocket TTS (CC-BY-4.0, so attribution is required, https://huggingface.co/kyutai/pocket-tts) | | | |
| **Rejected** | OmniVoice weights **CC-BY-NC** (https://huggingface.co/k2-fsa/OmniVoice, "due to constraints from its training data (e.g., Emilia)"), F5-TTS **CC-BY-NC-4.0**, XTTS-v2 **Coqui CPML**, Voxtral-4B-TTS **CC-BY-NC-4.0**, NeuTTS Air (**NeuTTS Open License v1.0**: limited commercial use, a paid licence is required above US$5M annual revenue) | | No | |

## Piper fine-tune on Group A (attempted, not feasible on this box)

- Dataset: `piper/dataset/` has 291 Group A CLEAN clips (similarity to Ebb And Flow ≥ 0.80, about 44 min), resampled to 22.05 kHz, with the catalogue's
  faster-whisper *base* transcripts. These have visible errors ("Moonlit Brian"), so re-transcribe with medium.en before a real run.
- Base: en_US **john-medium** (public domain lineage). The old checkpoint was converted to weights + optimiser state only
  (`/workspace/tools/tts-commercial/models/piper-john-medium/john-2599-clean.ckpt`). Script: `scripts/train_piper.sh`.
- Measured: about 7.3 s/step at batch 8 and about 5.2 s/step at batch 4, i.e. **about 4–5.5 min per epoch** with 4 threads. RSS was 4.5–7.5 GB, and the run was **OOM-killed
  twice** (by design it is the first thing the kernel kills, with oom_score_adj 1000) before finishing epoch 0, because other agents' jobs use 6–8 GB.
- Estimate: a usable single-speaker fine-tune is about 1,000 epochs (Piper's own community voices: 600–1,000 extra epochs), which is about 30–60k steps.
  That is **≈ 70–90 h of exclusive CPU here**, so not practical. On one rented 24 GB GPU (3090/4090/A10, batch 32) it is **about 2–4 h** (roughly US$1–3).
- Even then, Piper's ceiling is a 22 kHz VITS voice trained on 16 kHz, demucs-cleaned YouTube audio. It would be fast enough for runtime use, but expect
  flatter, less expressive delivery than the zero-shot LLM engines. That only matters if CEC ever needs **runtime** TTS on device.

## Caveat on "owning" the voice

314 of the 324 Group A source titles read "...by CEC and Sora". If the Watcher's voice in those shorts was generated by Sora rather than
spoken by CEC, the rights question is about Sora output terms rather than CEC's own voice. CEC should confirm this before shipping.

## Files

- Samples: `samples/<engine>/L{1..4}-*.wav` + `.mp3` (omnivoice, qwen3tts-1.7b, voxcpm15, chatterbox, chatterbox-cfg03 [L1–L3])
- A/B: `ab/watcher-AB-omnivoice-qwen3-voxcpm-chatterbox.mp3` (3:29). For each line it plays a spoken label (Piper john voice), a tone, and then the clip, in the order
  1 OmniVoice → 2 Qwen3-TTS → 3 VoxCPM 1.5 → 4 Chatterbox. Every clip is loudness-matched to -18 LUFS.
- Scores: `scores.json`. Scripts are in `scripts/` (render_*.py, eval_engines.py, build_ab.py, guard.sh, prep_piper_dataset.py, train_piper.sh). Logs are in `logs/`.
- Installs: `/workspace/tools/tts-commercial/{qwen3tts,voxcpm,chatterbox,piper,eval}-venv`. Weights are in the HF cache
  (`~/.cache/huggingface/hub`: Qwen3-TTS 1.7B 4.3 GB, VoxCPM1.5 1.9 GB, Chatterbox 3.0 GB) and in `/workspace/tools/tts-commercial/models/`.

## Render command (recommended engine)

```
/workspace/tools/tts-commercial/qwen3tts-venv/bin/python scripts/render_qwen3tts.py \
  ~/.cache/huggingface/hub/models--Qwen--Qwen3-TTS-12Hz-1.7B-Base/snapshots/<rev> <outdir>
```
(Pass the local snapshot path: the qwen_tts loader calls the HF API even when HF_HUB_OFFLINE=1.)
