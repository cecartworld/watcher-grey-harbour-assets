# Reference voice — Model Reference (Ebb And Flow)

**Playlist index:** 439  
**Title:** Ebb And Flow  
**Video ID:** `Ii0GPplYMSE`  
**URL:** https://www.youtube.com/watch?v=Ii0GPplYMSE  
**Reference audio:** `voice-catalogue/reference/ep439-Ebb-And-Flow.wav` (16 kHz mono WAV)  
**Also present at:** `groups/A-ebb-and-flow-reference/audio/ep439-Ii0GPplYMSE.wav`, `_work/audio/ep439-Ii0GPplYMSE.wav`

## Canon note
**Ebb And Flow** is the **first Watcher episode ever** (publication / creation order). Its Watcher VO is the **Model Reference Voice** for this catalogue. Playlist index 439 is an artifact of YouTube playlist ordering, not episode chronology.

## Watcher line (VO)
> "Boats come and go / Same tide, different day / Wonder if I'll ever follow."

## CEC examples expected to share this voice
When the same Watcher VO is used: **Sea Surprises**, **Sky Ships**, **Breathe While You Can**, and similar titles should land near this reference if embeddings agree.

## Superseded reference
- **Was:** playlist index 1 **Library Students** (`pWMZa1Lc7DU`) — previously treated as Model Reference Voice (incorrect for canon chronology).
- **Archived WAV:** `reference/archived-ep001-Library-Students.wav`
- Library Students remains in the catalogue as a scored clip (not the reference). Old group folder `groups/A-ep1-reference/` is superseded by `groups/A-ebb-and-flow-reference/`.

## Method
1. Reuse existing mono 16 kHz WAVs from `_work/audio/` (no re-download).
2. Keep silent list unchanged (RMS / speech / ASR rules already applied).
3. Embed with Resemblyzer `VoiceEncoder`; cosine similarity vs **Ebb And Flow**.
4. **Group A** if similarity **≥ 0.78**; **Group B** if **< 0.78**.
5. Do not invent British or finer accent clusters without clear evidence.

Do not invent dialogue. Canon spellings apply in catalogue text.
