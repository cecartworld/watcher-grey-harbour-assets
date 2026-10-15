# The Watcher's dialogue (preset branching chains)

The shipping game (Steam, iOS, Android) uses **preset branching dialogue**: every Watcher line is written here,
has a stable id, and maps 1:1 to a pre-rendered voice file. The live LLM was only for prototyping; it is still
there as a debug toggle (`[dialogue] llm_debug=true` in `npc_config.cfg`, default `false`).

| File | What it is |
|------|------------|
| `dialogue/watcher.json` | The dialogue tree: the **source of truth**. Edit this. |
| `dialogue/lines.json` | Speakable export for the voice pipeline: `[{"id": "...", "text": "..."}]`, Watcher lines only. **Generated**, do not edit by hand. |
| `scripts/dialogue_runner.gd` | The runtime (~500 lines, no plugin). |
| `scripts/dialogue_ui.gd` | The existing dialogue box, now with choice buttons and a bark subtitle. |
| `tools/dialogue/export_lines.py` | `watcher.json` -> `lines.json` (`--check` = fail if out of date). |
| `tests/test_dialogue.gd` | Data test: ids, targets, orphans, walk, lines.json. |
| `tests/test_dialogue_ingame.gd` | In-game test in `scenes/main.tscn` (first meeting, return visit, visit flags, voice file). |

## Why a JSON tree and our own runtime (not Dialogic 2)

Dialogic 2 is MIT-licensed (fine), but in October 2026 it is still **alpha** (2.0-alpha-20 had to fix Godot 4.7
breakage and changed its save format). It brings its own text box, save system, state and timeline files.
We need much less: one NPC, a small tree, one line = one voice file id, a flat `lines.json` for the voice pipeline,
the existing dialogue box, and the existing `Main.reply_ready(text)` hook. A JSON file plus a short GDScript runtime
does exactly that. There is no plugin to pin or migrate, nothing changes in the export, the text diffs cleanly in
git, and it costs nothing on mobile.

## Format (`watcher.json`)

```jsonc
{
  "format": "grey-harbour-dialogue", "version": 1,
  "voice_path": "res://audio/voice/watcher/{id}.ogg",
  "entry": { "first_meeting": "w_intro_001", "return": "w_greet" },
  "barks": { "approach": ["w_bark_appr_001", ...], "idle": [...], "ambient": [...] },
  "visit_flags": [ { "flag": "visited_market", "boxes": [[cx, cy, cz, sx, sy, sz]], "points": [[x, y, z, r]],
                     "nodes": [{"name": "GH_TelephoneBooth", "radius": 2.2}] }, ... ],
  "nodes": [ ... ]
}
```

There are three node types. `type` defaults to `"line"`.

**line**: the Watcher says something.
```json
{ "id": "w_fog_001", "topic": "fog", "speaker": "watcher",
  "text": "The fog is a ledger, little ghost.\nIt remembers debts, and sighs.",
  "voice": "res://audio/voice/watcher/w_fog_001.ogg",
  "choices": [ { "text": "Will it ever lift?", "next": "w_fog_002" },
               { "text": "Someone at the Market sells it in bottles.", "next": "w_fog_005", "require_flag": "visited_market" } ] }
```
- `text`: 1-4 display lines joined by `\n`. Write numbers as words ("eighteen ninety-three") so the subtitle
  matches the voice. No stage directions, no markup, no `...` or dashes.
