# Adeptus Custodes Coverage (11th Edition App)

## Verified Snapshot Provenance

- **Faction**: Adeptus Custodes (`AC`, Source Book `000000024` — `Adeptus Custodes`, `App`, version `""` / errata date `01.01.0001 0:00:00` in `Source.csv`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `de602ea3e5d8ffb30a16bbd2181cd91508d37587695312ed5538d5d55b2a432a`
- **Scoped Catalog JSON SHA-256**: `e1f7c6df96574a85c6a80a5a2d7f999b090c006846d3ef3b7de629e3a1257efa`
- **Runtime Profile Digest**: `2729330c30234381b9d16cfba88d4cf6b2317721db1a51eabdce9a0d7c00d6d5`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 97 | `b789fcfcc281630c6fd93ad43d20b696836ab8a7af984230ddf753b33b1ee6c3` |
| `Source.csv` | 192 | `b22e44630f41e61d3e5032c4a960e297e1310c0605b08837c7ff8007a4d9ea40` |
| `Datasheets.csv` | 13612 | `fbfbc17253eaebbd5d5c98046f3d97aa498465205b3e4be86474f63ee8a4c760` |
| `Datasheets_abilities.csv` | 12796 | `3bf5102cbe6b7fc8772e246429ed5df8f1fdf781934740b89bc1785a079f52dd` |
| `Datasheets_keywords.csv` | 4192 | `fa6320427d67cc771e10201deba7d8edeea4ba705d8b9fbd4e44281be78517d6` |
| `Datasheets_models.csv` | 1802 | `b989a940ce9cf09f4dc6732095667568826b2cdeb14c133788735c4e36ec3bc0` |
| `Datasheets_options.csv` | 2823 | `a9ca9ec922dbc3657aec14ba40216f312a13f7dc2536ae0901806fd9490365b9` |
| `Datasheets_wargear.csv` | 6896 | `15e6e96500cba33bc7d08578446454493c45887a37d2e131823a28781fa45243` |
| `Datasheets_unit_composition.csv` | 1189 | `d95b815adbabb3ab459a75584c83fcfbf285da728ba8b6a7865b4837827ba4e1` |
| `Datasheets_models_cost.csv` | 3552 | `266b77c34e5d9209e948e6cf59c8151921056bdd40ec20947dbce0967fbeb1e6` |
| `Datasheets_stratagems.csv` | 21581 | `bac0d42c7fc396627bc723669c89c6f504a8d9710a9fe7e03d83b27a074e83fb` |
| `Datasheets_enhancements.csv` | 2658 | `db55da79ec11439fef026c9e7df4afc8602f540910fc3bbb4429220cf6300c67` |
| `Datasheets_detachment_abilities.csv` | 3978 | `053c39a50f7de28c051ddf23c42c1505caa9edc832a70995883ca4308fce37a5` |
| `Datasheets_leader.csv` | 775 | `e8606d9450120bd8f07ed72a9a12e2f468738a32ea94c0afd32bce7a79126925` |
| `Stratagems.csv` | 42094 | `82519401ca2234da75438b92fef026ecc08cf1b2041133c7fdb361dfe10fa978` |
| `Abilities.csv` | 19670 | `af348c760c5d2a4d61c5efd45f06c85a3641af354bd1a7f9599b63c119be28fb` |
| `Enhancements.csv` | 13741 | `aa64064cfd6c7ac698089334a45d03b7573c59b1b9bcd652532e36f51d6c424d` |
| `Enhancements_wargear.csv` | 281 | `4c31e1e3775e235c75364ff81d93f9e220c2fc5af056c50180ce53bf896e19b1` |
| `Detachment_abilities.csv` | 8124 | `aa82aaa5a6a5e0f05c933c9f236835fe2ed61f508964a4f5facd578cb9c099bc` |
| `Detachments.csv` | 2682 | `8cf9c75fb6ebd0aab3474b87c29c259075ceb567132bc16c2bc44dddbe2fee5e` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`27 / 27` Standard Datasheets)

