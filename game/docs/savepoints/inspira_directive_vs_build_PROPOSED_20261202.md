# Interaction UX Directive vs what's built (origin/main) — PROPOSED, 2026-12-02

**Status: PROPOSED, paper only.** Written 2 Dec 2026, 11:55 PM PT. Authorizing ids: pt357u, pt358u. No commit, no push, no repo or game edits.

**Directive (verbatim):** `savepoints/reference/INTERACTION_UX_DIRECTIVE_CEC_20261202.md` (4,414 B, CEC t356u, 11:44 AM PT).

**Code read (read only):** `origin/main` `95889cd` text extract at `/workspace/inspira-gaplist/main`, plus the matching project files and bundled Popochiu 2.2.0 templates under `game/addons/popochiu/` (9_verb, 9_verb_high_res, simple_click, simple_click_high_res). Key files: `game/game/gui/gui.gd`, `game/rooms/demo/demo_room.gd`, `game/game/npc/npc_hooks.gd`, `game/scripts/hotspot.gd` (`GHHotspot`), `game/rooms/demo/demo_world.gd`, `game/rooms/beach/beach_room.gd`, inventory item scripts, `game/game/gui/templates/9_verb/components/9_verb_hover_text/`.

**Still open, not decided:** the directive's Act 3 "Dual-Character Synthesis" vs CEC's Watcher-only Act 3 (t345u / t407u). Rows that touch it are flagged, not resolved.

This audit replaces the earlier paraphrase in `inspira_interaction_audit_PROPOSED_20261202.md` where the two differ. The 65-row verb map in that file still stands (left-click / right-click / item-drag / rest spots).

---

## 1. Recommended path (least resistance)

**Keep the hidden 9-verb bar internally. Do not swap the GUI template to `simple_click`.**

`gui.gd` already extends `9_verb_high_res` and hides `%9VerbPanel` unless `grey_harbour/show_verb_bar` or `--verb_bar=1` is set (CEC 16 Oct: "a different interaction method comes later"). `demo_room.gd` already maps right-click to `V.LOOK_AT` and, when the bar is hidden, left-click to `default_command(hs)` (talk if talkable, pick up / use if not `look_only`, otherwise walk). That is the directive's two-button model in all but name.

Swapping to Popochiu's bundled `simple_click` / `simple_click_high_res` template **regenerates** `game/game/gui`, which would overwrite `gui.gd` and force a port of every `V.*` dispatch (~20 checks in `npc_hooks.gd`, plus room scripts). High risk, no extra behaviour the hidden bar cannot give.

Build on top of what is there:

1. Watcher lane: contextual hover labels (not `E.get_current_command_name()`), per-character look text, `on_item_used` on hotspots with close-but-wrong lines, rest-spot hotspots (the old Anchor), generous default hit-boxes, and the two Act 2 set-point swaps (P2.98 / P2.99). Leave Act 3 swap policy to CEC.
2. Arthur lane: cursor icons that follow affordance and the active character; hover-label typography.
3. Keep `--verb-bar=1` as a debug toggle only.

---

## 2. Score

Of the directive's points below: **2 match**, **8 are partial or missing**, **1 is open** (Act 3 dual play). Nothing already built fights the two-button rule; the gaps are labels, cursors, item feedback, hit-box policy, and per-character data.

---

## 3. Table

