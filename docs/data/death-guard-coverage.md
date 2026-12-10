# Death Guard Coverage (11th Edition App)

## Verified Snapshot Provenance

- **Faction**: Death Guard (`DG`, Source Book `000000014` — `Death Guard`, `App`, version `1.2` / errata `26.08.2026 0:00:00`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `4119cff126c3d93eba5f8a31f23ed70d8f3251fd710067f39c26a21881233918`
- **Scoped Catalog JSON SHA-256**: `8fa23f1967ea8305586aa045ba0b9ba6c428ca587d99171267009f8ca99b6c67`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 173 | `0f987b3d8001ac531a8d9e2c39713276c33c5c6d45cc888baa863969e0bded17` |
| `Source.csv` | 293 | `d763b0bf5927853dc8a728a8fc61249c1a615a7045f8130f86caa54fb2ee60ca` |
| `Datasheets.csv` | 24293 | `63357476947a0ef409b415b612dc8ebd313e511a69c06e56533a3b602a5825ec` |
| `Datasheets_abilities.csv` | 22550 | `24009217332f10f1b2765e32712f65e15b60e48ce7dcaf58907c59b44ebc444c` |
| `Datasheets_keywords.csv` | 8350 | `563c0d8f2c0b27bf07e8983048553c34f1afe1abfac902b7a177e3b36fac1f8f` |
| `Datasheets_models.csv` | 2312 | `90a747ac4b89b8294ac1c5d77e6dbde2f289b608e926b261d9a9166e849a0655` |
| `Datasheets_options.csv` | 7424 | `25d201bd70c3982c083906504170df3eac686bd2bf782ceba37fe4a96b10bdcb` |
| `Datasheets_wargear.csv` | 12240 | `0dc017ab336e99e9ea2f12eeeea10a2346ebe0cf55bb0dd562fd75581800cee4` |
| `Datasheets_unit_composition.csv` | 1686 | `d3d54bdb2ae8c0a9e2a16c5cd6107e6c90b644b3e46c4f089a0d58f393f400e7` |
| `Datasheets_models_cost.csv` | 3466 | `ecbfc08485294723943311472095451c3aea8bb5dbc65159f54fcc390e283c10` |
| `Datasheets_stratagems.csv` | 28956 | `c81ba1b107215e49e8cded7c89d4d051f533aab1e43541aab84089fbc2b73fbe` |
| `Datasheets_enhancements.csv` | 5133 | `91da768eec46909a1cb0c7366a0a1b608a5cd1218c4b4a1a45afd4a3b193ade0` |
| `Datasheets_detachment_abilities.csv` | 5650 | `5a401d057749064575d00ac2cd1b1cd043087ab3a1bdcdc57e427c89f00866f4` |
| `Datasheets_leader.csv` | 511 | `3cd0ab208f6c286987c8552b1383a499cf66f174772e8d7f6f97e4e05856447a` |
| `Stratagems.csv` | 90143 | `330452e96f4e943eb1124f90364f0a27e42856f7621b70c569c65987045de5dc` |
| `Abilities.csv` | 15855 | `9d22117b22b39ef449d1b9646b28bb0c5a05b45626fb3f1de33d1ac69f46762a` |
| `Enhancements.csv` | 16320 | `1fa3415bf64044b02c0b2661c21ad3a5434afa75224d036334eeffc4ccdc09ef` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 27180 | `ab35e4c2f74a9673fbbb4e46fa514d7b609ef80ed674aaa8d84130bbdebcd708` |
| `Detachments.csv` | 14757 | `4ce5a02b41bed4ec346817b9fa2c3e4b7c25b5b8a74f541123202c68acb910bd` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`36 / 36` Self-Faction Standard Datasheets)

All `36` `DG` standard Death Guard datasheets from book `000000014` (`0` scoped structural findings) are admitted into the consolidated runtime catalog ([current_reference_death_guard_profiles.gd](../../scripts/edition_11/current_reference_death_guard_profiles.gd)), with `14` option-bearing saved-equipment schemas ([death_guard_saved_equipment.gd](../../scripts/edition_11/death_guard_saved_equipment.gd)) and `22` option-free fixed-loadout datasheets.

| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification |
| --- | --- | --- | --- | --- |
| `biologus-putrifier` | `000001368` | 40mm | 1: 60 | `fixed_equipment_no_options` |
| `blightlord-terminators` | `000001372` | 40mm | 3: 115; 5: 185; 10: 370 | 3rd+: 3: 145; 5: 215; 10: 400 | `saved_equipment_options_reviewed` |
| `daemon-prince-of-nurgle` | `000001052` | 60mm | 1: 185 | `fixed_equipment_no_options` |
| `daemon-prince-of-nurgle-with-wings` | `000002749` | 60mm | 1: 160 | `fixed_equipment_no_options` |
| `death-guard-beasts-of-nurgle` | `000004115` | 60mm | 1: 70; 2: 140 | `fixed_equipment_no_options` |
| `death-guard-chaos-land-raider` | `000001049` | Use model | 1: 220 | 3rd+: 1: 240 | `saved_equipment_options_reviewed` |
| `death-guard-chaos-predator-annihilator` | `000001050` | Use model | 1: 130 | 3rd+: 1: 140 | `saved_equipment_options_reviewed` |
| `death-guard-chaos-predator-destructor` | `000002461` | Use model | 1: 140 | 3rd+: 1: 150 | `saved_equipment_options_reviewed` |
| `death-guard-chaos-rhino` | `000001047` | Use model | 1: 75 | 4th+: 1: 85 | `saved_equipment_options_reviewed` |
| `death-guard-chaos-spawn` | `000001048` | 50mm | 2: 80 | `fixed_equipment_no_options` |
| `death-guard-defiler` | `000004209` | 160mm | 1: 300 | 2nd+: 1: 350 (+15 hades-lascannon, +15 heavy-reaper-autocannon) | `saved_equipment_options_reviewed` |
| `death-guard-great-unclean-one` | `000004112` | 130mm | 1: 265 | 3rd+: 1: 280 | `saved_equipment_options_reviewed` |
| `death-guard-helbrute` | `000001046` | 60mm | 1: 105 | `saved_equipment_options_reviewed` |
| `death-guard-nurglings` | `000004116` | 40mm | 3: 45; 6: 90 | `fixed_equipment_no_options` |
| `death-guard-plague-drones` | `000004114` | 60mm flying base | 3: 110; 6: 220 | `saved_equipment_options_reviewed` |
| `death-guard-plaguebearers` | `000004113` | 32mm | 10: 115 | `saved_equipment_options_reviewed` |
| `death-guard-rotigus` | `000004111` | 130mm | 1: 280 | `fixed_equipment_no_options` |
| `deathshroud-terminators` | `000001371` | 40mm | 3: 150; 6: 305 | 3rd+: 3: 160; 6: 315 | `saved_equipment_options_reviewed` |
| `foetid-bloat-drone` | `000001057` | 60mm | 1: 100 | 3rd+: 1: 110 | `saved_equipment_options_reviewed` |
| `foetid-bloat-drone-with-heavy-blight-launcher` | `000004110` | 60mm | 1: 125 | 3rd+: 1: 135 | `fixed_equipment_no_options` |
| `foul-blightspawn` | `000001367` | 40mm | 1: 60 | `fixed_equipment_no_options` |
| `icon-bearer` | `000002750` | 32mm | 1: 45 | `fixed_equipment_no_options` |
| `lord-of-contagion` | `000001054` | 40mm | 1: 110 | `fixed_equipment_no_options` |
| `lord-of-poxes` | `000004109` | 40mm | 1: 65 | `fixed_equipment_no_options` |
| `lord-of-virulence` | `000002460` | 50mm | 1: 90 | `fixed_equipment_no_options` |
| `malignant-plaguecaster` | `000001055` | 32mm | 1: 60 | `fixed_equipment_no_options` |
| `miasmic-malignifier` | `000002462` | Use model | 1: 105 | `fixed_equipment_no_options` |
| `mortarion` | `000001377` | 100mm | 1: 375 | `fixed_equipment_no_options` |
| `myphitic-blight-hauler` | `000001374` | 80mm | 1: 95; 2: 190 | `fixed_equipment_no_options` |
| `noxious-blightbringer` | `000001058` | 40mm | 1: 50 | `fixed_equipment_no_options` |
| `plague-marines` | `000001044` | 32mm | 5: 90; 7: 125; 10: 175 | `saved_equipment_options_reviewed` |
| `plague-surgeon` | `000001369` | 40mm | 1: 50 | `fixed_equipment_no_options` |
| `plagueburst-crawler` | `000001376` | Use model | 1: 170 | 3rd+: 1: 200 | `saved_equipment_options_reviewed` |
| `poxwalkers` | `000001056` | 25mm | 10: 65; 20: 130 | `fixed_equipment_no_options` |
| `tallyman` | `000001370` | 40mm | 1: 60 | `fixed_equipment_no_options` |
| `typhus` | `000001053` | 50mm | 1: 90 | `fixed_equipment_no_options` |

