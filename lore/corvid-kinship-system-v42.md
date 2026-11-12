# Corvid kinship system (v42 design consolidation)

Status: CANON design from existing beats. Saved to the repo on CEC's yes (2026-11-11 11:53 PM PT, own words: "Save the crow-feeding notes to the repo/into the game. The lookout can be a crow-feeding spot."). In-game placement of the Lookout feeding spot belongs to the architects (Brautigan, Arthur); crow/raven meshes are still an open pick.
Lock: CEC 2026-11-10 5:53 PM PT, own words in Arthur's chat, widget pick "Same as the kinship beat" (idea first raised t260u: the more The Watcher feeds the crows/ravens, the more they become friends and help).
Source of every beat below: `lore/v40-staged/PUZZLES.md` (uncommitted). Nothing new is invented here; this file only gathers the existing beats into one build order.

## Cast (unchanged)
- Old Hoodie: hooded crow, one white feather, leads the town flock, roosts on Carrion Row (v33c names).
- Ebenezer: the Market raven (P2.197).
- Huginn and Muninn: the Watcher's own shoulder ravens (P2.58-P2.63). Not part of the wild flock and not affected by kin.
- Crowther: the Tavern regular, not a bird.
- Lookout crow (wildlife batch 1, x 1.4, z 50.6): stands in for Old Hoodie's flock for now, on a short loop (Arthur's path draft). No raven kitbash yet.

## Feed item
- `I.birdseed` (3 feeds). Never popcorn (popcorn belongs to Selkie and the Sea Scorpions throw).
- Sources: Cookie for 4 GHA tokens (P2.197); Mrs. Crumb, The Carrion Crow, 1 Groten (P2.227); prize shelf 8 tickets (P2.240); one free sack from Mrs. Crumb's posy repay (P2.233).

## Feeding spots
- Plaza fountain (P2.197, original spot).
- The Lookout, by the lookout crow (CANON, CEC 2026-11-11 11:53 PM PT). Feeding here works exactly like the Plaza: it counts toward the 3 teaching Days and, after `crows_taught`, toward the once-per-Day kin +1. It adds no new reward or rule. Exact placement is for Brautigan and Arthur.

## Stage 1: teach the crows (P2.197)
- Feed at a feeding spot on 3 different Days. Sets `crows_taught`.
- Then Old Hoodie's flock leaves 1 Groten a Day on the Watcher's bench (plus odd trinkets).
- Ebenezer, fed once, sets `F_EBENEZER`: brings back items the player lost (spare-item safety).

## Stage 2: kinship meter (P2.228)
- `corvid_kin` 0-5, diegetic, starts after `crows_taught`.
- +1 (max once per Day): feeding, returning a fallen fledgling, freeing a crow from twine.
- -1: scattering a fed flock with the Revenant's cold draught; taking a trinket from Old Hoodie's roost.
- Feedback: one crow on a nearby roof per point; bench gifts (button, sea-glass, bent pin, Groten).
- Kin 0 after a mean act: comedic harassment (hat pinched, one feed returns it). No fail state; one feed always lifts kin +1.
- Extra kin outside the daily cap: plush raven on the roost, one-time +1 (P2.249); A Hundred Eyes, one-time +1 (P2.273).

## Help by kin level (existing payoffs)
| Kin | Payoff | Beat |
|---|---|---|
| ≥1 | Seed scatter I: flock drives off the clinicians, page 4 found | P2.229 |
| ≥1 + storm Day | Seed scatter II: flock clears the tourists from stranded Nevermore | P2.235 |
| ≥1, first night in Alley | A Hundred Eyes scare, button or Groten, kin +1 | P2.273 |
| ≥2 | Dropped messenger note under the roost (dig hint) | P2.257 |
| ≥3 | Black rose petal on Kaye's step (Widow clue 4) | P2.267 |
| ≥4 | Caws warn of a Bureau crab inspector or PSY-CORP clinician; flock mobs a pickpocket | P2.228 |
| ≥4 | Old Hoodie drops the night's sealed order (`I.echo_order`) | P2.261 |
| ≥4 | Kaye stands down at the procession | P3.20 |
| any | Tin gull whistle calls the flock without seed once a Day (alt for P2.229/P2.235) | P2.240 |
| any, night | The bowing on Carrion Row | P2.256 |

## Soft-lock check (from existing notes)
- Every required payoff has a low-kin route: P2.261 also opens with `J.hoodie_messenger` + 2 of P2.258-260; P2.229/P2.235 also work with the gull whistle; P3.20 has a canon fallback (Kaye leads).
- Seed is re-buyable from three sources. Crow Groten is one of four renewable Groten sources.
- No timers fail.

## Build notes for later (do not build until CEC says yes)
- State: `crows_taught`, `corvid_kin` (int 0-5, daily +1 cap with two named exceptions), `F_EBENEZER`, bench-gift roll.
- Visual: count of roof crows = kin. The lookout crow is the only flock mesh in game now; more crows wait on a CEC yes for meshes.

## Still open (waits on CEC; do not invent)
- Which crow/raven meshes to use for Old Hoodie, Ebenezer, and the roof crows (Polyfork vs kitbash).
- When to commit `lore/v40-staged/PUZZLES.md` (this file references it; it is not yet in the repo).