| # | Directive point | Current build | Matches? | What to change | Lane | Risk |
|---|---|---|---|---|---|---|
| D1 | Eliminate verb grids. Left-click = primary contextual action / use / pick up. Right-click = examine / character thought. | `gui.gd` hides the 9-verb panel by default. `demo_room.gd` `_on_bg_input`: right-click → `V.LOOK_AT`; left-click with the bar hidden → `default_command` (talk / use / pick up / walk). After every click, `E.current_command` is reset to `V.WALK_TO`. `--verb_bar=1` still shows the 9-verb grid. | **Partial** | Leave the bar hidden in play. Do not ship `--verb_bar=1` as a player option. Optionally delete or gate the 9 verb buttons so a setting cannot bring the grid back in a release build. | Watcher [Arthur UI] | Low, if the template is kept. High if the project is switched to `simple_click` (regenerates `game/game/gui`, breaks `gui.gd` and `V.*` hooks). |
| D2 | Immediate, context-aware hover prompt on a 3D hotspot (examples: "Inspect weathered lantern", "Manifest through iron gate"), so the player knows what the active character can do. | Hover is `G.show_hover_text("%s %s" % [E.get_current_command_name(), hs.display_name])` (`demo_room.gd` line 121). With the bar hidden this is usually **"Walk to \<name\>"**, even when left-click will talk or pick up. The 9-verb hover widget does the same verb + name pattern. | **No** | Drive the hover from the *contextual* action (`default_command` + a per-character label string), not from `E.get_current_command_name()`. Data: one hover string per hotspot per character. | Watcher [Arthur UI] | Medium. Every hotspot needs label data. Until then, a generic fallback ("Talk to…", "Take…", "Look at…") is enough. |
| D3 | Distinct character lenses. Revenant: ghostly / atmospheric / memory, supernatural prompts. Watcher: grounded, investigative, physical tools. Hover *and* examine differ. | One `look_text` on `GHHotspot`. `C.player.say(hs.look_text)` on look. No `look_text_revenant` / `look_text_watcher`. Act 3 automatically swaps the body (`demo_world.gd` `apply_act`); Act 2 has no mid-act swap, so only the Revenant's look is used in Acts 1–2 today. | **No** | Split look and hover text per character. When the Watcher is active (Act 3 now; Act 2 after P2.98 / P2.99), pick his strings. | Watcher [Dali lines] | Medium. Lots of copy; no engine conflict. |
| D4 | Clarity of goals and tools. No obscure wordplay, no moon logic, no guessing at a hidden verb. Challenge is cause-and-effect — "especially when coordinating actions between the Revenant and The Watcher in Act 3." | Puzzle notes already ban moon logic. Left-click defaults remove verb-guessing *if* hover is fixed (D2). Act 3 dual-character coordination is **not decided** (directive vs t345u / t407u Watcher-only). | **Partial / open** | Fix hover (D2) so the action is obvious. Do **not** change Act 3 dual-play policy until CEC answers. | Watcher | Low for hover. Act 3 policy is CEC's call. |
| D5 | "Aha!" not interface friction. Generous hotspot hit-boxes (`-colonly` meshes in Blender), readable in fog; no pixel hunting. | Interaction hotspots are scripted `Area3D` + `BoxShape3D` (`GHHotspot.setup`), **not** Blender `-colonly` meshes. Those names (`COL_* -convcolonly`) are world collision (walls, plinths), not click targets. Sizes vary: lunch-table shell 0.18 m, "Out To Lunch" sign 0.16 × 0.12 × 0.06, telescope bits 0.08 × 0.05 × 0.10, some beach props 0.22 × 0.05 × 0.30. Larger ones (crates, lens views) are fine. No "at least 1.4× visual, extend to the floor" rule in code. | **Partial** | Keep scripted boxes (do not hijack `-colonly` collision). Add a size floor and extend boxes to the walkable floor in front of small props. Audit the tiny signs and telescope parts. | Watcher [Brautigan] | Low. | 
| D6 | Three clean behaviours: inspect, collect portable items, test tools or ghostly abilities. Flavour looks stay short and per-character. | The three behaviours exist as right-click look, left-click take / use, and (intended) item drag. Item-on-hotspot is not wired (see D9). Flavour looks are one shared `look_text`, often long or missing. Inventory `_on_click` / `_on_right_click` mostly call `E.command_fallback()`. | **Partial** | Wire item-on-hotspot (D9). Keep flavour lines short and split them per character (D3). Give inventory items a right-click examine line instead of the fallback. | Watcher | Low. |
| D7 | Fairness and safe state. Never consume, destroy, or lock away a required item before its puzzle is solved. In Act 3 (Dual-Character Synthesis), a state change by either character must stay recoverable whatever the swap order. | No CORE consume-to-fail path is built yet (most CORE item uses are still unbuilt). Generic fail lines never take the item. Unique items have no confirm step. Act 2 set-point swap (P2.98 / P2.99, t342u) is **not built**. Act 3 is a one-way body swap Revenant → Watcher at `set_act(3)` (`demo_world.gd`, `beach_room.gd` `set_player_body`); the Revenant figure is hidden and his talk zone removed. There is no mid-Act-3 swap and no swap-order recovery. | **Partial / open** | For items: wrong use returns to the bag; unique gives are two clicks (drag, confirm). For Act 2: build the two set points with shared inventory and per-puzzle flags (already proposed in the t356u audit). For Act 3: **do not change the one-way swap until CEC answers.** | Watcher | Medium for Act 2 swaps. Act 3 is blocked on CEC. |
| D8 | `on_interact()` = the single logical primary action for the active character. `on_look()` = character-specific thought, lore without spoiling the solution. | Project code does **not** use `on_interact` / `on_look`. It dispatches Popochiu 9-verb enums (`V.LOOK_AT`, `V.TALK_TO`, `V.PICK_UP`, `V.USE`, …) in `demo_room.gd` and `npc_hooks.gd` (~20 `V.*` checks). Characters have commented-out `on_look_at` stubs. Inventory items use `_on_click` / `_on_right_click`. | **Partial** (same model, different hooks) | Keep the `V.*` dispatch internally; treat `default_command` as `on_interact` and `V.LOOK_AT` as `on_look`. Do not rename every hook unless a template swap forces it. Add per-character branches inside those paths (D3). | Watcher | Low if names stay. High if rewritten to raw `on_interact` across every script. |
| D9 | `on_item_used(item)` on a hotspot: tailored, character-authentic feedback when the attempt is close, never a generic "That doesn't work." | Inventory items implement `_on_item_used(other_item)` (item-on-item) and all call `E.command_fallback()`. I found **no** hotspot or NPC `on_item_used` handler. `demo_room.gd` does not check a selected inventory item when clicking a 3D hotspot. Fail lines are generic: "It doesn't answer.", "I don't think that would help.", "I can only look at that from here." | **No** | Add item-on-hotspot: if an inventory item is selected, left-click a hotspot calls `on_item_used`. Wrong item: close-but-wrong line, item stays in the bag. Required items are never consumed on a miss (D7). | Watcher | Medium. New input path in `demo_room.gd`; every give-puzzle needs lines. |
| D10 | Cursor icons and hover labels update from the hotspot's affordance **and** the active protagonist (Revenant vs Watcher). | `gui.gd` `_get_cursor_name()` returns `super()` (the 9-verb cursor for `E.current_command`). With the bar hidden that is the walk cursor almost always, including over talkable NPCs. No Revenant vs Watcher cursor set. | **No** | A small cursor set per character (look / talk / take / use / wait / give), chosen from `default_command` and the selected item, not from the hidden verb. | Arthur [Watcher] | Low–medium. Art plus a cursor name hook. |
| D11 | Act 3 Dual-Character Synthesis (directive §2.1 and §2.4): coordinating the two, recoverable state in either swap order. | Built Act 3 is a one-way body swap to the Watcher. Canon notes (t345u, t407u, Q4) say Watcher-only, Revenant as counsel. The directive says the opposite. | **Open** | No code or note change until CEC answers. | — | — |

