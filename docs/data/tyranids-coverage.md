# Tyranids Coverage (11th Edition Faction Pack)

## Verified Snapshot Provenance

- **Faction**: Tyranids (`TYR`, Source Book `000000020` — `Tyranids`, `Faction Pack`, version `1.3` / errata `14.10.2026 0:00:00`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `ad3398d2f31aa1f5469456b01d942bb5bc1055551dc7ca32c0f60c76ca735d72`
- **Scoped Catalog JSON SHA-256**: `5dfdda25806768e8147a0aeb7811d9b2d05b05cae9d87a0dde0187ad50133290`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 163 | `fb10ca975b528206a508fd237f09543058801d78183f17a043c68d45223895b9` |
| `Source.csv` | 299 | `1ab4b1e0bee65df950ff7d72811e2b3f4c37f173ff96d7c1545cd57272dc0928` |
| `Datasheets.csv` | 31386 | `99daf34681bde399bbbca6fbd78fe380e7b25a5d921702c1874da1481b40e300` |
| `Datasheets_abilities.csv` | 34281 | `2069d3104908193b3fa134fb2873c0174786074f815065ea23449513c7212263` |
| `Datasheets_keywords.csv` | 13710 | `91646545280d738ad1f25d3f2f79264a1ca20a9424dd22e7fc2d3ff8f3061cb4` |
| `Datasheets_models.csv` | 3848 | `63f5c79996a8f739e35eb69b587cbfa1e5ae9e40c98d26c943e6c6d24aea96cf` |
| `Datasheets_options.csv` | 4039 | `1ea956dd891caae22dc17a5fa309ea9ac92e4958774cc23352d990d214a81e24` |
| `Datasheets_wargear.csv` | 11137 | `56a8bc29544b40c93eb33a42c9cf64cd43cbf185751209b1e01edbfb472de1e1` |
| `Datasheets_unit_composition.csv` | 2527 | `f54108110c8af9fcee6eefce3512601c7dcac01d1d0448b20b9cb7a5a3c1b3c1` |
| `Datasheets_models_cost.csv` | 5868 | `c04f213533b78408e7328838220d196e051a36dae4d59a5ce6bb3d2cf3a53890` |
| `Datasheets_stratagems.csv` | 48081 | `3a40529a9641dd7dde6e2e5b236eb3b9b5a2ea83a93ff59135380cc663fe1be0` |
| `Datasheets_enhancements.csv` | 5933 | `e119aa57ca1768538b8e7257f945804226b08b8eb2ef471c1693ea8f1384e6ac` |
| `Datasheets_detachment_abilities.csv` | 6112 | `b462aad27313b7aa5ade0d76bf88ca6db4eea0e777570d9ea37f4189f66afb43` |
| `Datasheets_leader.csv` | 423 | `f48950b81c58651e6ad8ec46ccd451dfb657581a00a3c7b23cec4310cd1da116` |
| `Stratagems.csv` | 58806 | `f422dd47cc86ffa01d5ce7e3b659f83d63306a5696c25b1f0c4fa5899a7a0b09` |
| `Abilities.csv` | 12881 | `c89aeed9f4df12f8388d4f59e3e06f2ac6eec52435d0fe8fca5e7fa5c23ccd3a` |
| `Enhancements.csv` | 20441 | `5fbc9432466294fa5e56ad7d368bd2fec24246d4a80acac55faa939a23d4f1cb` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 13792 | `e1ce64e6603ce08f2f08468d148c3528084a416e7696737d3bb5830ea559e223` |
| `Detachments.csv` | 3925 | `00220e16bbe09741a32d1e6a7cc1f59f5e2003742e6d5ec0007b3b740efe72e8` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`50 / 50` Self-Faction Standard Datasheets)

All `50` `TYR` standard Tyranids datasheets from book `000000020` (`0` scoped structural findings) are admitted into the consolidated runtime catalog ([current_reference_tyranids_profiles.gd](../../scripts/edition_11/current_reference_tyranids_profiles.gd)), with `11` option-bearing saved-equipment schemas ([tyranids_saved_equipment.gd](../../scripts/edition_11/tyranids_saved_equipment.gd)) and `39` option-free fixed-loadout datasheets.

| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification |
| --- | --- | --- | --- | --- |
| `barbgaunts` | `000002686` | 40mm | 5: 50; 10: 100 | `fixed_equipment_no_options` |
| `biovores` | `000000491` | 80mm | 1: 60; 2: 100; 3: 140 | `fixed_equipment_no_options` |
| `broodlord` | `000000463` | 75 x 42mm | 1: 80 | `fixed_equipment_no_options` |
| `carnifexes` | `000000490` | 105 x 70mm | 1: 90; 2: 180 | `saved_equipment_options_reviewed` |
| `deathleaper` | `000000479` | 60mm | 1: 80 | `fixed_equipment_no_options` |
| `exocrine` | `000000495` | 120 x 92mm | 1: 135 | 3rd+: 1: 145 | `fixed_equipment_no_options` |
| `gargoyles` | `000000484` | 32mm flying base | 10: 75; 20: 150 | `fixed_equipment_no_options` |
| `genestealers` | `000000467` | 32mm | 5: 75; 10: 140 | 3rd+: 5: 85; 10: 150 | `fixed_equipment_no_options` |
| `harpy` | `000000485` | 120 x 92mm flying base | 1: 185 | `saved_equipment_options_reviewed` |
| `haruspex` | `000000478` | 120 x 92mm | 1: 125 | 3rd+: 1: 135 | `fixed_equipment_no_options` |
| `hive-crone` | `000000486` | 120 x 92mm flying base | 1: 170 | `fixed_equipment_no_options` |
| `hive-guard` | `000000472` | 50mm | 3: 80; 6: 160 | 3rd+: 3: 90; 6: 170 | `saved_equipment_options_reviewed` |
| `hive-tyrant` | `000000460` | 60mm | 1: 195 | `saved_equipment_options_reviewed` |
| `hormagaunts` | `000000469` | 28.5mm | 10: 70; 20: 120 | `fixed_equipment_no_options` |
| `hyperadapted-raveners` | `000004117` | 40mm | 5: 165 | 3rd+: 5: 175 | `fixed_equipment_no_options` |
| `lictor` | `000000473` | 50mm | 1: 60 | `fixed_equipment_no_options` |
| `maleceptor` | `000000474` | 120 x 92mm | 1: 180 | 3rd+: 1: 190 | `fixed_equipment_no_options` |
| `mawloc` | `000000494` | 120 x 92mm | 1: 130 | `fixed_equipment_no_options` |
| `mucolid-spores` | `000000487` | 40mm | 1: 30; 2: 60 | `fixed_equipment_no_options` |
| `neurogaunts` | `000002687` | 25mm | 11: 45; 21: 90; 22: 90 | `fixed_equipment_no_options` |
| `neurolictor` | `000002753` | 50mm | 1: 80 | 3rd+: 1: 90 | `fixed_equipment_no_options` |
| `neurotyrant` | `000002688` | 50mm | 1: 120 | `fixed_equipment_no_options` |
| `norn-assimilator` | `000002752` | 100mm | 1: 250 | 2nd+: 1: 270 | `fixed_equipment_no_options` |
| `norn-emissary` | `000002751` | 100mm | 1: 250 | 2nd+: 1: 270 | `fixed_equipment_no_options` |
| `old-one-eye` | `000000462` | 105 x 70mm | 1: 130 | `fixed_equipment_no_options` |
| `parasite-of-mortrex` | `000002529` | 40mm | 1: 65 | `fixed_equipment_no_options` |
| `psychophage` | `000002689` | 120 x 92mm | 1: 110 | `fixed_equipment_no_options` |
| `pyrovores` | `000000477` | 80mm | 1: 40; 2: 70; 3: 100 | 3rd+: 1: 50; 2: 80; 3: 110 | `fixed_equipment_no_options` |
| `raveners` | `000000482` | 40mm | 5: 125 | 3rd+: 5: 135 | `fixed_equipment_no_options` |
| `ripper-swarms` | `000000470` | 40mm | 1: 30; 2: 40; 3: 50 | `saved_equipment_options_reviewed` |
| `screamer-killer` | `000002690` | 90mm | 1: 125 | 3rd+: 1: 135 | `fixed_equipment_no_options` |
| `spore-mines` | `000000488` | 25mm | 3: 55; 6: 110 | `fixed_equipment_no_options` |
| `sporocyst` | `000000498` | Use model | 1: 145 | `fixed_equipment_no_options` |
| `termagants` | `000000468` | 28.5mm | 10: 55; 20: 110 | `saved_equipment_options_reviewed` |
| `tervigon` | `000000465` | 120 x 92mm | 1: 150 | `saved_equipment_options_reviewed` |
| `the-red-terror` | `000004225` | 100mm | 1: 120 | `fixed_equipment_no_options` |
| `the-swarmlord` | `000000461` | 60mm | 1: 210 | `fixed_equipment_no_options` |
| `toxicrene` | `000000497` | 120 x 92mm | 1: 120 | `fixed_equipment_no_options` |
| `trygon` | `000000493` | 120 x 92mm | 1: 135 | `fixed_equipment_no_options` |
| `tyranid-prime-with-lash-whip` | `000004202` | 50mm | 1: 75 | `fixed_equipment_no_options` |
| `tyranid-warriors-with-melee-bio-weapons` | `000002691` | 50mm | 3: 75; 6: 150 | `fixed_equipment_no_options` |
| `tyranid-warriors-with-ranged-bio-weapons` | `000002692` | 50mm | 3: 60; 6: 120 | `saved_equipment_options_reviewed` |
| `tyrannocyte` | `000000489` | 100mm | 1: 80 | 4th+: 1: 90 | `fixed_equipment_no_options` |
| `tyrannofex` | `000000496` | 120 x 92mm | 1: 170 | 3rd+: 1: 180 (+10 acid-spray, +20 rupture-cannon) | `saved_equipment_options_reviewed` |
| `tyrant-guard` | `000000471` | 50mm | 3: 80; 6: 170 | `saved_equipment_options_reviewed` |
| `venomthropes` | `000000476` | 40mm | 3: 55; 6: 110 | `fixed_equipment_no_options` |
| `von-ryans-leapers` | `000002693` | 40mm | 3: 55; 6: 105 | `fixed_equipment_no_options` |
| `winged-hive-tyrant` | `000002528` | 60mm | 1: 185 | `saved_equipment_options_reviewed` |
| `winged-tyranid-prime` | `000002694` | 50mm | 1: 65 | `fixed_equipment_no_options` |
| `zoanthropes` | `000000475` | 40mm | 3: 90; 6: 190 | `fixed_equipment_no_options` |

