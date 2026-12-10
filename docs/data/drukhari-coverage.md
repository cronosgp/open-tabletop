# Drukhari Coverage (11th Edition App v1.2)

## Verified Snapshot Provenance

- **Faction**: Drukhari (`DRU`, Source Book `000000031` — `Drukhari`, `App v1.2`, errata date `26.08.2026`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `38f8abf4e699d3e8be1eb13446b36d1810ce9ab8ce179781e22380cc98878236`
- **Scoped Catalog JSON SHA-256**: `05a8915131ca39b09491223d0580aac018e333a5bbd85513652a5cec4a8309af`
- **Runtime Profile Digest**: `38f8abf4e699d3e8be1eb13446b36d1810ce9ab8ce179781e22380cc98878236`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 82 | `fedea514bfba4ec48ea8017872e5db84cdc3cdc45f205f911b77f357ebc1f016` |
| `Source.csv` | 284 | `0527a92a1fca1a1c0f416d0a0a4813d5615ea3e1b4abf9ce3e26d4d036d8bc06` |
| `Datasheets.csv` | 14370 | `92db99e3168670ef1ccf4835955bb32fd03af6382a653ad855634a43163dbf5f` |
| `Datasheets_abilities.csv` | 22017 | `83482fe8ce243b752e0aaafbec6928fd0daf3412498fe45269305817491e6bf6` |
| `Datasheets_keywords.csv` | 4389 | `b1c30729c1d1f2ac3528c447bdb9810b2cec4cabc4d0025bc0f633c9512fab5b` |
| `Datasheets_models.csv` | 1507 | `24ef140e0a5fc1a480df818e561bf3fbaba2a32596344238d7c2a79ff69a8968` |
| `Datasheets_options.csv` | 6957 | `26dcd8a94a2e1eb598d76bba5236d61e6cc9c056c8810fb78b11a01812db9c82` |
| `Datasheets_wargear.csv` | 8537 | `f7b992166446a4f95e0a3892428f4e17af13f98f3e14d2cfe18b775239d523b9` |
| `Datasheets_unit_composition.csv` | 1133 | `24fb231dce578d387ab482f84d6eb80964dee10031787eb443689782f4bd9c88` |
| `Datasheets_models_cost.csv` | 2594 | `7033094567f153324c452b9917ce6b5e393017e7cefeeefb4517c02ce8a377cb` |
| `Datasheets_stratagems.csv` | 20731 | `f10911fca7e82baab0c0b3d913a67d4c742d4bc6096e5d28c27bf53779b72f0e` |
| `Datasheets_enhancements.csv` | 1483 | `a2e8321994adcd119b5136e19eb8de3fa0b9ab553f0f9a40ed7c3c906bb34249` |
| `Datasheets_detachment_abilities.csv` | 2174 | `83988bc86183921f8a1288b6ea26439f7c4e4b83ce1e77358132e1aed0106c54` |
| `Datasheets_leader.csv` | 269 | `90ef09572d654697a9927bbfcfb7cea7ca093ccd781ef8d74dd1189775ee5ff5` |
| `Stratagems.csv` | 51886 | `1642a4fec48757859a30fe2aeae9f936004c7fc43f88ed14073b1fb13e354c7a` |
| `Abilities.csv` | 12690 | `a1d87c311a764e44fec0d976fafbaf76663ad735bf916a5a24a4471723e0c80a` |
| `Enhancements.csv` | 17170 | `86105a5d7a254a6bc8f4c0b8b08f952c9c49e1524e28345001b994caeb50da77` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 12709 | `98602683375afff28232078606552a5a263afb45b9f8cbc165f5e8ee3b43140b` |
| `Detachments.csv` | 8567 | `77903a688ae991c7df7bd6abcb105d0a803827af9c3259709e19a4e39ef012b1` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`23 / 23` Standard Datasheets)

All `23` App v1.2 standard Drukhari datasheets from book `000000031` (`0` scoped structural findings) are admitted into the consolidated runtime catalog ([current_reference_drukhari_profiles.gd](../../scripts/edition_11/current_reference_drukhari_profiles.gd), bringing total admitted profiles to `358`), with `17` saved-equipment schemas ([drukhari_saved_equipment.gd](../../scripts/edition_11/drukhari_saved_equipment.gd), covering 47 `Datasheets_options.csv` rows) and `6` option-free fixed-loadout datasheets (`drazhar`, `haemonculus`, `lady-malys`, `lelith-hesperax`, `mandrakes`, `succubus`). Uncosted Warhammer Legends `Urien Rakarth` (`000000642`, source book `000000384`) appears as `external_identity_only` in the slice and stays excluded from selectable profiles.

| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification | Saved Equipment Fields |
| --- | --- | --- | --- | --- | --- |
| `archon` | `000000634` | 32 mm | 80 | `saved_equipment_options_reviewed` | `drukhari_archon_melee_slot`, `drukhari_archon_pistol_slot` |
| `cronos` | `000000664` | 60 mm flying base | 1: 55; 2: 100 | `saved_equipment_options_reviewed` | `drukhari_cronos_vortex` |
| `drazhar` | `000000643` | 40 mm | 85 | `fixed_equipment_no_options` | — |
| `haemonculus` | `000000641` | 25 mm | 50 | `fixed_equipment_no_options` | — |
| `hand-of-the-archon` | `000004156` | 25 mm | 115 (10 models) | `saved_equipment_options_reviewed` | `drukhari_hoa_agent_loadout`, `drukhari_hoa_archsybarite_gear`, `drukhari_hoa_archsybarite_melee`, `drukhari_hoa_archsybarite_ranged` |
| `hellions` | `000000659` | 32 mm flying base | 5: 90 / 100 (3rd+); 10: 180 / 190 (3rd+) | `saved_equipment_options_reviewed` | `drukhari_hellions_helliarch_weapons`, `drukhari_hellions_pgl` |
| `incubi` | `000000648` | 28.5 mm | 5: 90 / 100 (3rd+); 10: 180 / 190 (3rd+) | `saved_equipment_options_reviewed` | `drukhari_incubi_klaivex_weapon`, `drukhari_incubi_shrine_tokens` |
| `kabalite-warriors` | `000000644` | 25 mm | 110 (10 models) | `saved_equipment_options_reviewed` | `drukhari_kabalite_sybarite_gear`, `drukhari_kabalite_sybarite_melee`, `drukhari_kabalite_sybarite_ranged`, `drukhari_kabalite_weapon` |
| `lady-malys` | `000004155` | 32 mm | 100 | `fixed_equipment_no_options` | — |
| `lelith-hesperax` | `000000640` | 32 mm | 80 | `fixed_equipment_no_options` | — |
| `mandrakes` | `000000649` | 28.5 mm | 5: 80 / 90 (3rd+); 10: 160 / 170 (3rd+) | `fixed_equipment_no_options` | — |
| `raider` | `000000656` | 60 mm flying base | 75 (1st–3rd) / 85 (4th+) | `saved_equipment_options_reviewed` | `drukhari_raider_gun` |
| `ravager` | `000000665` | 60 mm flying base | 110 (+5 per Dark lance) | `saved_equipment_options_reviewed` | `drukhari_ravager_gun_1`, `drukhari_ravager_gun_2`, `drukhari_ravager_gun_3` |
| `razorwing-jetfighter` | `000000660` | 120×92 mm flying base (120 mm circular proxy) | 170 | `saved_equipment_options_reviewed` | `drukhari_razorwing_main_guns`, `drukhari_razorwing_nose_gun` |
| `reavers` | `000000658` | 32 mm flying base | 3: 75 / 85 (3rd+); 6: 150 / 160 (3rd+) | `saved_equipment_options_reviewed` | `drukhari_reavers_gear`, `drukhari_reavers_gun` |
| `scourges-with-heavy-weapons` | `000000662` | 32 mm | 110 (1st–2nd) / 120 (3rd+) (+5 per Dark lance or Haywire blaster) | `saved_equipment_options_reviewed` | `drukhari_scourges_hw_solarite`, `drukhari_scourges_hw_weapon` |
| `scourges-with-shardcarbines` | `000004157` | 32 mm | 75 (1st–2nd) / 85 (3rd+) | `saved_equipment_options_reviewed` | `drukhari_scourges_sc_solarite`, `drukhari_scourges_sc_weapon` |
| `succubus` | `000000639` | 25 mm | 50 | `fixed_equipment_no_options` | — |
| `talos` | `000000663` | 60 mm flying base | 1: 70 / 80 (3rd+); 2: 140 / 150 (3rd+) (+5 per Twin haywire blaster) | `saved_equipment_options_reviewed` | `drukhari_talos_arm_1`, `drukhari_talos_arm_2`, `drukhari_talos_ranged` |
| `venom` | `000000657` | 60 mm flying base | 65 (1st–3rd) / 75 (4th+) | `saved_equipment_options_reviewed` | `drukhari_venom_gun` |
| `voidraven-bomber` | `000000661` | 120×92 mm flying base (120 mm circular proxy) | 245 | `saved_equipment_options_reviewed` | `drukhari_voidraven_guns`, `drukhari_voidraven_missiles` |
| `wracks` | `000000650` | 25 mm | 5: 55; 8: 90; 10: 110 | `saved_equipment_options_reviewed` | `drukhari_wracks_acothyst_loadout`, `drukhari_wracks_warrior_loadout` |
| `wyches` | `000000646` | 25 mm | 10: 90 | `saved_equipment_options_reviewed` | `drukhari_wyches_hekatrix_melee`, `drukhari_wyches_hekatrix_pistol`, `drukhari_wyches_loadout` |

