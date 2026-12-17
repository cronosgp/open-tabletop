# Classic formations & curated battles

Built-in, ready-to-play forces drawn only from the consolidated local
Wahapedia 11th-edition runtime catalog (`data/edition_11/*.json`). Open them
from the title screen (**Classic battles & starters**, under *Start tactical
training*), from the New Match lobby (**Browse Classic Battles & Starters…**),
or clone them into an editable draft from **Armies → From Formation…**.

Every formation is labelled **11e Local Catalog · Legality Checked**: points,
model counts and detachments resolve live through `ArmyCapabilities`, and each
roster passes `ArmyLegality.evaluate_selection(..., {"legality_mode": "matched_play"})`
(points limit, Warlord-eligible Character, copy caps, detachment DP budget,
Chapter lock, Support-to-Bodyguard matching, Dedicated Transport passengers,
zero Warhammer Legends). This is local validation against the project catalog,
**not** official tournament certification, and it does not imply every
datasheet interaction is rules-certified.

## New-player starters (500 pts, fast first games)

Eight patrols in a tight band so any starter can play any other starter in a
15–25 minute Solo-vs-AI or hot-seat game. Starters use a 500-point cap with
the single canonical detachment for their faction; the Warlord and verified
Leader attachments are pre-bound.

| Faction | Formation | Detachment | Live total |
|---|---|---|---:|
| Space Marines | Ultramarines Strike Patrol | Gladius | 410 |
| Necrons | Awakened Tomb Patrol | Awakened Dynasty | 390 |
| Orks | Waaagh! Raiding Mob | War Horde | 400 |
| Tyranids | Vanguard Swarm | Invasion Fleet | 390 |
| Astra Militarum | Cadian Platoon Patrol | Combined Arms | 420 |
| Chaos Space Marines | Black Legion Raiding Band | Veterans of the Long War | 400 |
| Aeldari | Craftworld Strike Host | Warhost | 395 |
| T'au Empire | Hunter Cadre Patrol | Mont'ka | 400 |

