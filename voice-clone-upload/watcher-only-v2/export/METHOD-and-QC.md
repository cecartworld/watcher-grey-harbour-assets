# Watcher of Grey Harbour: Watcher-only (clean) voice-clone set

Built 2026-10-01 PT, replacing `watcher-groupA-clean-45min.mp3`, which had other characters and background in it.

## Result
- **22.46 min of Watcher-only speech** in **243 segments**, taken from 210 of the 324 Group A clips.
- The file runs **26:29.8 in total, counting the 1.000 s gaps**. That is under the 45:00 cap because this is all the clean Watcher-only speech the 324 clips contain. VAD finds only 39.3 min of speech of any kind across all of them.
- Format: 44.1 kHz mono, -18.3 LUFS integrated, true peak -1.8 dBTP on the MP3 (-2.0 on the WAV master). MP3 is 128 kbps CBR.
- Files: `watcher-only-clean-max45min.mp3` (25.4 MB), plus `part01` to `part03` (9.40, 9.44 and 6.60 MB). Parts are cut in the middle of a gap. `tracklist.txt` lists every segment.
- Bandwidth: the source clips are 16 kHz, so nothing above 8 kHz exists. The 44.1 kHz output is an upsample.

## Speaker reference (voiceprint)
- The approved OmniVoice reference for VoiceStudio profile 71e02957 is `/workspace/VoiceStudio/omnivoice_data/voices/71e02957.wav`. It is the same recording as ep439 "Ebb And Flow" (ECAPA cosine 1.000 to the ep439 htdemucs stem).
- Four Group A clips were checked for single-voice narration (transcript plus sliding-window consistency): ep211 Weathered Skiff, ep043 Reels Me In, ep184 Return When Ready and ep016 Clerks of Surf.
- The voiceprint is the mean of the L2-normalised embeddings of those 5 clips. Each clip went through the same cleaning chain first, so the voiceprint and the material are in the same domain. Two embeddings were used:
  - ECAPA-TDNN (speechbrain/spkrec-ecapa-voxceleb): primary
  - Resemblyzer: secondary
- Calibration:
  - Impostors (34 Group B clips with low similarity): ECAPA 95th percentile 0.21 to 0.31; Resemblyzer 95th percentile 0.66 to 0.70.
  - Genuine Watcher (leave-one-out): ECAPA 0.52 or higher.
  - The histogram of 2 s windows has two modes, at about 0.1 (other voices) and 0.6 to 0.65 (Watcher), with the valley at 0.25 to 0.30.

## Segmentation and diarisation
pyannote was not used. Its diarisation models need a gated HF token and none is installed.
1. Silero VAD ran on the cleaned audio. Units are speech separated by pauses of 150 ms or more. Pieces are speech separated by pauses of 60 ms or more, so cuts always fall in a pause, which is a word boundary.
2. ECAPA and Resemblyzer embeddings were taken on sliding 2.0 s windows (0.5 s hop) inside each unit.
3. A piece was kept only if **every** 2 s window covering it scored ECAPA ≥ 0.35. This drops other voices and overlaps, plus a margin around each change of speaker.
4. Runs of consecutive kept pieces were merged when the pause between them was 0.6 s or less. Each run was then re-scored as a whole. Thresholds: **ECAPA ≥ 0.50, Resemblyzer ≥ 0.80, duration ≥ 1.5 s**.
5. Cuts sit 40 ms before and 80 ms after the speech, never closer than 50 ms to a dropped piece. Fades are a 15 ms sine-squared in and a 35 ms cosine-squared out.

## Cleaning chain (CPU)
1. **MDX-Net Kim_Vocal_2** (audio-separator 0.47, ONNX), vocals stem, `enable_denoise`, run on the original 16 kHz source clips.
2. **DeepFilterNet3**, `atten_lim_db=20`. The attenuation cap keeps it light and the voice natural.
3. Loudness: each segment is set to -18 LUFS (pyloudnorm). A true-peak limiter (4x oversampled, 10 ms min-filter plus Hann smoothing) holds segments to ≤ -2.0 dBTP. It only touches peaks.

Why this chain: on 8 test clips (the 5 with the most background, 2 typical ones and the reference), the noise floor in pauses, relative to speech, was:

