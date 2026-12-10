# Astra Militarum Coverage (11th Edition App)

## Verified Snapshot Provenance

- **Faction**: Astra Militarum (`AM`, Source Book `000000016` — `Astra Militarum`, `App`, version `1.2` / errata `26.08.2026 0:00:00`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `bb6b32d31294470b039efc60c800e723f88a51913bc8467e58c9fed1d9056cec`
- **Scoped Catalog JSON SHA-256**: `3a374f456bb2699cf3c45214e64c56422702134992c4844ee2a4ac517ccff722`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 176 | `f063f0abad8b1f7d39fdff8516a717054313bf420497686f18ec15e369aa5846` |
| `Source.csv` | 519 | `63be306e1db985a72020d278b51a690b4d6be94e015aa4da9dd3cdd62b5ea3ff` |
| `Datasheets.csv` | 67164 | `0576fff61ba217bf39efe36227de5d3a659cd0df2155c2a89d8ef0bd1a4299e5` |
| `Datasheets_abilities.csv` | 71065 | `57121796791f415614d87d9e2cd4de92306deaa535e41aeb2af65a67c5eddb6b` |
| `Datasheets_keywords.csv` | 28368 | `fb48b3eff263664453dc9de64bc5e2cc7911e084f9825ebb532f56cd15ce9cfe` |
| `Datasheets_models.csv` | 8149 | `436f1599891d3ac2eafa6bfe55b7371d80c0f00eabfc3b55f9d02d064959580f` |
| `Datasheets_options.csv` | 48840 | `9e504830498ebb3de8f458c795608a9edfe6f9a4769b2cede9d02cba63401b1f` |
| `Datasheets_wargear.csv` | 63802 | `94dc27e09ca7ebb2391f73ca7c6eeb81f7c93a1733a6d181f55cea8910b1b913` |
| `Datasheets_unit_composition.csv` | 5860 | `378bfe6e552725f2844eb6090b091f2856dc86e87d52a81f19d4954da34e4fc5` |
| `Datasheets_models_cost.csv` | 14625 | `ca5ead17c3e249cbf8a9fce690dd0bfdd01b73ad535f4f29ce91f3ff4225b8fc` |
| `Datasheets_stratagems.csv` | 75981 | `c16244fbb1178a05e1277542fb20f82f77b51f1b7154249561f54e07e8e3abae` |
| `Datasheets_enhancements.csv` | 5458 | `35fcb5550c29b7e9ecc39ff8fff3facccc2a6357cd61d571fd8017f0326a49cc` |
| `Datasheets_detachment_abilities.csv` | 9214 | `a785f5b468a4a67034dcfa85ecd3f4d330bfc8e7507d70173950868fbc41ca03` |
| `Datasheets_leader.csv` | 1897 | `b3a314b279378e59f33ab5bb631470902413227bb4aae35a65a758519d3718a0` |
| `Stratagems.csv` | 59042 | `eed30eadab88ade0905a7b04073f96d53902e6ee2478589813b52d3121866440` |
| `Abilities.csv` | 19551 | `011dbfb3ee654ec5828e8b3fa91b0f77adf884cb1ff17a66c0251e52bb3be20a` |
| `Enhancements.csv` | 18648 | `54c9dfea695c9ba54e52bd376c75d5523c42df800bb609f6f21ffab7d17d18ac` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 14070 | `8209ec67bd3d8c78112ddc3d113c76c368f3bcafbc5168fdfda78aa18b4d5541` |
| `Detachments.csv` | 4242 | `5a808c72fcb45f68d3d220e784908a40763e54a2852bd101ffea4f2f676d23f6` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`69 / 69` Self-Faction Standard Datasheets)

All `69` `AM` standard Astra Militarum datasheets from book `000000016` (`0` scoped structural findings) are admitted into the consolidated runtime catalog ([current_reference_astra_militarum_profiles.gd](../../scripts/edition_11/current_reference_astra_militarum_profiles.gd)), with `54` option-bearing saved-equipment schemas ([astra_militarum_saved_equipment.gd](../../scripts/edition_11/astra_militarum_saved_equipment.gd)) and `15` option-free fixed-loadout datasheets.

| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification |
| --- | --- | --- | --- | --- |
| `aegis-defence-line` | `000002619` | Use model | 1: 145 | `fixed_equipment_no_options` |
| `armoured-sentinels` | `000000691` | 80mm | 1: 65; 2: 120 | `saved_equipment_options_reviewed` |
| `artillery-team` | `000003896` | 130mm | 1: 95 | `saved_equipment_options_reviewed` |
| `astra-militarum-ministorum-priest` | `000001394` | 32mm | 1: 35 | `saved_equipment_options_reviewed` |
| `astra-militarum-tech-priest-enginseer` | `000001396` | 32mm | 1: 45 | `fixed_equipment_no_options` |
| `attilan-rough-riders` | `000002616` | 60 x 35.5mm | 5: 60; 10: 120 | 3rd+: 5: 65; 10: 125 | `saved_equipment_options_reviewed` |
| `baneblade` | `000000702` | Use model | 1: 415 | 2nd+: 1: 450 | `saved_equipment_options_reviewed` |
| `banehammer` | `000000703` | Use model | 1: 385 | 2nd+: 1: 420 | `saved_equipment_options_reviewed` |
| `banesword` | `000000704` | Use model | 1: 415 | 2nd+: 1: 450 | `saved_equipment_options_reviewed` |
| `basilisk` | `000000695` | Use model | 1: 115 | 3rd+: 1: 145 | `saved_equipment_options_reviewed` |
| `bullgryn-squad` | `000000723` | 40mm | 3: 90; 6: 200 | 3rd+: 3: 120; 6: 230 | `saved_equipment_options_reviewed` |
| `cadian-castellan` | `000002607` | 28.5mm | 1: 55 | `saved_equipment_options_reviewed` |
| `cadian-command-squad` | `000002609` | 28.5mm | 5: 60 | `saved_equipment_options_reviewed` |
| `cadian-heavy-weapons-squad` | `000000686` | 50mm | 3: 65 | `saved_equipment_options_reviewed` |
| `cadian-recon-squad` | `000004224` | 28.5mm | 10: 80 | `saved_equipment_options_reviewed` |
| `cadian-shock-troops` | `000002612` | 25mm | 10: 70; 20: 145 | `saved_equipment_options_reviewed` |
| `catachan-command-squad` | `000003891` | 25mm | 5: 60 | `saved_equipment_options_reviewed` |
| `catachan-heavy-weapons-squad` | `000003894` | 60mm | 3: 70 | `saved_equipment_options_reviewed` |
| `catachan-jungle-fighters` | `000002614` | 25mm | 10: 70; 20: 135 | `saved_equipment_options_reviewed` |
| `centaur-rsv` | `000004220` | Use model | 1: 65 | 4th+: 1: 75 | `fixed_equipment_no_options` |
| `chimera` | `000000692` | Use model | 1: 75 | 4th+: 1: 85 | `saved_equipment_options_reviewed` |
| `commissar` | `000000716` | 28.5mm | 1: 30 | `saved_equipment_options_reviewed` |
| `commissar-graves` | `000004217` | Use model | 1: 125 | `fixed_equipment_no_options` |
| `commissar-graves-on-foot` | `000004218` | 32mm | 1: 65 | `fixed_equipment_no_options` |
| `commissar-yarrick` | `000004216` | 32mm | 1: 110 | `fixed_equipment_no_options` |
| `death-riders` | `000003898` | 60 x 35.5mm | 5: 60; 10: 110 | `fixed_equipment_no_options` |
| `deathstrike` | `000000699` | Use model | 1: 125 | 3rd+: 1: 145 | `saved_equipment_options_reviewed` |
| `doomhammer` | `000000705` | Use model | 1: 380 | 2nd+: 1: 410 | `saved_equipment_options_reviewed` |
| `field-ordnance-battery` | `000003897` | 100mm | 2: 90 (+10 bombast-field-gun) | `saved_equipment_options_reviewed` |
| `gaunts-ghosts` | `000002485` | 28.5mm | 6: 95 | `fixed_equipment_no_options` |
| `hellhammer` | `000000706` | Use model | 1: 385 | 2nd+: 1: 415 | `saved_equipment_options_reviewed` |
| `hellhound` | `000000694` | Use model | 1: 115 | 3rd+: 1: 125 | `saved_equipment_options_reviewed` |
| `hippogriff-afv` | `000004219` | Use model | 1: 70; 2: 140 | `saved_equipment_options_reviewed` |
| `hydra` | `000000696` | Use model | 1: 90 | `saved_equipment_options_reviewed` |
| `kasrkin` | `000002615` | 28.5mm | 10: 105 | 3rd+: 10: 120 | `saved_equipment_options_reviewed` |
| `krieg-combat-engineers` | `000003893` | 25mm | 5: 65; 10: 95 | 3rd+: 5: 75; 10: 105 | `saved_equipment_options_reviewed` |
| `krieg-command-squad` | `000003889` | 32mm | 6: 60 | `saved_equipment_options_reviewed` |
| `krieg-heavy-weapons-squad` | `000003895` | 50mm | 4: 70 (+5 krieg-heavy-flamer) | `saved_equipment_options_reviewed` |
| `leman-russ-battle-tank` | `000000700` | Use model | 1: 160 | 3rd+: 1: 175 (+5 lascannon, +5 multi-melta, +5 plasma-cannon) | `saved_equipment_options_reviewed` |
| `leman-russ-commander` | `000000680` | Use model | 1: 195 | 3rd+: 1: 210 (+5 lascannon, +15 demolisher-battle-cannon, +5 multi-melta, +5 plasma-cannon) | `saved_equipment_options_reviewed` |
| `leman-russ-demolisher` | `000000701` | Use model | 1: 160 | 3rd+: 1: 175 (+5 lascannon, +5 multi-melta, +5 plasma-cannon) | `saved_equipment_options_reviewed` |
| `leman-russ-eradicator` | `000002741` | Use model | 1: 145 | 3rd+: 1: 160 (+5 lascannon, +5 multi-melta, +5 plasma-cannon) | `saved_equipment_options_reviewed` |
| `leman-russ-executioner` | `000002742` | Use model | 1: 145 | 3rd+: 1: 160 (+5 lascannon, +5 multi-melta, +5 plasma-cannon) | `saved_equipment_options_reviewed` |
| `leman-russ-exterminator` | `000002743` | Use model | 1: 160 | 3rd+: 1: 175 (+5 lascannon, +5 multi-melta, +5 plasma-cannon) | `saved_equipment_options_reviewed` |
| `leman-russ-punisher` | `000002744` | Use model | 1: 130 | 3rd+: 1: 145 (+5 lascannon, +5 multi-melta, +5 plasma-cannon) | `saved_equipment_options_reviewed` |
| `leman-russ-vanquisher` | `000002745` | Use model | 1: 130 | 3rd+: 1: 145 (+5 lascannon, +5 multi-melta, +5 plasma-cannon) | `saved_equipment_options_reviewed` |
| `lord-marshal-dreir` | `000003890` | 75 x 42mm | 1: 70 | `fixed_equipment_no_options` |
| `lord-solar-leontus` | `000002605` | 80mm | 1: 120 | `fixed_equipment_no_options` |
| `manticore` | `000000698` | Use model | 1: 150 | 3rd+: 1: 180 | `saved_equipment_options_reviewed` |
| `militarum-tempestus-command-squad` | `000000719` | 25mm | 5: 85 | 3rd+: 5: 95 | `saved_equipment_options_reviewed` |
| `nork-deddog` | `000000725` | 40mm | 1: 60 | `fixed_equipment_no_options` |
| `ogryn-bodyguard` | `000001398` | 40mm | 1: 40 | `saved_equipment_options_reviewed` |
| `ogryn-squad` | `000000722` | 40mm | 3: 60; 6: 120 | `fixed_equipment_no_options` |
| `primaris-psyker` | `000000889` | 32mm | 1: 60 | `fixed_equipment_no_options` |
| `ratlings` | `000000724` | 25mm | 5: 60; 10: 100 | `saved_equipment_options_reviewed` |
| `rogal-dorn-battle-tank` | `000002617` | Use model | 1: 260 | 2nd+: 1: 275 | `saved_equipment_options_reviewed` |
| `rogal-dorn-commander` | `000003892` | Use model | 1: 290 | 2nd+: 1: 305 | `saved_equipment_options_reviewed` |
| `scout-sentinels` | `000000690` | 80mm | 1: 55; 2: 100 | `saved_equipment_options_reviewed` |
| `shadowsword` | `000000707` | Use model | 1: 375 | 2nd+: 1: 405 | `saved_equipment_options_reviewed` |
| `sly-marbo` | `000001406` | 32mm | 1: 55 | `fixed_equipment_no_options` |
| `stormlord` | `000000708` | Use model | 1: 395 | 2nd+: 1: 430 | `saved_equipment_options_reviewed` |
| `stormsword` | `000000709` | Use model | 1: 430 | 2nd+: 1: 465 | `saved_equipment_options_reviewed` |
| `taurox` | `000000693` | Use model | 1: 65 | 4th+: 1: 75 | `saved_equipment_options_reviewed` |
| `taurox-prime` | `000000721` | Use model | 1: 75 | 4th+: 1: 85 | `saved_equipment_options_reviewed` |
| `tempestus-aquilons` | `000003834` | 28.5mm | 10: 95 | `saved_equipment_options_reviewed` |
| `tempestus-scions` | `000002746` | 25mm | 5: 75; 10: 150 | 3rd+: 5: 85; 10: 160 | `saved_equipment_options_reviewed` |
| `ursula-creed` | `000002606` | 32mm | 1: 85 | `fixed_equipment_no_options` |
| `valkyrie` | `000000727` | 120 x 92mm flying base | 1: 170 | 3rd+: 1: 180 | `saved_equipment_options_reviewed` |
| `wyvern` | `000000697` | Use model | 1: 95 | 3rd+: 1: 125 | `saved_equipment_options_reviewed` |

