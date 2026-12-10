# Chaos Daemons Coverage (11th Edition App)

## Verified Snapshot Provenance

- **Faction**: Chaos Daemons (`CD`, Source Book `000000025` — `Chaos Daemons`, `App`, version `1.1` / errata `22.07.2026 0:00:00`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `de66325a81943a9b36c13213a0500f1057f14852f486073cf4166b415aafb11e`
- **Scoped Catalog JSON SHA-256**: `0c5321d3d2efa350bd72f66d0812947b9bfef56d5fe658e83582e750302e10b1`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 91 | `0b1b9fa883d391ee6694f05c219ec5508d84badca30fa49e3a17c0c4f927b60c` |
| `Source.csv` | 316 | `a3e38380f8c35e5f41e567956cadca7735dc18aded8a9fb9af4ca30132d9613a` |
| `Datasheets.csv` | 30155 | `7ea0d12788e5bd5cb6eac4b0012b4b0e349aec9ae2f1050723ea758abf4062cd` |
| `Datasheets_abilities.csv` | 37910 | `d197676c152cf036ab78a431d4c6e8c4ba613bad6976e2b57e48c5708488857c` |
| `Datasheets_keywords.csv` | 13256 | `080dbde9d1a268ae2893b0b126d3a4175a2afe26b8b65ca4d4913f78f35516c8` |
| `Datasheets_models.csv` | 3307 | `a02dfceac68a6168cb02fc72c64695d0ee4f67f0596eedc3c43e9d8aeb881bc0` |
| `Datasheets_options.csv` | 3425 | `1b2d0810ee9f114c023cc0a53616b77f8ab06f556217ad72f372a1f820a49116` |
| `Datasheets_wargear.csv` | 11356 | `36095fd54954d5a832085ec298fec5ba52684ecd715a356ac4460aae92b044c7` |
| `Datasheets_unit_composition.csv` | 2841 | `6a50d9bb937f42bc67436bf62ddbec5fdd9d740f2aadf1acab2e96f7d83e9942` |
| `Datasheets_models_cost.csv` | 4118 | `57ba3250e2ac0bd1d45a9835d79589caf23199cddddbae31d80d40ae9c8e8b05` |
| `Datasheets_stratagems.csv` | 44106 | `8f9f808fd96c51450ef8074eec9617814e2da81cf7f5e0b608f6592e0cd11feb` |
| `Datasheets_enhancements.csv` | 5833 | `bc4bfca76507f2c590e89cafc79f2f93b4acdaee2cdc42fb06c29e4682e68e2c` |
| `Datasheets_detachment_abilities.csv` | 6992 | `47416da29c9ed86175bb25ec3d4b26c518a1f5acf31b7bc231da8f2e02a36a16` |
| `Datasheets_leader.csv` | 533 | `b5ffa93363116b80d3a116c5d2c9c535c2cb4508679ceee65100d2a28c096e68` |
| `Stratagems.csv` | 55838 | `630bf3ba6c9460e1bfe0f863aa1e405252cad2a12a15d81e02f4343dcccfbb29` |
| `Abilities.csv` | 14440 | `2d2f1fd5488869054a881543c2606055a9b819f49adc897fab0b015ed9d03a3d` |
| `Enhancements.csv` | 18997 | `b64e0101ab8d5fd2c8193f3b763042489661030bfb7c10d5e6424d8ad2c9cb15` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 18039 | `e3371d2c88b38986b53cdd820d232afb73a573143568476906796924a9b3e475` |
| `Detachments.csv` | 5952 | `122c6d3e0197c636bba2f3955417245dae96d820fa6e20b25227ee609c3e65fb` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`53 / 53` Self-Faction Standard Datasheets)

All `53` `CD` standard Chaos Daemons datasheets from book `000000025` (`0` scoped structural findings) are admitted into the consolidated runtime catalog ([current_reference_chaos_daemons_profiles.gd](../../scripts/edition_11/current_reference_chaos_daemons_profiles.gd)), with `12` option-bearing saved-equipment schemas ([chaos_daemons_saved_equipment.gd](../../scripts/edition_11/chaos_daemons_saved_equipment.gd)) and `41` option-free fixed-loadout datasheets.

| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification |
| --- | --- | --- | --- | --- |
| `beasts-of-nurgle` | `000001134` | 60mm | 1: 80; 2: 150 | `fixed_equipment_no_options` |
| `belakor` | `000001148` | 100mm | 1: 390 | `fixed_equipment_no_options` |
| `bloodcrushers` | `000001115` | 90 x 52mm | 3: 95; 6: 210 | 3rd+: 3: 135; 6: 250 | `saved_equipment_options_reviewed` |
| `bloodletters` | `000001114` | 32mm | 10: 110 | `saved_equipment_options_reviewed` |
| `bloodmaster` | `000001455` | 40mm | 1: 65 | `fixed_equipment_no_options` |
| `bloodthirster` | `000002582` | 120 x 92mm | 1: 320 | 3rd+: 1: 335 | `saved_equipment_options_reviewed` |
| `blue-horrors` | `000002583` | 25mm | 10: 125 | `fixed_equipment_no_options` |
| `burning-chariot` | `000001128` | 120 x 92mm | 1: 115 | `fixed_equipment_no_options` |
| `changecaster` | `000001462` | 32mm | 1: 60 | `fixed_equipment_no_options` |
| `chaos-daemons-daemonettes` | `000001142` | 25mm | 10: 100 | `saved_equipment_options_reviewed` |
| `chaos-daemons-fiends` | `000001143` | 75 x 42mm | 3: 90; 6: 190 | 3rd+: 3: 115; 6: 215 | `fixed_equipment_no_options` |
| `chaos-daemons-keeper-of-secrets` | `000001137` | 100mm | 1: 265 | 3rd+: 1: 280 | `saved_equipment_options_reviewed` |
| `chaos-daemons-seekers` | `000001145` | 60 x 35.5mm | 5: 85; 10: 155 | `saved_equipment_options_reviewed` |
| `chaos-daemons-shalaxi-helbane` | `000001648` | 100mm | 1: 315 | `fixed_equipment_no_options` |
| `contorted-epitome` | `000001647` | 75 x 42mm | 1: 115 | 3rd+: 1: 125 | `fixed_equipment_no_options` |
| `daemon-prince-of-chaos` | `000001149` | 60mm | 1: 165 | `fixed_equipment_no_options` |
| `daemon-prince-of-chaos-with-wings` | `000002758` | 60mm | 1: 190 | `fixed_equipment_no_options` |
| `epidemius` | `000001129` | 60mm | 1: 80 | `fixed_equipment_no_options` |
| `exalted-flamer` | `000001126` | 75 x 42mm | 1: 65 | `fixed_equipment_no_options` |
| `fateskimmer` | `000001463` | 120 x 92mm | 1: 95 | `fixed_equipment_no_options` |
| `feculent-gnarlmaw` | `000001470` | Use model | 1: 100 | `fixed_equipment_no_options` |
| `flamers` | `000001125` | 32mm | 3: 65; 6: 130 | `fixed_equipment_no_options` |
| `flesh-hounds` | `000001112` | 60 x 35.5mm | 5: 80; 10: 150 | `fixed_equipment_no_options` |
| `fluxmaster` | `000001464` | 60mm flying base | 1: 70 | `fixed_equipment_no_options` |
| `great-unclean-one` | `000001130` | 130mm | 1: 265 | 3rd+: 1: 280 | `saved_equipment_options_reviewed` |
| `hellflayers` | `000001144` | 120 x 92mm | 1: 80; 2: 160 | `fixed_equipment_no_options` |
| `horticulous-slimux` | `000001466` | 105 x 70mm | 1: 120 | `fixed_equipment_no_options` |
| `infernal-enrapturess` | `000001589` | 60 x 35.5mm | 1: 60 | `fixed_equipment_no_options` |
| `kairos-fateweaver` | `000001117` | 100mm | 1: 305 | `fixed_equipment_no_options` |
| `karanak` | `000001104` | 75 x 42mm | 1: 70 | `fixed_equipment_no_options` |
| `lord-of-change` | `000001120` | 100mm | 1: 320 | 3rd+: 1: 340 | `saved_equipment_options_reviewed` |
| `nurglings` | `000001133` | 40mm | 3: 45; 6: 90 | `fixed_equipment_no_options` |
| `pink-horrors` | `000002584` | 32mm | 10: 150 | `saved_equipment_options_reviewed` |
| `plague-drones` | `000001135` | 60mm flying base | 3: 110; 6: 220 | `saved_equipment_options_reviewed` |
| `plaguebearers` | `000001132` | 32mm | 10: 115 | `saved_equipment_options_reviewed` |
| `poxbringer` | `000001467` | 32mm | 1: 60 | 3rd+: 1: 70 | `fixed_equipment_no_options` |
| `rendmaster-on-blood-throne` | `000001111` | 120 x 92mm | 1: 160 | 3rd+: 1: 180 | `fixed_equipment_no_options` |
| `rotigus` | `000001465` | 130mm | 1: 280 | `fixed_equipment_no_options` |
| `screamers` | `000001127` | 32mm flying base | 3: 80; 6: 160 | `fixed_equipment_no_options` |
| `skarbrand` | `000001105` | 100mm | 1: 330 | `fixed_equipment_no_options` |
| `skull-altar` | `000001588` | Use model | 1: 105 | `fixed_equipment_no_options` |
| `skull-cannon` | `000001116` | 120 x 92mm | 1: 100 | `fixed_equipment_no_options` |
| `skullmaster` | `000001456` | 90 x 52mm | 1: 85 | `fixed_equipment_no_options` |
| `skulltaker` | `000001106` | 40mm | 1: 85 | `fixed_equipment_no_options` |
| `sloppity-bilepiper` | `000001468` | 32mm | 1: 55 | `fixed_equipment_no_options` |
| `soul-grinder` | `000001151` | 160mm | 1: 180 | 3rd+: 1: 195 | `saved_equipment_options_reviewed` |
| `spoilpox-scrivener` | `000001469` | 40mm | 1: 60 | `fixed_equipment_no_options` |
| `syllesske` | `000001649` | 50mm | 1: 120 | `fixed_equipment_no_options` |
| `the-blue-scribes` | `000001119` | 60mm flying base | 1: 75 | `fixed_equipment_no_options` |
| `the-changeling` | `000001118` | 40mm | 1: 105 | `fixed_equipment_no_options` |
| `the-masque-of-slaanesh` | `000001136` | 32mm | 1: 95 | `fixed_equipment_no_options` |
| `tormentbringer` | `000004100` | 120 x 92mm | 1: 135 | `fixed_equipment_no_options` |
| `tranceweaver` | `000001138` | 32mm | 1: 60 | `fixed_equipment_no_options` |