## Secondary Detachment Runtime (`9 / 9` non-Boarding-Actions detachments)

[drukhari_rules.gd](../../scripts/edition_11/drukhari_rules.gd) now marks all nine detachments supported and implements their rules, Enhancements and Stratagems:

- **Skysplinter Assault** — `Rain of Cruelty` (existing primary detachment).
- **Realspace Raiders** — `Alliance of Agony` (existing).
- **Reaper's Wager** — `Callous Competition` (Drukhari and Harlequins units compete over the wager for Hit/Wound re-rolls), 3 Enhancements and 6 Stratagems.
- **Spectacle of Spite** — `Combat Drugs` (one Combat Drug active for Wych Cult units each Command phase), 4 Enhancements and 6 Stratagems.
- **Covenite Coterie** — `Stitchflesh Abominations` (Haemonculus Covens units subtract 1 from high-Strength Wound rolls), 4 Enhancements and 6 Stratagems.
- **Kabalite Cartel** — `Murderous Agenda` (select a Contract and Contract unit for Kabal and Blades for Hire bonuses), 4 Enhancements and 6 Stratagems.
- **Exhibition of Slaughter** — `Exacting Cruelty` (Wych Cult melee attacks gain Lethal Hits against non-Monsters/Vehicles), 2 Enhancements and 3 Stratagems.
- **Kabalite Agonysts** — `Contracted Harvest` (Kabal and Blades for Hire ranged attacks gain Sustained Hits 1 against non-Monsters/Vehicles), 2 Enhancements and 3 Stratagems.
- **Tools of Torment** — `Darkest Artifice` (Cronos and Talos units subtract 1 from high-Strength Wound rolls), 2 Enhancements and 3 Stratagems.

All seven new detachment capabilities are registered in `capability_registry.json` with the `20261031T053336Z` source provenance and `tests_passed_local_targeted` validation status. [test_drukhari_secondary_detachments.gd](../../tests/test_drukhari_secondary_detachments.gd) covers the new rules and enhancement target restrictions; `test_drukhari.gd` and `test_m9_all_factions_secondary_detachments.gd` remain green. Effects that depend on placement, reserve arrival or per-attack allocation flows are exposed as documented stateful helpers rather than approximations.

## Rules & Verification Scope

- **Army & Detachment Support**: [drukhari_rules.gd](../../scripts/edition_11/drukhari_rules.gd) implements `Power from Pain` (`000008507` — Pain token pool, Command-phase + Haemonculus `Pain Adept` 4+ gain, enemy unit destruction / Talos `Torture Device` +2 / Battle-shock fail triggers, phase-gated Empower, and Cronos `Pain Engine` 4+ refund), all `9` non-Boarding Actions detachments, their Enhancements and Stratagems, `+5` Dark lance / Haywire blaster / Twin haywire blaster wargear surcharges, `Devious Mastermind` CP discount, `Shadowfield`, `Soul Trap`, `Thrilling Spectacle`, `Experimental Enhancements`, `10` active standard Leader links in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd), `Raider`/`Venom` `4th+` tiered pricing, and data-free `PreparedTraining` materialization covered by [test_drukhari.gd](../../tests/test_drukhari.gd).
- **Legality & Catalog Gates**: All 9 non-Boarding Actions Drukhari detachments are catalogued in [drukhari_rules.gd](../../scripts/edition_11/drukhari_rules.gd) and [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd), with all nine marked `supported: true`; Enhancement eligibility, Dedicated Transport ratios, and `4th+` copy pricing are enforced in [army_legality.gd](../../scripts/edition_11/army_legality.gd) and [implemented_army_catalog.gd](../../scripts/implemented_army_catalog.gd).
- **Known Limitations**: Uncosted Warhammer Legends `Urien Rakarth` (`000000642`) stays excluded, `Razorwing Jetfighter` and `Voidraven Bomber` (`120×92 mm`) use `120 mm` circular proxies, `ForceOrg.json` contains no Drukhari miniature meshes, and separate-machine LAN validation remains deferred.

## Datasheet unit abilities (Track A)

All `23` admitted standard Drukhari datasheets (`68` Datasheet/Wargear/Primarch ability rows, exposed as `65` unique capability slugs) now have a bounded Track A layer in [drukhari_unit_abilities.gd](../../scripts/edition_11/drukhari_unit_abilities.gd). Every slug is either wired to a `faction_registry.gd` combat/movement/defence hook or exposed as an explicit stateful helper for the interactive flow that owns its timing; `OWNERSHIP` / `FACTION_RULES_OWNED` records which slugs stay owned by the faction rules module so the same modifier is never applied twice. Effects remain bounded to their phase/turn flows; they do not claim full rules certification or army legality. Verified locally by [test_drukhari_datasheet_abilities.gd](../../tests/test_drukhari_datasheet_abilities.gd).