Starter lists use the `custom` category capped at 500 pts in code so a single
3-DP canonical detachment (Gladius, Awakened Dynasty, War Horde, Invasion
Fleet, Mont'ka) stays inside the local detachment DP budget at training size;
the player-facing tier is still the 500-point starter tier.

## Classic Incursion formations (1,000 pts, all 23 factions + 5 Chapters)

Twenty-seven formations at the Incursion limit: one per standard faction plus
Ultramarines, Blood Angels, Dark Angels, Space Wolves and Black Templars
Space Marine Chapter forces (canonical detachment and Chapter context are
applied automatically when a formation is picked).

| Faction | Formation | Live total |
|---|---|---:|
| Space Marines (Ultramarines) | Ultramarines 2nd Company Strike Force | 985 |
| Space Marines (Blood Angels) | Sons of Sanguinius Spearhead | 985 |
| Space Marines (Dark Angels) | Deathwing & Ravenwing Hunt | 950 |
| Space Marines (Space Wolves) | Great Company Wolfpack | 975 |
| Space Marines (Black Templars) | Eternal Crusade Force | 985 |
| Necrons | Sautekh Dynasty Phalanx | 985 |
| Orks | Goff Waaagh! Horde | 980 |
| Tyranids | Hive Fleet Leviathan Tendril | 955 |
| Astra Militarum | Cadian Armoured Battle Group | 965 |
| Chaos Space Marines | Black Legion Despoilers | 975 |
| Aeldari | Craftworld Ulthwé Warhost | 995 |
| T'au Empire | Vior'la Mont'ka Cadre | 920 |
| Death Guard | Vectorium Plague Company | 980 |
| Thousand Sons | Cult of Magic Thrallband | 980 |
| World Eaters | Butcherhorde Berzerkers | 950 |
| Emperor's Children | Thrill-Seekers Host | 950 |
| Chaos Daemons | Legion of the Warp | 1,000 |
| Adepta Sororitas | Order of Our Martyred Lady | 985 |
| Adeptus Mechanicus | Mars Skitarii Maniple | 950 |
| Adeptus Custodes | Shield Host of the Golden Throne | 980 |
| Grey Knights | Brotherhood Strike Force | 975 |
| Imperial Knights | Questoris Noble Lance | 935 |
| Chaos Knights | Iconoclast Dread Lance | 910 |
| Drukhari | Kabal of the Black Heart Raid | 980 |
| Leagues of Votann | Greater Thurian Oathband | 975 |
| Genestealer Cults | Cult of the Four-Armed Emperor | 940 |
| Imperial Agents | Ordo Inquisitorial Task Force | 995 |

Live totals are computed from the catalog at runtime and can exceed the base
datasheet sum where a faction pays default-equipment points (for example the
Astra Militarum and Drukhari totals above). The Black Templars formation keeps
the iconic Crusader Squads; legality carries the documented informational
warning that Wahapedia runtime points differ from GW MFM v1.0 for that unit.

## Strike Force formations (2,000 pts, 4 DP & allied contracts)

Ten 2,000-point formations exercise the Strike Force tier: up to 4 DP across multiple detachments, catalog-admitted allied contracts, and up to 24 squads. All selected detachments on a Strike Force roster execute simultaneously at runtime across `DetachmentState`, Space Marines (`CombatDoctrines` + `DetachmentStratagems`), all 22 non-Marine `*_rules.gd` modules, `EffectDescriptorEngine`, `FactionInteractiveActions`, and `MatchSave` round-trips. Unmodeled allied army rules (e.g., `Freeblades` excluding `Code Chivalric` / `Dreadblades` excluding `Harbingers of Dread`) and tournament legality certification remain explicitly bounded.

| Formation | Faction | Detachments (DP) | Allies | Live total |
|---|---|---|---:|---:|
| Blade of Ultramar & Freeblade Strike Force | Space Marines (Ultramarines) | Blade of Ultramar (3) + Ironstorm Spearhead (1) | Freeblade: Imperial Knights | 1970 |
| Dark Angels Tri-Wing Strike Force | Space Marines (Dark Angels) | Wrath of the Rock (2) + Inner Circle Task Force (1) + Darkflight Pursuit (1) | none | 1955 |
| Combined Regiment & Assigned Agents Strike Force | Astra Militarum | Combined Arms (2) | Assigned Agents: Imperial Agents (2/2/1 slots) | 1990 |
| Black Legion Daemonic Pact Strike Force | Chaos Space Marines | Veterans of the Long War (2) | Daemonic Pact: Chaos Daemons (<=500 pts) | 1975 |
| Plague Company & Dreadblade Strike Force | Death Guard | Virulent Vectorium (3) | Dreadblade: Chaos Knights | 1990 |
| Brood Brothers Auxilia Strike Force | Genestealer Cults | Brood Brother Auxilia (2) | Brood Brothers Auxilia: Astra Militarum (<=500 pts) | 1980 |
| Szarekhan Phalanx Strike Force | Necrons | Awakened Dynasty (3) + Hand of the Dynasty (1) | none | 1960 |
| Great Waaagh! Strike Force | Orks | War Horde (3) + Green Tide (1) | none | 2000 |
| Leviathan Swarm Strike Force | Tyranids | Invasion Fleet (3) + Talons of the Norn Queen (1) | none | 2000 |
| Ulthwe Warhost Strike Force | Aeldari | Warhost (2) + Spirit Conclave (2) | none | 1940 |

The five **Iconic Strike Force Battles** pair those formations on official Wave 2/3 boards with the CA 2026-27 mission (`battlefield-dominance` + fixed `engage-assassination`):

| Battle | Player 1 vs Player 2 | Official board |
|---|---|---|
| Crusade Indomitus | Ultramarines + Freeblade vs Szarekhan Phalanx | `ca-2026-27-take-and-hold-mirror-a-v2` |
| The Fall of Cadia | Astra Militarum + Assigned Agents vs Black Legion + Daemonic Pact | `ca-2026-27-purge-the-foe-mirror-a-v2` |
| Plague Wars Strike Force | Dark Angels Tri-Wing vs Death Guard + Dreadblade | `ca-2026-27-priority-assets-vs-take-and-hold-c-v2` |
| Octarius War | Great Waaagh! vs Leviathan Swarm | `ca-2026-27-purge-the-foe-mirror-b-v2` |
| Webway Insurrection | Ulthwe Warhost vs Brood Brothers | `ca-2026-27-priority-assets-vs-reconnaissance-c-v2` |

The Classic Battles & Formations dialog adds a `Strike Force` tier pill, a `Strike Force · 2000 pts` badge, multi-detachment DP totals (`4/4 DP`), a simultaneous-runtime badge on Strike Force cards, and allied-contract tags on both battle player cards and formation details. Loading a Strike Force battle into New Match setup syncs lists, full multi-detachment lists/primary detachments/Chapters, the board picker and every match toggle; `PreparedTraining.force_disposition_error()` and `ChapterApproved.available_force_dispositions()` take the union of Force Dispositions across all selected detachments.

### Full curated-battle AI soak

Run every curated battle (5 Skirmish + 8 Classic Incursion + 5 Strike Force = 18 battles) to full five-round completion under deterministic bot-vs-bot AI with oracle and determinism checks:

```powershell
python tools/run_rules_soak.py --godot C:\Godot\4.7.2\Godot_v4.7.2-stable_win64_console.exe --classic-battles --workers 4 --determinism-every 3 --max-steps 2500 --max-match-seconds 180
```

Optional filters: `--tier all|skirmish|classic|strike_force`, `--battle <battle-id>` (repeatable or comma-separated), `--swap-sides`, `--mode heuristic|chaos|mixed`. Each job records `battle_id`, `tier`, `terrain_layout`, round, steps, winner, violations, determinism outcome and seconds; the orchestrator exits non-zero on any setup error, stall, timeout, invariant violation or determinism divergence.

Verified Wave 2 soak (`2026-12-17`, after the bounded `Terrain._visibility_cache_by_rules` eviction fix): **18 / 18 PASS** in `.tools/soak-reports/20261217T010022193938Z/summary.json` (`269.46s`, `--workers 4 --determinism-every 3 --max-steps 2500 --max-match-seconds 180`; 5 Skirmish + 8 Classic Incursion + 5 Strike Force battles completed to Round 5 with `0` oracle violations and `18/18` determinism branch/roundtrip passes).

## Curated battles (18 total)

Five **New-Player Skirmish Battles** (Pariah Nexus, Hive World Ambush,
Green Tide Raid, Black Crusade Vanguard, Damocles Frontier Clash) launch on the
dense 43×43" **`skirmish-incursion-dense-v2`** board (eight terrain areas,
Dense/Light walls and corridors) with the streamlined five-round prepared
mission — no Chapter Approved deck complexity, so a first game stays fast.