## Datasheet Unit-Ability Runtime (`53 / 53` sheets)

[`chaos_daemons_unit_abilities.gd`](../../scripts/edition_11/chaos_daemons_unit_abilities.gd) implements the non-core datasheet layer for every Chaos Daemons sheet, wired through [`chaos_daemons_rules.gd`](../../scripts/edition_11/chaos_daemons_rules.gd) and the shared `FactionRegistry` hooks. It covers 112 ability slugs. Effects that depend on a phase window, allocation pipeline, visibility result or placement flow that the engine does not expose are implemented as documented stateful helpers rather than approximations.

All 112 ability keys are registered in `capability_registry.json` with the `20261031T053336Z` source provenance and `tests_passed_local_targeted` validation status. [`test_chaos_daemons_datasheet_abilities.gd`](../../tests/test_chaos_daemons_datasheet_abilities.gd) covers representative positive/negative cases.

## Secondary Detachment Runtime (`9 / 9` non-Boarding-Actions detachments)

[chaos_daemons_rules.gd](../../scripts/edition_11/chaos_daemons_rules.gd) now marks all nine detachments supported and implements their rules, Enhancements and Stratagems:

- **Daemonic Incursion** — `Warp Rifts`.
- **Blood Legion** — `Blood Tainted`.
- **Legion of Excess** — `Beguiling Aura` (Slaanesh charge after Fall Back) and `Seductive Gambit` (full Hit re-rolls and Wound 1s after a charge), 4 Enhancements and 6 Stratagems.
- **Scintillating Legion** — `Fates in Flux` (three Flux tokens, spent to re-roll and transferred to the opponent), 4 Enhancements and 6 Stratagems.
- **Plague Legion** — `Melancholic Miasma` (enemies within 9" of Nurgle units enter the Shadow of Chaos and one is selected for Battle-shock), 4 Enhancements and 6 Stratagems.
- **Shadow Legion** — `Thralls of the First Prince` / `First Prince of Chaos` (ally caps, SHADOW LEGION keywords and god-specific Murderer's Cowl, Penumbral Puppetry, Gloam Rot, Shadow's Caress, Disciples of Be'lakor), 4 Enhancements and 6 Stratagems.
- **Cavalcade of Chaos** — `Unholy Avalanche` (Mounted units that Fell Back remain eligible to shoot and charge), 2 Enhancements and 3 Stratagems.
- **Lords of the Warp** — `Loci of Power` (+1 Ld/OC for non-Monster Characters), 1 Enhancement and 4 Stratagems.
- **Warptide** — `Shudderblink` (Battleline Advance grants Assault and keeps charge eligibility), 2 Enhancements and 3 Stratagems.

[test_chaos_daemons_secondary_detachments.gd](../../tests/test_chaos_daemons_secondary_detachments.gd) covers the new rules and enhancement target restrictions; `test_chaos_daemons.gd` and `test_m9_all_factions_secondary_detachments.gd` remain green.

## Rules & Verification Scope

- **Army & Detachment Support**: [chaos_daemons_rules.gd](../../scripts/edition_11/chaos_daemons_rules.gd) records all `9` non-Boarding Actions detachments in [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd) and implements all nine detachments, their Enhancements and Stratagems, faction rules, intra-slice leader bindings in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd), and data-free `PreparedTraining` materialization verified by [test_chaos_daemons.gd](../../tests/test_chaos_daemons.gd).
- **Exclusions & Known Limitations**: `external_identity_only_datasheet_ids` (`3`) stay excluded from selectable profiles, non-circular `Use model` / oval bases use exact/curated footprints in `data/edition_11/base_footprint_overrides.json`, and separate-machine LAN validation remains deferred. Shadow Legion ally-point enforcement is exposed as a helper for the construction flow; it is not yet a hard muster gate.