## Datasheet Unit-Ability Runtime (`69 / 69` sheets)

[`astra_militarum_unit_abilities.gd`](../../scripts/edition_11/astra_militarum_unit_abilities.gd) implements the non-core datasheet layer for every Astra Militarum sheet, wired through [`astra_militarum_rules.gd`](../../scripts/edition_11/astra_militarum_rules.gd) and the shared `FactionRegistry` hooks. It covers 110 ability slugs. Effects that depend on a phase window, allocation pipeline, visibility result or placement flow that the engine does not expose are implemented as documented stateful helpers rather than approximations.

All 110 ability keys are registered in `capability_registry.json` with the `20261031T053336Z` source provenance and `tests_passed_local_targeted` validation status. [`test_astra_militarum_datasheet_abilities.gd`](../../tests/test_astra_militarum_datasheet_abilities.gd) covers representative positive/negative cases.

## Secondary Detachment Runtime (`11 / 11` non-Boarding-Actions detachments)

[astra_militarum_rules.gd](../../scripts/edition_11/astra_militarum_rules.gd) now marks all eleven detachments supported and implements their rules, Enhancements and Stratagems:

- **Combined Arms** — `Born Soldiers` (existing primary detachment).
- **Mechanised Assault** — `Armoured Fist` (existing).
- **Bridgehead Strike** — `Fire Zone Purge` (Tempestus Scions gain BATTLELINE and +1 OC; units set up this turn add 1 to ranged Hit rolls), 2 Enhancements and 3 Stratagems.
- **Siege Regiment** — `Artillery Support` (Creeping Barrage, Incendiary Bombardment or Smoke Shells each battle round), 4 Enhancements and 6 Stratagems.
- **Hammer of the Emperor** — `Iron Tread` (Squadron Advance moves are a fixed 6" and can pass through Engagement Range), 4 Enhancements and 6 Stratagems.
- **Recon Element** — `Masters of Camouflage` (friendly Astra Militarum units excluding Titanic have Stealth), 4 Enhancements and 6 Stratagems.
- **Grizzled Company** — `Ruthless Discipline` (Officers issue one extra Order and ordered units re-roll Hit 1s), 4 Enhancements and 6 Stratagems.
- **Steel Hammer** — `Ceaseless Cannonade` (Titanic and Squadron units can shoot within Engagement Range; Titanic units can gain CHARACTER), 4 Enhancements and 6 Stratagems.
- **Armoured Infantry** — `Squadron Command` (Officers can Order Squadron units, eligible Squadrons gain ARMOURED SKIRMISHER and the On My Signal Order), 4 Enhancements and 6 Stratagems.
- **Abhuman Auxiliaries** — `Absolutist Principles` (Bullgryn, Ogryn and Ratlings units gain ABHUMAN and Commissars can Order them), 2 Enhancements and 3 Stratagems.
- **Designation Force** — `Designated Targets` (Scout Sentinel and Astra Militarum Infantry Smoke units gain Signal Flares to designate an enemy for +3" detection range), 2 Enhancements and 3 Stratagems.

All nine new detachment capabilities are registered in `capability_registry.json` with the `20261031T053336Z` source provenance and `tests_passed_local_targeted` validation status. [test_astra_militarum_secondary_detachments.gd](../../tests/test_astra_militarum_secondary_detachments.gd) covers the new rules and enhancement target restrictions; `test_astra_militarum.gd` and `test_m9_all_factions_secondary_detachments.gd` remain green. Effects that depend on placement, transport capacity or per-attack allocation flows (for example Smoke Shells unit selection and the Stratagem-specific movement/transport windows) are exposed as documented stateful helpers rather than approximations.

## Rules & Verification Scope

- **Army & Detachment Support**: [astra_militarum_rules.gd](../../scripts/edition_11/astra_militarum_rules.gd) records all `11` non-Boarding Actions detachments in [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd) and implements all eleven detachments, their Enhancements and Stratagems, faction rules, intra-slice leader bindings in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd), and data-free `PreparedTraining` materialization verified by [test_astra_militarum.gd](../../tests/test_astra_militarum.gd).
- **Exclusions & Known Limitations**: `external_identity_only_datasheet_ids` (`12`) stay excluded from selectable profiles, non-circular `Use model` / oval bases use exact/curated footprints in `data/edition_11/base_footprint_overrides.json`, and separate-machine LAN validation remains deferred.