## Datasheet Unit-Ability Runtime (`50 / 50` sheets)

[tyranids_unit_abilities.gd](../../scripts/edition_11/tyranids_unit_abilities.gd) implements the non-core datasheet layer for every Tyranid sheet through [tyranids_rules.gd](../../scripts/edition_11/tyranids_rules.gd). Synapse and Shadow in the Warp remain in the faction module; the datasheet layer adds combat, movement, defence and CP hooks plus explicit timing helpers for spawning, reserves, surges, Overwatch thresholds, Toughness/OC overrides and interactive psychic effects. Where the registry has no matching hook (enemy Stratagem cost, multiplier OC, defender Toughness, critical-wound conversion) the exact value is exposed as a helper instead of being approximated.

All 72 ability keys are registered in `capability_registry.json` with the `20261031T053336Z` source provenance; [test_tyranids_datasheet_abilities.gd](../../tests/test_tyranids_datasheet_abilities.gd) covers representative positive/negative cases.

## Secondary Detachment Runtime (`10 / 10` non-Boarding-Actions detachments)

[tyranids_rules.gd](../../scripts/edition_11/tyranids_rules.gd) now marks all ten detachments supported and implements their rules, Enhancements and Stratagems:

- **Invasion Fleet** — `Hyper-adaptations` (existing primary detachment).
- **Crusher Stampede** — `Enraged Behemoths` (existing).
- **Unending Swarm** — `Insurmountable Odds` (Endless Multitude units can surge after an enemy shoots and a model is destroyed), 4 Enhancements and 6 Stratagems.
- **Assimilation Swarm** — `Feed the Swarm` (Harvester units regenerate a friendly Tyranids unit each Command phase), 4 Enhancements and 6 Stratagems.
- **Vanguard Onslaught** — `Questing Tendrils` (Tyranids can charge after Fall Back and Vanguard Invaders after Advance), 4 Enhancements and 6 Stratagems.
- **Synaptic Nexus** — `Synaptic Imperatives` (one Imperative per battle round: Synaptic Augmentation, Surging Vitality or Goaded to Slaughter within Synapse Range), 4 Enhancements and 6 Stratagems.
- **Warrior Bioform Onslaught** — `Leader-beasts` (Tyrannid Warriors gain TYRANID WARRIORS and BATTLELINE; Primes gain a 5+ invulnerable save), 2 Enhancements and 3 Stratagems.
- **Subterranean Assault** — `Surprise Assault` (Tyranids re-roll Hit 1s and Burrowers place Tunnel Markers for ingress), 4 Enhancements and 6 Stratagems.
- **Ambush Predators** — `Mindhunger` (Deathleaper, Lictor and Neuroloctor units gain Deep Strike and re-roll Hit 1s against Characters), 2 Enhancements and 3 Stratagems.
- **Talons of the Norn Queen** — `Higher Imperatives` (Norn units can use Protean Purpose once per battle to reselect Singular Purpose), 2 Enhancements and 3 Stratagems.

All eight new detachment capabilities are registered in `capability_registry.json` with the `20261031T053336Z` source provenance and `tests_passed_local_targeted` validation status. [test_tyranids_secondary_detachments.gd](../../tests/test_tyranids_secondary_detachments.gd) covers the new rules and enhancement target restrictions; `test_tyranids.gd` and `test_m9_all_factions_secondary_detachments.gd` remain green. Effects that depend on placement, reserve arrival or per-attack allocation flows (for example Tunnel Marker placement, Spore Mine seeding and the Stratagem-specific redeployment windows) are exposed as documented stateful helpers rather than approximations.

## Rules & Verification Scope

- **Army & Detachment Support**: [tyranids_rules.gd](../../scripts/edition_11/tyranids_rules.gd) records all `10` non-Boarding Actions detachments in [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd) and implements all ten detachments, their Enhancements and Stratagems, faction rules, intra-slice leader bindings in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd), and data-free `PreparedTraining` materialization verified by [test_tyranids.gd](../../tests/test_tyranids.gd).
- **Exclusions & Known Limitations**: `external_identity_only_datasheet_ids` (`1`) stay excluded from selectable profiles, non-circular `Use model` / oval bases use exact/curated footprints in `data/edition_11/base_footprint_overrides.json`, and separate-machine LAN validation remains deferred.