---

## 4. Top mismatches (what to do first)

1. **Hover labels say "Walk to…" instead of the real action** (D2, D10). This is the one players will feel immediately. Fix before anything else.
2. **No item-on-hotspot path, and generic fail lines** (D9, D7). Form 8, Jelly Joy, anklet, seed, keys all need this.
3. **One shared `look_text`, no per-character hover or cursor** (D3, D10).
4. **Tiny hit-boxes on signs and telescope parts** (D5).
5. **Act 2 character swap is unbuilt**; Act 3 policy is still open (D7, D11).

None of these require a GUI-template swap.

---

## 5. Re-check of the t356u interaction audit

I re-read the verbatim directive against `inspira_interaction_audit_PROPOSED_20261202.md`.

**Still good:** left-click / right-click / item-drag model; rest-spot replacement for Anchor; 65-row map (43 OK, 11 WIRE, 6 FIX, 4 REWRITE); close-but-wrong and no-dead-end rules; recommendation to keep the hidden verb bar; Act 3 dual-play flagged as a conflict, not decided.

**Update from the real text:**

- The directive names `on_interact` / `on_look` / `on_item_used` and "3D `-colonly` hotspots." The build uses `V.*` dispatch and scripted `BoxShape3D` areas. Map the names; do not rip out the dispatch or reuse world-collision meshes as click targets.
- Cursor icons are a stated requirement (D10), not only hover labels.
- "Immediate character thought on hover" is an *action prompt* ("Inspect…", "Manifest…"), not only a thought line. Right-click remains the full thought.
- I will not treat the directive's Act 3 wording as a decision (CEC t357u: still open).

Bureau-form and "does the Bureau see the Revenant?" paragraphs in the t356u audit are superseded by t357u (lunch table, crabs can see him). See `inspira_t357u_rulings_PROPOSED_20261202.md` §3.

**t359u:** a receptionist is restored on that same lunch-table flow (Thomasina comes out the front door; no interior room; no GUI change). The hidden 9-verb bar remains the least-resistance path. See `inspira_t359u_rulings_PROPOSED_20261203.md` §2–§3.


## Addendum t360u (2026-12-03)
Act 3 stays **Watcher-only** (CEC left the choice to Inspira: "I don't want to break the game"). No Act 3 character switching. Reason: all 18 Act 3 CORE puzzles, the Ferris reveal, the procession and Endings 1-6 were designed for The Watcher alone, and the Act 2 swap is not built yet. Re-adding the Revenant would mean redesigning those puzzles and re-auditing them for dead ends. The Revenant may still appear in cutscenes and as a hint voice. The directive's two-character hover labels apply to Act 2 only.