## Datasheet Unit-Ability Runtime (`36 / 36` sheets)

[death_guard_unit_abilities.gd](../../scripts/edition_11/death_guard_unit_abilities.gd) implements the non-core datasheet layer for every Death Guard sheet. Combat, movement, cover, leadership, FNP and CP hooks are delegated through [death_guard_rules.gd](../../scripts/edition_11/death_guard_rules.gd); timing-specific abilities (Lethal Ichor, Metalophagic Infection, Eater Plague, Host of Plagues, Spore-laced Shock Waves, Sevenfold Chant, Unholy Resilience, Mortarion's Primarch abilities and the transport/deployment predicates) are explicit dice-injected or eligibility helpers. The Afflicted check is duplicated locally so the rules module can preload the abilities layer without a preload cycle.

All 67 ability keys are registered in `capability_registry.json` with the `20261031T053336Z` source provenance; [test_death_guard_datasheet_abilities.gd](../../tests/test_death_guard_datasheet_abilities.gd) covers representative positive/negative cases.

## Secondary Detachment Runtime (`9 / 9` non-Boarding-Actions detachments)

[death_guard_rules.gd](../../scripts/edition_11/death_guard_rules.gd) now marks all nine detachments supported and implements their rules, Enhancements and Stratagems:

- **Virulent Vectorium** — `Worldblight`.
- **Flyblown Host** — `Verminous Haze`.
- **Mortarion's Hammer** — `Miasmic Bombardment` (1/2/3 distant enemy units become Afflicted by battle size), 4 Enhancements and 6 Stratagems.
- **Champions of Contagion** — `Manifold Maladies` (change the chosen Plague each battle round), 4 Enhancements and 6 Stratagems.
- **Tallyband Summoners** — `Reverberant Rancidity` (Plague Legions near Death Guard gain Nurgle's Gift; Death Guard near Plague Legions gain +3" Contagion Range; 500/1000/1500 ally caps), 4 Enhancements and 6 Stratagems.
- **Shamblerot Vectorium** — `Numberless Horde` (add 10-model Poxwalkers in rounds 2–3/2–4/2–5 by battle size; Poxwalkers gain Battleline), 4 Enhancements and 6 Stratagems.
- **Death Lord's Chosen** — `Deadly Vectors` (2D6 per Afflicted enemy, −1 below half, 6 or less suffers D3 mortal wounds), 4 Enhancements and 6 Stratagems.
- **Contagion Engines** — `Warped and Rusted Animus` (Bloat-drones/Helbrutes/Blight-haulers gain Contagion Engine; their ranged attacks gain Assault), 2 Enhancements and 3 Stratagems.
- **Paragons of Putrescence** — `Hypervirulent Strains` (Death Guard Characters gain +3" Contagion Range up to 12"), 2 Enhancements and 3 Stratagems.

[test_death_guard_secondary_detachments.gd](../../tests/test_death_guard_secondary_detachments.gd) covers the new rules and enhancement target restrictions; `test_death_guard.gd` and `test_m9_all_factions_secondary_detachments.gd` remain green.

## Rules & Verification Scope

- **Army & Detachment Support**: [death_guard_rules.gd](../../scripts/edition_11/death_guard_rules.gd) records all `9` non-Boarding Actions detachments in [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd) and implements all nine detachments, their Enhancements and Stratagems, faction rules, intra-slice leader bindings in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd), and data-free `PreparedTraining` materialization verified by [test_death_guard.gd](../../tests/test_death_guard.gd).
- **Exclusions & Known Limitations**: `external_identity_only_datasheet_ids` (`3`) stay excluded from selectable profiles, non-circular `Use model` / oval bases use exact/curated footprints in `data/edition_11/base_footprint_overrides.json`, and separate-machine LAN validation remains deferred. Plague Legions ally-point enforcement is exposed as a helper for the construction flow; it is not yet a hard muster gate.