All `27` standard Adeptus Custodes datasheets from book `000000024` (`0` scoped structural findings) are admitted into the consolidated runtime catalog ([current_reference_adeptus_custodes_profiles.gd](../../scripts/edition_11/current_reference_adeptus_custodes_profiles.gd), bringing total admitted profiles to `457` at commit `07cf4c2`), with `18` saved-equipment schemas ([adeptus_custodes_saved_equipment.gd](../../scripts/edition_11/adeptus_custodes_saved_equipment.gd), covering all `21` `Datasheets_options.csv` rows) and `9` option-free fixed-loadout datasheets (`aquilon-terminators-with-solarite-power-gauntlets`, `blade-champion`, `contemptor-galatus-dreadnought`, `prosecutor-squad`, `trajann-valoris`, `venatari-with-kinetic-destroyers`, `venatari-with-verutum-lances`, `vigilator-squad`, `witchseeker-squad`). Five uncosted Warhammer Legends sheets (`Aleya` `000002088`, `Valerian` `000002519`, `Custodian Guard Sodality with Adrasite Spears` `000004250`, `Sagittarum Custodians Sodality` `000004260`, and `Custodian Guard Sodality with Pyrithite Spears` `000004263`, source book `000000397`) appear as `external_identity_only` in the slice and stay excluded from selectable profiles.

| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification | Saved Equipment Fields |
| --- | --- | --- | --- | --- | --- |
| `allarus-custodians` | `000001453` | 40 mm | 2: 180 / 210 (3rd+); 3: 270 / 300 (3rd+) | `saved_equipment_options_reviewed` | `ac_allarus_vexilla`, `ac_allarus_weapon` |
| `anathema-psykana-rhino` | `000002524` | Use model (120 mm circular proxy) | 70 (1st–3rd) / 80 (4th+) | `saved_equipment_options_reviewed` | `ac_rhino_hunter_killer_missile` |
| `aquilon-terminators-with-solarite-power-gauntlets` | `000004254` | 50 mm | 285 (1st–2nd) / 315 (3rd+) (3 models) | `fixed_equipment_no_options` | — |
| `aquilon-terminators-with-solarite-power-talons` | `000004259` | 50 mm | 275 (1st–2nd) / 305 (3rd+) (3 models) | `saved_equipment_options_reviewed` | `ac_aquilon_talons_ranged` |
| `blade-champion` | `000002518` | 40 mm | 175 (1st–2nd) / 195 (3rd+) | `fixed_equipment_no_options` | — |
| `caladius-annihilator-grav-tank` | `000004261` | 150×95 mm (150 mm circular proxy) | 250 (1st–2nd) / 280 (3rd+) | `saved_equipment_options_reviewed` | `ac_caladius_annihilator_secondary` |
| `caladius-grav-tank` | `000001460` | 150×95 mm (150 mm circular proxy) | 230 (1st–2nd) / 260 (3rd+) | `saved_equipment_options_reviewed` | `ac_caladius_secondary` |
| `contemptor-achillus-dreadnought` | `000001458` | 60 mm | 230 (1st–2nd) / 260 (3rd+) | `saved_equipment_options_reviewed` | `ac_achillus_secondary` |
| `contemptor-galatus-dreadnought` | `000001557` | 60 mm | 220 (1st–2nd) / 250 (3rd+) | `fixed_equipment_no_options` | — |
| `coronus-grav-carrier` | `000001461` | 150×95 mm (150 mm circular proxy) | 225 (1st–2nd) / 245 (3rd+) | `saved_equipment_options_reviewed` | `ac_coronus_secondary` |
| `custodian-guard-sodality` | `000004251` | 40 mm | 240 (1st–3rd) / 270 (4th+) (3 models) | `saved_equipment_options_reviewed` | `ac_guard_vexilla` |
| `custodian-wardens` | `000001450` | 40 mm | 2: 200 / 230 (2nd+); 3: 295 / 325 (2nd+) | `saved_equipment_options_reviewed` | `ac_wardens_vexilla`, `ac_wardens_weapon` |
| `gyrfalcon-jetbike-sodality` | `000004257` | 75×42 mm (75 mm circular proxy) | 260 (1st) / 280 (2nd+) (2 models) | `saved_equipment_options_reviewed` | `ac_gyrfalcon_ranged` |
| `knight-centura` | `000002520` | 32 mm | 55 | `saved_equipment_options_reviewed` | `ac_knight_centura_loadout` |
| `pallas-grav-attack` | `000001562` | 105×70 mm (105 mm circular proxy) | 135 | `saved_equipment_options_reviewed` | `ac_pallas_ranged` |
| `prosecutor-squad` | `000004252` | 32 mm | 4: 45; 5: 50; 9: 80; 10: 90 | `fixed_equipment_no_options` | — |
| `sentinel-guard-sodality` | `000004255` | 40 mm | 240 (1st–3rd) / 270 (4th+) (3 models) | `saved_equipment_options_reviewed` | `ac_sentinel_vexilla` |
| `shield-captain` | `000001447` | 40 mm | 180 (1st) / 200 (2nd+) (+25 per Praesidium Shield) | `saved_equipment_options_reviewed` | `ac_shield_captain_loadout` |
| `shield-captain-in-allarus-terminator-armour` | `000001448` | 40 mm | 185 (1st) / 205 (2nd+) | `saved_equipment_options_reviewed` | `ac_allarus_sc_weapon` |
| `shield-captain-on-dawneagle-jetbike` | `000001449` | 75×42 mm (75 mm circular proxy) | 205 (1st) / 225 (2nd+) | `saved_equipment_options_reviewed` | `ac_jetbike_sc_ranged` |
| `telemon-heavy-dreadnought` | `000001479` | 100 mm | 280 (1st) / 310 (2nd+) | `saved_equipment_options_reviewed` | `ac_telemon_arm` |
| `trajann-valoris` | `000001446` | 40 mm | 265 | `fixed_equipment_no_options` | — |
| `venatari-with-kinetic-destroyers` | `000004262` | 40 mm | 255 (1st–2nd) / 280 (3rd+) (3 models) | `fixed_equipment_no_options` | — |
| `venatari-with-verutum-lances` | `000004253` | 40 mm | 270 (1st–2nd) / 300 (3rd+) (3 models) | `fixed_equipment_no_options` | — |
| `vertus-praetors` | `000001454` | 75×42 mm (75 mm circular proxy) | 2: 220 / 240 (2nd+); 3: 330 / 350 (2nd+) | `saved_equipment_options_reviewed` | `ac_vertus_ranged` |
| `vigilator-squad` | `000004258` | 32 mm | 4: 50; 5: 55; 9: 90; 10: 100 | `fixed_equipment_no_options` | — |
| `witchseeker-squad` | `000004256` | 32 mm | 4: 55; 5: 60; 9: 100; 10: 110 | `fixed_equipment_no_options` | — |

