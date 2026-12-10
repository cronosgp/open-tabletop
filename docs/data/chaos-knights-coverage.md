# Chaos Knights Coverage (11th Edition App v1.2)

## Verified Snapshot Provenance

- **Faction**: Chaos Knights (`QT`, Source Book `000000070` — `Chaos Knights`, `App v1.2`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `5723b9486fb7252183d9eddce1f1a01c09acf98a6357d29fcb7ce418e491cef2`
- **Scoped Catalog JSON SHA-256**: `e61d4472d0b378f5621db43e747ae69207d638c9c052b0e61760af4cfbc877fb`
- **Runtime Profile Digest**: `0d8fe4a2182f5c11f7e5b5f02f5e1cec1bc1ab8643110333af8ae20127166e9b`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 91 | `fd25f1a1f8a7a1e0e99c9214d9dd599eb7117166d84f40bc7089167410cbb5c2` |
| `Source.csv` | 216 | `60d6aef9110bfbe2b94f0ae83fba4ff0dd21e7c26dbaebababa0c8ebc1f1099` |
| `Datasheets.csv` | 8381 | `4fc4d7a03919937bcb629e7631951c0082134d69ce00653a299507dd860bf9a8` |
| `Datasheets_abilities.csv` | 5071 | `e776930d98f3354f6f77e4ee98e0b99ef62b5436378493fb8b2eed0416a907e8` |
| `Datasheets_keywords.csv` | 2425 | `62b28f331c4d3438014f87bdc3bd0795256e4e9eb5032954bad5341610b4d68` |
| `Datasheets_models.csv` | 1126 | `edf92db8d5ce37241164d5b2f27fd870b9d363dd815249df0e42ef525ee8818f` |
| `Datasheets_options.csv` | 2050 | `b8813a0f81efaa1a9f7f643d979c0a9a77447bbd39f3f9a30f86d767e65a6675` |
| `Datasheets_wargear.csv` | 5048 | `918dc79ce6df3d2a99790ad7c2370f232ba2245cabf801c7efdaed1cffad96f7` |
| `Datasheets_unit_composition.csv` | 396 | `15ef6a069fd710bbe79c843f00eba17f926911906c97d2fc63ed4893a776d305` |
| `Datasheets_models_cost.csv` | 1217 | `249f16f0e23916bc3a02ce1de0513a6e7595f0722230340e9994f7f1b883103e` |
| `Datasheets_stratagems.csv` | 10256 | `407e87488c09220d5c98e93f32d1db3e759087e060f9ceae449cb3a452eeb378` |
| `Datasheets_enhancements.csv` | 3508 | `450b6f528b7c2c4ae6eb8f97564c11986333228da8ba9dc25b7df6db3a3cb00b` |
| `Datasheets_detachment_abilities.csv` | 1140 | `6bbd3b7fb50dee8d88249c084f27a314c93cbf5a99daa7d4311f5807e3941f6c` |
| `Datasheets_leader.csv` | 27 | `7a547c829682f010c1d3bdda8eed1789ac4d3079c62fd7ad9e6703235fe1b824` |
| `Stratagems.csv` | 33838 | `7ee19daa213a0ac15543bf333fdb8ffb850002b1d6a27e82e2e0d28e4c935f92` |
| `Abilities.csv` | 9145 | `a201fdf57e0e1ff655be320fd5620c0b4ca879ce05fa8cd1c209299ee6e8a30b` |
| `Enhancements.csv` | 13356 | `ad7f2f0358f5fd4e891761412d5f3606572d6a3e1af59984cda3f7bac90025` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 6150 | `4014d6678ffaef4ccd8273e5a5d96f2c3138b3b6fe5245a13f898444eed9580f` |
| `Detachments.csv` | 6029 | `a7922f18fb85423559a081ae7200d50a5b5d708b03819d8bfc706fb06d2033f2` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`11 / 11` Datasheets)

All `11` App v1.2 Chaos Knights datasheets from book `000000070` are admitted into the consolidated runtime catalog (`301` total admitted units across all factions), with `8` saved-equipment schemas (`chaos_knights_saved_equipment.gd`) and `3` fixed-loadout datasheets (`knight-abominant`, `knight-rampager`, `knight-ruinator`):

| Datasheet | ID | Base | Points (1st / 2nd+ / 3rd+) | Option Classification | Saved Equipment Fields |
| --- | --- | --- | --- | --- | --- |
| `knight-abominant` | `000002567` | 170x109mm | 350 / 380 / 410 | `fixed_equipment_no_options` | — |
| `knight-desecrator` | `000001660` | 170x109mm | 360 / 390 / 420 | `saved_equipment_options_reviewed` | `ck_desecrator_melee` |
| `knight-despoiler` | `000001658` | 170x109mm | 360 / 390 / 420 (+wargear: +25 gatling, +10 battle cannon) | `saved_equipment_options_reviewed` | `ck_despoiler_carapace`, `ck_despoiler_left_arm`, `ck_despoiler_pintle`, `ck_despoiler_right_arm` |
| `knight-rampager` | `000001661` | 170x109mm | 360 / 390 / 420 | `fixed_equipment_no_options` | — |
| `knight-ruinator` | `000004134` | 170x109mm | 350 / 380 / 410 | `fixed_equipment_no_options` | — |
| `knight-tyrant` | `000001659` | 170x109mm | 400 / 430 / 460 | `saved_equipment_options_reviewed` | `ck_tyrant_carapace`, `ck_tyrant_primary` |
| `war-dog-brigand` | `000002565` | 100mm | 140 / 150 / 160 | `saved_equipment_options_reviewed` | `ck_brigand_pintle` |
| `war-dog-executioner` | `000002562` | 100mm | 130 / 140 / 150 | `saved_equipment_options_reviewed` | `ck_executioner_pintle` |
| `war-dog-huntsman` | `000002566` | 100mm | 140 / 150 / 160 | `saved_equipment_options_reviewed` | `ck_huntsman_pintle` |
| `war-dog-karnivore` | `000002564` | 100mm | 150 / 160 / 170 | `saved_equipment_options_reviewed` | `ck_karnivore_pintle` |
| `war-dog-stalker` | `000002563` | 100mm | 140 / 150 / 160 | `saved_equipment_options_reviewed` | `ck_stalker_melee`, `ck_stalker_pintle`, `ck_stalker_ranged` |

