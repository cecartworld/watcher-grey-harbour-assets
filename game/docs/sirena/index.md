# Sirena's Songs (clue index)

Three clue-bearing Sirena sea shanties wired into the game via `HarbourAudio.play_sirena_ballad(index, buoy)`.
Full lyric sheets live in `godot-pier/docs/sirena/`. Audio: `res://audio/music/sirena/*.ogg` (mastered ~−16 LUFS, Vorbis q5).

| # | Title | File | Setting | Clue thread |
|---|---|---|---|---|
| 1 | The Receipt of the Tide | `01-receipt-of-the-tide.ogg` | the buoy, day/twilight fog | taken by the sea and lent back; "return when ready" (red door, crate) |
| 2 | The Booth That Calls Collect | `02-booth-that-calls-collect.ogg` | the buoy, dusk/dark after the rig lights | the two booths, the rig, 1893, "you hold the key"; points west |
| 3 | Moonbath for Two | `03-moonbath-for-two.ogg` | **moonlit / night**: under the last lantern pole at the pier end, full moon, with **the Pale Child** | "breathe while you can"; the Library book; the keeper's 43 years of watching |

## API

```gdscript
HarbourAudio.play_sirena_ballad(1, buoy)   # Receipt of the Tide
HarbourAudio.play_sirena_ballad(2, buoy)   # Booth That Calls Collect
HarbourAudio.play_sirena_ballad(3, buoy)   # Moonbath for Two (night)
HarbourAudio.stop_sirena_ballad()
HarbourAudio.get_sirena_ballad_index()     # 0 if none playing
```

While a ballad plays, the 30 s `sirena_song` loop on the buoy is paused and area music is ducked (Music bus only) through the existing `duck_for_dialogue` path. When the ballad ends, the loop resumes and the duck lifts (unless WatcherVoice is still speaking).

## Sources

Taken from `godot-pier/docs/sirena/index.md` (Watcher lyric sheets, CEC-approved compositions on ElevenMusic).