## Secondary Detachment Runtime (`13 / 13` non-Boarding-Actions detachments)

[adeptus_custodes_rules.gd](../../scripts/edition_11/adeptus_custodes_rules.gd) now marks all thirteen detachments supported and implements their rules, Enhancements and Stratagems:

- **Lions of the Emperor** — `On Gilded Wings` (existing primary detachment).
- **Auric Champions** — `Assemblage of Might` (existing).
- **Null Maiden Vigil** — `Silent Sisterhood` (Anathema Psykana units gain Creeping Dread; Prosecutors gain BATTLELINE), 2 Enhancements and 3 Stratagems.
- **Might of the Moritoi** — `Moritoi Ancients` (Dreadnoughts gain OC and re-rolls as they lose strength), 2 Enhancements and 3 Stratagems.
- **Shadowkeepers** — `Wardens of the Dark Cells` (Custodes Infantry near objectives subtract 1 from high-Strength melee Wounds), 2 Enhancements and 3 Stratagems.
- **Guardians of the Throne** — `Martial Mastery` (Custodes melee attacks gain Sustained Hits 1 or Lethal Hits), 4 Enhancements and 6 Stratagems.
- **Honoured Companions** — `Companion's Watch` (Trusted Sentinels near objectives re-roll Wound 1s), 2 Enhancements and 3 Stratagems.
- **Solar Watch** — `Talon Sortie` (Custodes can charge after Fall Back; Calistus adds +2 Move), 2 Enhancements and 3 Stratagems.
- **Emperor's Chosen** — `Magna Imperator` (Custodes re-roll one Hit and one Wound roll), 2 Enhancements and 3 Stratagems.
- **Emissaries Imperatus** — `Heralds of the Throne` (Custodes units have Fights First), 2 Enhancements and 3 Stratagems.
- **Aquilan Shield** — `Gilded Guardians` (Custodes Infantry near objectives subtract 1 from high-Strength ranged Wounds), 2 Enhancements and 3 Stratagems.
- **Grav-Assault Force** — `Flare Shields` (Grav-Assault units have a 4+ invulnerable save against ranged attacks), 2 Enhancements and 3 Stratagems.
- **Dread Host** — `Instruments of the Emperor's Wrath` (Custodes units can re-roll Charge rolls), 2 Enhancements and 3 Stratagems.

All eleven new detachment capabilities are registered in `capability_registry.json` with the `20261031T053336Z` source provenance and `tests_passed_local_targeted` validation status. [test_adeptus_custodes_secondary_detachments.gd](../../tests/test_adeptus_custodes_secondary_detachments.gd) covers the new rules and enhancement target restrictions; `test_adeptus_custodes.gd` and `test_m9_all_factions_secondary_detachments.gd` remain green. Effects that depend on placement, reserve arrival or per-attack allocation flows are exposed as documented stateful helpers rather than approximations.

