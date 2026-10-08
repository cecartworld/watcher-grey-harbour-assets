# The Watcher of Grey Harbour — "The Pier and the Pirate" (~32 s)

Built 2026-09-29 PT. Everything here was made with free tools only. No payment, no card, no password entered.

## Deliverables
- **Final video:** `watcher-pier-pirate.mp4` — 1920x1080 (upscaled from 720p Veo output), 24 fps, H.264 + AAC 48 kHz, 32.0 s, about -15 LUFS integrated, true peak -1.9 dBFS
- Captions sidecar (not burned in): `watcher-pier-pirate.srt`
- Stills: `stills/` (4 keyframes at 1376x768 plus 1 frame grab from the final video at 1080p)
- Source clips: `clips/` · Keyframes: `keyframes/` · Audio stems and mix: `audio/` · Scripts: `work/mix.sh`, `work/assemble.sh`

## Shot list (hard cuts, fade in from black and fade out at the end)
| Time | Shot | Audio |
|---|---|---|
| 0–8 s | Wide establishing: the Watcher on the pier, the pirate crawls out of the sea | Watcher narration (cloned voice), 1.0–8.3 s |
| 8–16 s | Low angle from the water's edge: the pirate looks up and speaks | Pirate: "The key to life is the key inside you," 11.3–14.1 s |
| 16–24 s | Over the Watcher's shoulder: the pirate digs through his pockets | Pirate: "and I have many..." 18.1–19.2 s, distant ship horn |
| 24–32 s | Close-up: the rusty key is handed over and the Watcher's hand closes | Pirate: "Yours is here." 26.3–27.4 s |

## Tools
- Keyframes: Google Flow, Nano Banana 2 (the reference drawing was used as an ingredient). 0 video credits.
- Video: Google Flow, Veo 3.1 Lite image-to-video, 8 s at 720p per shot. 5 generations × 10 = **50 free daily credits** (4 shots plus 1 regeneration of shot 3, because the first version had a spiral artifact in the fog).
- Watcher narration: VoiceStudio / OmniVoice clone, profile 71e02957 (CPU).
- Pirate voice: VoiceStudio / OmniVoice voice design ("male, elderly, very low pitch, british accent", seed 42). It is not a real person's voice. Post-processing: pitch shifted down 9%, gravel saturation layer, EQ and a pier slap echo.
- Mix and edit: ffmpeg (sidechain ducking of the ambience under the dialogue, limiter). Levels and line timing were checked with faster-whisper.

## SFX credits (Wikimedia Commons)
- Boat by a wharf 2.ogg — ezwa — Public domain — https://commons.wikimedia.org/wiki/File:Boat_by_a_wharf_2.ogg
- Boat by a wharf 3.ogg — ezwa — Public domain — https://commons.wikimedia.org/wiki/File:Boat_by_a_wharf_3.ogg
- Creaky wooden casket.ogg — stephan — Public domain — https://commons.wikimedia.org/wiki/File:Creaky_wooden_casket.ogg
- Creaky wooden swivel chair.ogg — chocoholic — Public domain — https://commons.wikimedia.org/wiki/File:Creaky_wooden_swivel_chair.ogg
- Cruise ship Albatros ship horn.ogg — Tvabutzku1234 — CC0 — https://commons.wikimedia.org/wiki/File:Cruise_ship_Albatros_ship_horn.ogg
- Fog signal Bremerhaven.ogg — Tvabutzku1234 — CC0 — https://commons.wikimedia.org/wiki/File:Fog_signal_Bremerhaven.ogg
- Gulls above the street at dawn.ogg — earthcalling — Public domain — https://commons.wikimedia.org/wiki/File:Gulls_above_the_street_at_dawn.ogg
- Ocean Waves on a Tropical Beach.ogg — Jarrod stanley — CC0 — https://commons.wikimedia.org/wiki/File:Ocean_Waves_on_a_Tropical_Beach.ogg
- WWS Seffleboatengine.ogg — Work With Sounds / Torsten Nilsson — CC BY 4.0 — https://commons.wikimedia.org/wiki/File:WWS_Seffleboatengine.ogg
- WWS ShipSodekshipsbell.ogg — Work With Sounds / Museum of Municipal Engineering — CC BY 4.0 — https://commons.wikimedia.org/wiki/File:WWS_ShipSodekshipsbell.ogg
- Water over rocks as tide recedes.ogg — earthcalling — Public domain — https://commons.wikimedia.org/wiki/File:Water_over_rocks_as_tide_recedes.ogg
- XC707075 - European Herring Gull - Larus argentatus.mp3 — Sonothèque ADVL — CC0 — https://commons.wikimedia.org/wiki/File:XC707075_-_European_Herring_Gull_-_Larus_argentatus.mp3
The Work With Sounds items are CC BY 4.0, so the attribution above must be kept if the video is published. The other items are CC0 or public domain.