Eight **Classic Incursion Battles** (Indomitus, Macragge, Armageddon, Cadia,
the Plague Wars, Fenris, Baal and the Webway) pair with an official 16-piece
60×44" `-v2` Event Companion board and its exact `CA7_*.png` deployment map:
Indomitus/Tipping Point, Macragge/Hammer and Anvil, Armageddon/Dawn of War,
Cadia/Dawn of War, Plague Wars/Crucible of Battle, Fenris/Search and Destroy,
Baal/Sweeping Engagement, and Webway/Tipping Point. They enable the Chapter
Approved 2026-27 mission (Battlefield Dominance primary, Engage on All Fronts
+ Assassination fixed secondary pair, terrain objectives bound to the board's
Terrain Areas) with every current-catalog faction admitted while the legacy
`checked_rosters` MFM 1.6 snapshot remains restricted exactly as before.

All battles launch directly into deployment — Solo vs AI, hot-seat, or loaded
into the New Match/LAN setup with detachments, Marine Chapters, current unit
abilities, Combat Doctrines/Reanimation where relevant, Core Stratagems, all
Command Re-roll options and manual allocation applied. **Swap sides** exchanges
Player 1 and Player 2 and swaps the corresponding board-side detachment and
Chapter context. The dialog shows each side's roster in a two-column summary
with Faction, Detachment, Chapter (when relevant), live points and pre-bound
Warlord/Leader information. The launch path stays fail-closed: the dialog
re-runs matched-play `ArmyLegality` for both sides before enabling Launch.

## Cloning into the Army Builder

**Armies → From Formation…** opens the formations tab (pre-filtered to the
draft faction). *Clone to Army Builder* loads the formation as an editable,
unsaved draft with preset stamps stripped; customize and save it to your local
profile like any other list. *Assign to Player 1/2* (from the menu or lobby)
instead places the built-in list directly into the New Match picker with its
canonical detachment/Chapter synced.

## Data schema

`data/edition_11/classic_formations.json` (`schema_version: 1`,
`catalog_id: classic-formations-11e-v1`) holds `formations[]` (id, tier (`starter` / `classic` / `strike_force`),
faction, name, primary `detachment_id`, optional `detachments` / `detachment_ids`
multi-detachment list within the 4 DP Strike Force budget, optional `allow_allies`
and `ally_contracts` declarations, chapter, category/points limit, `warlord_slug`,
briefing/focus, unit entries as `{slug, faction?, models, copies}` against the
capability specs — entry-level `faction` resolves allied datasheets through the
local runtime catalog — and verified `leader_attachments`) and `battles[]` (two
formation ids of the matching tier, `terrain_layout`, plus for classic and Strike
Force battles `deployment_map_id`, `primary_mission` and `secondary_pair`).
`scripts/edition_11/classic_formations.gd` is a pure RefCounted module: it
resolves every entry through `ArmyCapabilities`, applies catalog default
equipment/composition choices, pre-binds only LeaderCatalog/Support-confirmed
attachments, converts saved Warlord/Leader declarations through
`TrainingRoster` stable references for `PreparedTraining`, validates the
declared board/deployment pair against the official board catalog, and
re-checks matched-play `ArmyLegality` before returning a launch configuration.
Point values are never hardcoded in the catalog.

## Known boundaries

- **Solo AI deployment:** the heuristic bot uses a validated coherent-grid
  fallback when preview positions overlap terrain or merged Leaders. All 18
  curated battles (5 Skirmish, 8 Classic Incursion, 5 Strike Force) complete
  five-round headless bot-vs-bot matches cleanly in the Wave 2
  `--classic-battles` soak (`.tools/soak-reports/20261217T010022193938Z`,
  18/18 PASS, 0 violations, 18/18 determinism pass); very dense or unusual
  custom-zone shapes and arbitrary user lists can still require manual placement,
  and deterministic AI soak does not replace human playtesting or official
  certification.
- **Non-Marine detachments in `PreparedTraining`** are a single global option
  per faction; curated battles pair different factions, so this never affects
  a built-in battle. Two same-faction armies with different detachments still
  share the lobby detachment picker (Space Marines remain per-player).
- Formations use catalog default equipment/loadouts. Changing equipment in a
  clone can change the live total; re-check legality in the Army Builder
  before a matched-play game.