- Each line needs exactly one way on: `choices` (buttons), `next` (a **Continue.** button; if `next` leads to a
  menu, the menu's buttons show at once), or `"end": true` (a **Step back.** button that closes the box).
  Bark lines have none of these.
- Optional: `set_flag` (string or array; set when the line is shown), `require_flag` / `time` (barks only).

**menu**: buttons with no new line (the last line stays on screen). `{ "id": "w_menu_1", "type": "menu", "speaker": "none", "choices": [...] }`

**branch**: routing with no text. The first branch that matches wins. With `"random": true`, one matching branch
is picked at random. If none match, it falls back to `next`.
```json
{ "id": "w_greet", "type": "branch", "speaker": "none",
  "branches": [ { "require_flag": ["visited_shed", "!greeted_shed"], "next": "w_greet_shed" },
                { "time": ["dark"], "next": "w_greet_dark" } ],
  "next": "w_greet_twilight" }
```

**choice**: `{ "text", "next", "set_flag"?, "require_flag"? }`. Use at most 9 choices; keys 1-9 pick them.
At least one choice in every list must be unconditional, so a list is never empty.

**Conditions**: `require_flag` is `"flag"`, `"!flag"` (not set) or an array of those (all must hold).
`time` is a list of `morning`, `noon`, `twilight` or `dark`, read from `scripts/day_night.gd` (`DayNight.period`).

## How a conversation runs

1. **E** (or the interact action) at the lantern starts `first_meeting` until `met_watcher` is set
   (by `w_intro_009`). After that it starts `return`.
2. `w_greet` checks the one-shot "after you visited X" greetings first. Each sets its `greeted_*` flag, so it is
   heard once. Then it picks a greeting for the current period at random (`w_greet_morning` / `_noon` /
   `_twilight` / `_dark`).
3. Greetings lead to the hub menus: `w_menu_1` (who are you, what am I, the fog, the sea and the Pier Thing, the town
   and its people) -> `w_menu_2` (Arcade and Salvoltar, Market and Groten, Selkie and Sirena, PSY-CORP) -> `w_menu_3`
   (Bureau of Sand, telephone, the shed with the red door, time of day). The menus are split three ways so phone
   screens are never more than 7 buttons tall.
4. Every topic ends with **Ask something else.** (`w_hub`: one of 5 short prompts, then `w_menu_1`) or
   **Farewell.** (`w_bye`: a random goodbye that suits the period).
5. Every Watcher line (barks included) fires `Main.reply_ready(text)`, the existing hook for Cornelius' voice and
   audio. If `res://audio/voice/watcher/<id>.ogg` exists, the runner plays it from the Watcher's head on the
   `WatcherVoice` bus. To stop WatcherVoice from also sending that line to the TTS server, it switches
   `WatcherVoice.voice_enabled` off just for that one emit. It also raises `WatcherVoice.speaking_changed` while
   the file plays, so `HarbourAudio` ducks the music. With no file, the line is text only, unless
   `[dialogue] live_tts_for_missing=true` (dev preview through the live TTS).

**Barks** are short lines shown as a subtitle while the box is closed:
- `approach`: the revenant steps into the talk zone.
- `idle`: they linger there for 28-45 s without talking.
- `ambient`: they are within `ambient_radius` (22 m) but not in the zone, every 60-100 s.

They can carry `time` and `require_flag`. `[dialogue] barks=false` turns them off.

## Flags

Flags persist in `user://watcher_dialogue_state.json`. Debug: `-- --dialogue_reset` clears them, `-- --dialogue_persist=0` writes no save file, and
`-- --dialogue_flags=visited_market,met_watcher` sets some.

| Flag | Set by |
|------|--------|
| `met_watcher` | `w_intro_009` (end of the first meeting) |
| `visited_market` | walking onto the Market pier (box = the `market_pier` music box) |
| `met_salvoltar` | at the Grey Harbour Arcade, the quay building facing the sea that used to carry a TAVERN sign (`tavern` box). Salvoltar is only in the Arcade (CEC, 2 Oct 2026) |
| `visited_charms` | standing in the Market pier aisle in front of PIER WITCHES' CHARMS (x 7.6, z 7.0, r 1.7 m) |
| `visited_shed` | the shed landing at the red door (x -1.9, z -25.6, r 1.6 m) |
| `visited_telephone` | the drowned beach booth (`phone_booth` box) or within 2.2 m of the pier booth `GH_TelephoneBooth` |
| `visited_bureau` | the sandcastle on the shingle (`bureau_of_sand_castle` box) or the plaza kiosk (`bureau_of_sand` box) |
| `visited_tavern` | the Grey Harbour Tavern on the plaza (`ship_chandler` box). The quay `tavern` box is the Arcade now |
| `visited_times` | the Grey Harbour Times frontage (`grey_harbour_times` box) |
| `greeted_*` | the matching one-shot greeting has been heard (`greeted_charms` also sets `greeted_market`) |

Visit areas live in `visit_flags`. To add a place, add a box, point or named node there. Coordinates are Godot
world coordinates (the boxes are copied from `[music_zone_bounds]`). The runner checks the player's position
twice a second. Other scripts can call `$DialogueRunner.set_flag("name")` directly.

## How to add or change lines

1. Edit `dialogue/watcher.json`. Give a new line the next free id in its topic (`w_fog_007`), `"speaker": "watcher"`,
   `"voice": "res://audio/voice/watcher/w_fog_007.ogg"`, a `topic`, and exactly one of `choices` / `next` / `end`.
   Hook it in from an existing choice or branch, or the test will report an orphan.
   **Never reuse or renumber an id**: ids are voice file names. If a line's words change, its voice file has to be
   re-rendered.
2. `python3 tools/dialogue/export_lines.py` regenerates `dialogue/lines.json`.
3. `godot --headless --path . -s res://tests/test_dialogue.gd` (data) and
   `godot --headless --path . -s res://tests/test_dialogue_ingame.gd` (in game). Both should print `RESULT: PASS`.
4. The voice pipeline renders `lines.json` to `res://audio/voice/watcher/<id>.ogg`. A line without a file
   just plays as text.

Voice: the Watcher. Short and poetic, melancholy, wise and a little dry, 1-4 lines a beat. He calls the player
*little ghost*, *pale one* or *revenant*. Canon spellings are in `../../lore-of-grey-harbour/CANON.md`: Grey Harbour
Arcade, Groten, Salvoltar, Selkie, Sirena, PSY-CORP. He never names his employer or what he watches *for*. Where the
lore is open, he keeps it open.

Canon pass of 2 Oct 2026 (CEC): Salvoltar (automaton, waxed upturned moustache, glowing purple crystal ball) is only in
the Grey Harbour Arcade on the quay; the Market's booth is the Pier Market witches' charms. PSY-CORP's rig stands offshore
of the Arcade, lit at night; townsfolk come back odd. The red-door shed holds the brass key and the STORMS KEEP SECRET
typewriter. The Watcher's eyes are always white, no pupils. Only the Watcher can see the revenant (the witches and Selkie
might, one day). Changed lines got new ids; see `../../../scratch-dialogue/` for the backup and changelog.

## Export note

`.json` files are packed by Godot's exporter as-is. The voice `.ogg` files must be **imported** (in `res://`), not
loose files, to be found in an exported build (`ResourceLoader.exists`). The repo's `export_presets.cfg` has only
Linux and Web presets so far; the iOS and Android presets still need to be added.
