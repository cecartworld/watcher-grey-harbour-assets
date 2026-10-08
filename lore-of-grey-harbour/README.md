# Lore of Grey Harbour

Catalogue deliverable for **CEC's The Watcher of Grey Harbour** project: every public-episode ASR transcript that exists, plus a synthesized world bible and dedicated Watcher observations.

**Page stays gated** — this folder does not touch Wix.

## Counts

| Item | Count |
|------|-------|
| Playlist listed | 554 |
| Public watched | **439** (indices 1–439) |
| Private skipped | 115 (440–554) |
| Transcribed (speech) | **434** |
| Silent / music-only | **5** (ep055, 078, 185, 398, 418) |
| Voice Group A (Ep1 reference cluster) | 369 |
| Voice Group B (holding bin) | 65 |

439 public = 434 transcribed + 5 silent.

## How to use

1. **`INDEX.md`** — sorted episode table (#, id, short title, voice group, silent flag, transcript path).
2. **`transcripts/`** — one `.txt` per speaking episode (`epNNN-<youtubeId>.txt`). Headers note ASR model and voice group; body is raw faster-whisper text.
3. **`silent/`** — notes the five episodes with no transcript.
4. **`GREY-HARBOUR-BIBLE.md`** — long-form happenings + characters bible (synthesis across batches 01–18). Prefer this over raw ASR for proper nouns.
5. **`THE-WATCHER.md`** — evidence-grounded observations on The Watcher character.
6. **`CANON.md`** — CEC authoritative spellings (Arcade, Groten, Salvoltar, Selkie, Sirena, PSY-CORP).

## ASR caveat

Transcripts are **faster-whisper/base**, auto language, **not speaker-diarized**. Proper nouns are often garbled (Grenlo Harbou, Salvatar, Groosten, etc.). Interpretive docs in this folder use **CEC canon** over raw ASR. Watch notes / discoveries remain the primary visual+dialogue evidence base for the bible.

## Sources (upstream)

- Voice catalogue: `../voice-catalogue/groups/{A-ep1-reference,B-other-or-unassigned}/`
- Watch notes + discoveries: `../notes/batch-NN-*.md` (01–18)
- Rolling bible / summary: `../notes/world-bible.md`, `../notes/WORLD-BIBLE-SUMMARY.md`
- Inventory: `../inventory/playlist.jsonl`
- Progress: `../PROGRESS.md`

## Do not invent lore

All character, place, and happening claims in the bible and Watcher essay are grounded in existing notes, discoveries, manifests, or transcripts. Open mysteries from the series description frame stay open.