## Rules & Verification Scope

- **Army & Detachment Support**: [adeptus_custodes_rules.gd](../../scripts/edition_11/adeptus_custodes_rules.gd) implements `Martial Ka'tah` (`000008391` — Command-phase readying and all 6 stances: `Conservai`, `Calistus`, `Salvus`, `Dacatarai`, `Kaptaris`, `Rendax` + Shield-Captain `Master of Ka'tahs`), `Aegis of the Emperor` (`000011234` — 5+ FNP vs mortal wounds), `Daughters of the Abyss` (`000011230` — 3+ psychic FNP + 6" 5+ psychic FNP aura), `Aquila Commander` (`000011233` — +1 CP at battle round start when Warlord has ability), `Lions of the Emperor` (`000001029`, `1 DP`, `Disruption` disposition, `On Gilded Wings` `000009986` Strategic Reserves pickup for unengaged Terminators), its exact `2` CSV-defined Enhancements (`lightning-descent` and `leonine-ferocity`, restricted to `shield-captain-in-allarus-terminator-armour`), its exact `3` CSV-defined Stratagems (`fury-of-the-emperor`, `unleash-the-lions` splitting Terminator squads into single-model units, `vigil-unending`), `Shield-Captain` `+25` Praesidium Shield surcharge and `-1` normal Damage, `Vexilla` `+1 OC` and ignoring Leadership modifiers, `Trajann Valoris` `SUPREME COMMANDER` / `Captain-General` / `Moment Shackle`, `Blade Champion` `Swift Onslaught` / `Sword of the Throne`, `Allarus` `Archeotech Teleport-shunter` / `Slayer of Tyrants`, `Caladius` / `Coronus` / `Pallas` / `Telemon` / `Contemptor` / `Venatari` / `Anathema Psykana` datasheet rules, `17` standard Leader links in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd), `3` `knight-centura` Support links (`prosecutor-squad`, `vigilator-squad`, `witchseeker-squad`) in [support_attachments.gd](../../scripts/edition_11/support_attachments.gd), `Custodian Guard Sodality` / `Sentinel Guard Sodality` / `Anathema Psykana Rhino` `4th+` copy tiers, and data-free `PreparedTraining` materialization covered by [test_adeptus_custodes.gd](../../tests/test_adeptus_custodes.gd) and [test_space_marine_leader_links.gd](../../tests/test_space_marine_leader_links.gd).
- **Legality & Catalog Gates**: All `13` non-Boarding Actions Adeptus Custodes detachments (excluding Boarding Actions `Voyagers in Darkness` and `Black Ship Guardians`) are catalogued in [adeptus_custodes_rules.gd](../../scripts/edition_11/adeptus_custodes_rules.gd) and [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd), with all thirteen marked `supported: true`; `trajann-valoris` `SUPREME COMMANDER` checks, Allarus-only Enhancement eligibility, `knight-centura` Support matching, Legends exclusions (`000002088`, `000002519`, `000004250`, `000004260`, `000004263`), and `4th+` copy pricing are enforced in [army_legality.gd](../../scripts/edition_11/army_legality.gd) and [implemented_army_catalog.gd](../../scripts/implemented_army_catalog.gd).
- **Known Limitations**: The 5 Warhammer Legends sheets (`000002088`, `000002519`, `000004250`, `000004260`, `000004263`) stay excluded, Allies remain unsupported (`allow_allies: false`), `Use model` and oval footprints (`Caladius`/`Coronus` 150 mm, `Anathema Psykana Rhino` 120 mm, `Pallas` 105 mm, `Jetbike` units 75 mm) use circular proxies, `ForceOrg.json` contains no Adeptus Custodes miniature meshes, and separate-machine LAN validation remains deferred.

## Datasheet unit abilities (Track A)

All `27` admitted standard Adeptus Custodes datasheets (`44` Datasheet/Wargear/Primarch ability rows, exposed as `34` unique capability slugs) now have a bounded Track A layer in [adeptus_custodes_unit_abilities.gd](../../scripts/edition_11/adeptus_custodes_unit_abilities.gd). Every slug is either wired to a `faction_registry.gd` combat/movement/defence hook or exposed as an explicit stateful helper for the interactive flow that owns its timing; `OWNERSHIP` / `FACTION_RULES_OWNED` records which slugs stay owned by the faction rules module so the same modifier is never applied twice. Effects remain bounded to their phase/turn flows; they do not claim full rules certification or army legality. Verified locally by [test_adeptus_custodes_datasheet_abilities.gd](../../tests/test_adeptus_custodes_datasheet_abilities.gd).