## Detachment coverage

All `8 / 8` standard (non-Boarding-Actions) Chaos Knights detachments are implemented. `Traitoris Lance` (`000000806`) and `Lords of Dread` (`000001076`) keep their existing modules; [chaos_knights_secondary_detachments.gd](../../scripts/edition_11/chaos_knights_secondary_detachments.gd) adds `Iconoclast Fiefdom` (`000000989`), `Infernal Lance` (`000001075`), `Houndpack Lance` (`000001077`), `Helhunt Lance` (`000001144`), `Bastions of Tyranny` (`000001173`) and `Hunting Warpack` (`000001174`), for `28` Enhancements and `39` Stratagems across the faction. The faction slice contains no Boarding Actions detachments.

The local `Detachment_abilities.csv` omits the `Iconoclast Fiefdom` row and `Stratagems.csv` omits `DARK SACRIFICE`, `COURSING THRALLS` and `VOX-HOWL`. These were resolved against the live Wahapedia 11e Chaos Knights page (`App 11 v2.8.1`, October 2026) on 9 December 2026: `Iconoclast Fiefdom` uses `Wretched Thralls` (DAMNED allies up to 500 points and friendly DAMNED Leadership re-rolls) and has three Stratagems; `Houndpack Lance` has six Stratagems including `VOX-HOWL`. The local slice remains authoritative for every other row. `Houndpack Lance` grants `WAR DOG` `BATTLELINE` and lets three War Dog units gain `CHARACTER`; `Infernal Lance` models the Command-phase Malefic Surge; `Helhunt Lance` models Masters of the Pack; `Bastions of Tyranny` grants `KNIGHT TYRANT` +1 Hit against Battle-shocked targets; and `Hunting Warpack` carries the `war-dogs` exclusivity tag. Non-Character and upgrade Enhancements (`War Dog`, `KNIGHT TYRANT`, `HUNTSMAN`, `EXECUTIONER`, `KNIGHT ABOMINANT`, `TITANIC`) are enforced per datasheet. Verified locally by [test_chaos_knights_secondary_detachments.gd](../../tests/test_chaos_knights_secondary_detachments.gd); full roster legality and separate-machine LAN validation remain separate gates.

## Rules & Verification Scope

- **Army & Detachment Support**: `Harbingers of Dread` (`000008512`, escalating Dread aura/Leadership/Battle-shock modifiers), `Traitoris Lance` (`000000806`, `2 DP`, `Purge the Foe` disposition), all `4` Traitoris Enhancements (`nightmares-master`, `tyrants-shadow`, `malevolent-heraldry`, `veil-of-medrengard`), and `6` Traitoris Stratagems, plus the remaining `7` standard detachments, `24` more Enhancements and `33` more Stratagems in [chaos_knights_secondary_detachments.gd](../../scripts/edition_11/chaos_knights_secondary_detachments.gd), with Charge re-roll window and core ability hooks (`anti-titanic`, Rapid Fire `D6+3`, Rampager `Bloodlust`, Huntsman `Daemonic Hunger`, etc.) covered by local unit tests ([test_chaos_knights.gd](../../tests/test_chaos_knights.gd) and [test_chaos_knights_secondary_detachments.gd](../../tests/test_chaos_knights_secondary_detachments.gd)).
- **Known Limitations**: Separate-machine multiplayer validation and full match-legality certification remain open. Stratagem and Malefic Surge effects are bounded to their phase/turn flows. `ForceOrg.json` local shell contains only bases and unrelated sample assets (no Chaos Knights miniature meshes).

## Datasheet unit abilities (Track A)

All `11` admitted standard Chaos Knights datasheets (`17` Datasheet/Wargear/Primarch ability rows, exposed as `17` unique capability slugs) now have a bounded Track A layer in [chaos_knights_unit_abilities.gd](../../scripts/edition_11/chaos_knights_unit_abilities.gd). Every slug is either wired to a `faction_registry.gd` combat/movement/defence hook or exposed as an explicit stateful helper for the interactive flow that owns its timing; `OWNERSHIP` / `FACTION_RULES_OWNED` records which slugs stay owned by the faction rules module so the same modifier is never applied twice. Effects remain bounded to their phase/turn flows; they do not claim full rules certification or army legality. Verified locally by [test_chaos_knights_datasheet_abilities.gd](../../tests/test_chaos_knights_datasheet_abilities.gd).