| Chain | Floor in pauses | Speaker ECAPA |
|---|---|---|
| raw source | -6.1 dB | 0.567 |
| old htdemucs stem (the earlier upload) | -7.1 dB | 0.560 |
| Kim_Vocal_2 | -26.0 dB | 0.559 |
| UVR-MDX-NET-Voc_FT | -23.7 dB | 0.561 |
| Kim_Vocal_2 + DeepFilterNet (20 dB cap) | **-34.5 dB** | 0.568 |
| Voc_FT + DeepFilterNet (20 dB cap) | -33.5 dB | 0.576 |

Voc_FT let more tonal music through (spectrograms in `qc/`), so Kim_Vocal_2 was chosen. The old htdemucs stems removed almost no background, which explains what CEC heard.

## Second pass on the cleaned, cut segments
- Speakers re-scored with the same thresholds: 0 dropped.
- Clipping: 0. The sources peak at 0.94 at most.
- Shorter than 1.5 s: 0.
- Music residue: 7 dropped. The test was stable tonal tracks of 0.4 s or more between 250 Hz and 7.5 kHz, totalling 1.5 s or more, checked by eye against spectrograms. Clips: ep117, ep148, ep270, ep346, ep361, ep401 (2.62 s), ep407 (5.50 s).
- Corpus consistency: 5 dropped as outliers. The test was leave-one-out similarity to the centroid of all other kept segments, below 0.57, plus a 2-cluster split. Clips: ep203 at 6.75 s, ep372 at 0.15 s, ep416 at 4.79 s ("You're gonna drown that burger. Keep the lid on, Joe." sounds like a different character), and ep430 at 0.06 s and 2.17 s.

## Counts
| Stage | Count |
|---|---|
| VAD units, all 324 clips | 865 units / 1052 pieces (39.3 min of speech) |
| Pieces passing the window check | 591 |
| Spans after merging | 330 |
| Kept after pass 1 | 255 (75 dropped: 48 below the span-score threshold, 27 shorter than 1.5 s) |
| Dropped in pass 2 | 7 (music) |
| Dropped in pass 3 | 5 (outliers) |
| **Final** | **243 segments** |

## Similarity on the final master
Final means after loudness normalisation, re-cut from the master:

| Measure | Min | Mean | 5th percentile |
|---|---|---|---|
| ECAPA vs voiceprint | **0.512** | **0.695** | 0.538 |
| Resemblyzer vs voiceprint | 0.787 | 0.890 | 0.825 |
| Leave-one-out centroid (ECAPA) | 0.577 | 0.742 | |

- The 2-cluster test splits 242 segments from 1 (ep234, centroid cosine 0.60). No second speaker cluster appears.
- Before and after cleaning (ECAPA, raw source span against cleaned segment, same spans): mean rises from 0.668 to 0.694, and minimum from 0.437 to 0.512.

## Spot-check
- faster-whisper small.en transcribed 6 random 30 s windows (01:30, 02:30, 06:00, 24:00, 24:30, 25:00). Every one is first-person Watcher narration about tide, harbour and gulls. Full text is in `spotcheck.json`.
- 3 s ECAPA windows inside them: mean 0.53 to 0.62, minimum 0.30 to 0.46. Low minimums come from windows that straddle a 1 s gap.
- Whisper wandered in two places: a repetition loop ("Storm will. Storm will.") and "tired doctor". Transcribing those segments on their own gave normal text.

## Remaining doubts
- Sora regenerates the Watcher's voice in each episode, so his timbre drifts between episodes. A similar-sounding old male character cannot be ruled out by embeddings alone.
- 19 kept segments sit just above the threshold (ECAPA 0.50 to 0.55): ep056, ep092, ep096, ep134, ep155, ep205, ep219, ep234, ep241, ep298, ep328, ep336, ep355, ep370, ep372 (seg 188), ep381, ep397, ep403 and ep416 (seg 224). These are worth a listen.
- ep372 and ep416 each still contribute one segment after a neighbour from the same clip was dropped as an outlier.
- 3 spans scored 0.35 to 0.50 and were dropped, in clips that also have kept segments: ep134 0.03 to 3.12 s, ep247 2.81 to 5.04 s, ep292 0.15 to 2.70 s. These could be the Watcher in a different delivery, or a similar-sounding character.
