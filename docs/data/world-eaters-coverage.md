# World Eaters Coverage (11th Edition App)

## Verified Snapshot Provenance

- **Faction**: World Eaters (`WE`, Source Book `000000210` — `World Eaters`, `App`, version `1.2` / errata `26.08.2026 0:00:00`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `df63e64b59a70fcbdcfb960ee627ec3ea3b6d1b085d26dd84a9ab27a90889eeb`
- **Scoped Catalog JSON SHA-256**: `e4bc61ba78b3a5fe06f65130681e67bdc1113162077ab9503669b0c51f95b5c0`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 175 | `46e3a49ef74f665a3506acd41c7d085fb0d4edefc0fad5fd9533bae46475bf26` |
| `Source.csv` | 214 | `00865f946bab2383adbbd3eedbd35c24ee0212b1e8501374206d527bb596eaae` |
| `Datasheets.csv` | 18222 | `b3a4f352a7fbf73ef8038a304a276ffc757d405d632dcdf50181b6069dd81dee` |
| `Datasheets_abilities.csv` | 18785 | `549ae3d514c6c0fd4b2a69405976f57094e3145153bf3a7824416c3f0cdc343c` |
| `Datasheets_keywords.csv` | 6953 | `6da7949433dd7b000e897b0ddf457ce22de80f3908401564d8b1278fa00664ba` |
| `Datasheets_models.csv` | 1982 | `08bbca8a6432697319284a33bfa4070663f6bb8688309a561066b03c570ea444` |
| `Datasheets_options.csv` | 6225 | `b0d3a92d13cfef8e21d08bed9a3acb29e0f85a75af436522e48875fee7759ec6` |
| `Datasheets_wargear.csv` | 9572 | `d9483d042294e607e32ee9441d48c506175b9b094dde7eaf9d44e34ade05c4c1` |
| `Datasheets_unit_composition.csv` | 1771 | `f82072954eba980f9aac7ee3aaab612ec032d3f2e626b8dd6b0c2f8f549d5bb8` |
| `Datasheets_models_cost.csv` | 3265 | `69796e113025500e8eebe0958db977a8269ddfa52792132095548fc7277aff36` |
| `Datasheets_stratagems.csv` | 18281 | `1e5f6b8daa9c28ca3598aaa340c519762cac28af119aefcd8b7d3263d42abea8` |
| `Datasheets_enhancements.csv` | 2433 | `b097f9c8689f57263bf98f65d42da5800a48f1dd86d441a67efd1997c3429ba5` |
| `Datasheets_detachment_abilities.csv` | 2702 | `4a0aaa765e7bf11d12432639bf377dc2390a6f44ecdff9e7e63bef6c995da904` |
| `Datasheets_leader.csv` | 247 | `bc79f2ed66da1429933840569f72e2b351896e3e88af82785d966d59331cb969` |
| `Stratagems.csv` | 85551 | `b458ca8fef1691935ed73b599b028fee1b31af98eb3de85e4f3568201b1c14b5` |
| `Abilities.csv` | 21864 | `3da9169230db4ae55b422a5a8816bf11c6cc96270cc4e80d6e841edf8f7d5204` |
| `Enhancements.csv` | 12576 | `7ca6ab90d710c037d6496e7fabe35bb8dda9dd032af0d3a8bc64a77dbdbff1f3` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 22824 | `4e8795e3eb23f26b3b5dec0e33d485547f2b873ae27ec893f805716c077e815c` |
| `Detachments.csv` | 12579 | `ea0a87203afd5718866e4d7c5954b9ae2ccab3eb7dfc91b2db9947cf0f1c1858` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`30 / 30` Self-Faction Standard Datasheets)

All `30` `WE` standard World Eaters datasheets from book `000000210` (`0` scoped structural findings) are admitted into the consolidated runtime catalog ([current_reference_world_eaters_profiles.gd](../../scripts/edition_11/current_reference_world_eaters_profiles.gd)), with `17` option-bearing saved-equipment schemas ([world_eaters_saved_equipment.gd](../../scripts/edition_11/world_eaters_saved_equipment.gd)) and `13` option-free fixed-loadout datasheets.

| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification |
| --- | --- | --- | --- | --- |
| `angron` | `000002621` | 100mm | 1: 330 | `fixed_equipment_no_options` |
| `chaos-predator-annihilator` | `000002637` | Use model | 1: 130 | 3rd+: 1: 140 | `saved_equipment_options_reviewed` |
| `chaos-predator-destructor` | `000002636` | Use model | 1: 130 | 3rd+: 1: 140 | `saved_equipment_options_reviewed` |
| `daemon-prince-of-khorne` | `000002624` | 60mm | 1: 200 | `fixed_equipment_no_options` |
| `daemon-prince-of-khorne-with-wings` | `000002757` | 60mm | 1: 170 | `fixed_equipment_no_options` |
| `eightbound` | `000002630` | 40mm | 3: 125; 6: 250 | 3rd+: 3: 140; 6: 265 | `fixed_equipment_no_options` |
| `exalted-eightbound` | `000002631` | 40mm | 3: 130; 6: 260 | 3rd+: 3: 145; 6: 275 | `fixed_equipment_no_options` |
| `forgefiend` | `000002638` | 120 x 92mm | 1: 140 | 3rd+: 1: 155 (+5 ectoplasma-cannon) | `saved_equipment_options_reviewed` |
| `goremongers` | `000004076` | 32mm | 8: 70 | `saved_equipment_options_reviewed` |
| `helbrute` | `000002632` | 60mm | 1: 120 | `saved_equipment_options_reviewed` |
| `jakhals` | `000002628` | 28.5mm | 10: 65; 20: 120 | `saved_equipment_options_reviewed` |
| `kh-rn-the-betrayer` | `000002622` | 40mm | 1: 115 | `fixed_equipment_no_options` |
| `khorne-berzerkers` | `000002627` | 32mm | 10: 170; 20: 330 | `saved_equipment_options_reviewed` |
| `khorne-lord-of-skulls` | `000002642` | Use model | 1: 505 | 2nd+: 1: 535 | `saved_equipment_options_reviewed` |
| `lord-invocatus` | `000002623` | 90 x 52mm | 1: 100 | `fixed_equipment_no_options` |
| `lord-on-juggernaut` | `000002625` | 90 x 52mm | 1: 95 | `fixed_equipment_no_options` |
| `master-of-executions` | `000002626` | 40mm | 1: 60 | `fixed_equipment_no_options` |
| `slaughterbound` | `000004103` | 50mm | 1: 90 | `fixed_equipment_no_options` |
| `world-eaters-bloodcrushers` | `000004107` | 90 x 52mm | 3: 95; 6: 190 | 3rd+: 3: 115; 6: 210 | `saved_equipment_options_reviewed` |
| `world-eaters-bloodletters` | `000004106` | 32mm | 10: 90 | `saved_equipment_options_reviewed` |
| `world-eaters-bloodthirster` | `000004105` | 120 x 92mm | 1: 320 | 3rd+: 1: 335 | `saved_equipment_options_reviewed` |
| `world-eaters-chaos-land-raider` | `000002634` | Use model | 1: 200 | 3rd+: 1: 220 | `saved_equipment_options_reviewed` |
| `world-eaters-chaos-rhino` | `000002640` | Use model | 1: 75 | 4th+: 1: 85 | `saved_equipment_options_reviewed` |
| `world-eaters-chaos-spawn` | `000002633` | 50mm | 2: 95 | `fixed_equipment_no_options` |
| `world-eaters-chaos-terminators` | `000002629` | 40mm | 5: 175; 10: 350 | 3rd+: 5: 185; 10: 360 | `saved_equipment_options_reviewed` |
| `world-eaters-defiler` | `000004207` | 160mm | 1: 270 | 2nd+: 1: 310 (+15 hades-lascannon, +15 heavy-reaper-autocannon) | `saved_equipment_options_reviewed` |
| `world-eaters-flesh-hounds` | `000004108` | 60 x 35.5mm | 5: 75; 10: 150 | `fixed_equipment_no_options` |
| `world-eaters-heldrake` | `000002641` | 120 x 92mm flying base | 1: 175 | `saved_equipment_options_reviewed` |
| `world-eaters-maulerfiend` | `000002639` | 120 x 92mm | 1: 140 | 3rd+: 1: 150 | `saved_equipment_options_reviewed` |
| `world-eaters-skarbrand` | `000004104` | 100mm | 1: 315 | `fixed_equipment_no_options` |

## Datasheet Unit-Ability Runtime (`30 / 30` sheets)

[world_eaters_unit_abilities.gd](../../scripts/edition_11/world_eaters_unit_abilities.gd) implements the non-core datasheet abilities for every standard World Eaters sheet in the verified snapshot. Combat/movement effects are wired through `FactionRegistry` hooks; timing-specific effects expose explicit helpers owned by their phase flow:

- **Combat hooks**: `hit_bonus`, `defender_hit_modifier`, `hit_reroll`, `wound_reroll`, `attacker_wound_modifier`, `free_damage_reroll`, `apply_weapon_bonuses` (Angron auras, Beacons of Rage, Savage Exaltation, Rend and Tear, Murderous Charge, Airborne Predator, Bloody Fury, Furious Onslaught, Blood-hungry Annihilator, A Worthy Skull, Punishing Suppression, Devoted to Destruction, Devastating Assault, Possessed Lord, Rage Embodied).
- **Movement/charge hooks**: `charge_modifier`, `can_reroll_advance`, `can_reroll_charge`, `charge_after_advance`, `move_bonus`, plus movement predicates (`can_move_through_enemies` equivalents) for Fire Riders, Aggressive Advance, To Slake its Rage, Murderlust, Scuttling Walker and Super-heavy War Engine.
- **Defence/aura hooks**: `feels_no_pain_for_unit` (Collar of Khorne), `leadership_override` (Daemonic Icon), `stratagem_cp_discount` / `consume_stratagem_cp_discount` (Direct the Slaughter), and Lone Operative / fight-eligibility helpers.
- **Interactive helpers**: Blessings extras (Idol of Blessed Blood, Icon of Khorne Bloodshed points, The Blood God's Favour), Reborn in Blood, Wrathful Presence, The Betrayer, Berzerker Frenzy, Rage Eternal, Possessed Lord, Frenzy, Blood Surge, Loping Speed, Bloody Stampede, Brass Stampede, Relentless Carnage, Swooping Predator, Hunters from the Warp, Unleash Wrath, Objective Ravaged and Meet Any Challenge.

All 55 datasheet ability keys are registered in `capability_registry.json` with the `20261031T053336Z` source provenance and `tests_passed_local_targeted` validation status. [test_world_eaters_datasheet_abilities.gd](../../tests/test_world_eaters_datasheet_abilities.gd) covers the positive/negative hook behavior and stateful helpers.

## Secondary Detachment Runtime (`8 / 8` non-Boarding-Actions detachments)

[world_eaters_rules.gd](../../scripts/edition_11/world_eaters_rules.gd) now marks all eight detachments supported and implements their rules, Enhancements and Stratagems:

- **Berzerker Warband** — `Relentless Rage` (+1 melee Attacks).
- **Vessels of Wrath** — `Wrath of Khorne` (Cleave 1 or +1 AP for non-Epic-Hero Characters).
- **Cult of Blood** — `Idols of Khorne`: one of Infinite Rage, Burning Wrath or Blessed Blood selected at the start of each Command phase, each once per battle; Jakhals and Goremongers gain Battleline.
- **Khorne Daemonkin** — `Blood Tithe`: gain points on 3+, spend 2/3/4/5 for Enraged Abjuration, Daemonic Rage, Boon of Blood or Might of Khorne; Blood Legions ally caps (`500`/`1000`/`1500`) and no Blood Legions Warlord.
- **Possessed Slaughterband** — `Brazen Fury`: Possessed units make a D6" surge move after an enemy Shooting phase destroys a model.
- **Goretrack Onslaught** — `Rush to the Fray`: a unit that disembarked gains +1 Charge and Lance until end of turn.
- **Brazen Engines** — `Rampaging Terrors`: Daemon Vehicles gain Terror of Khorne (engaged enemy Battle-shock at -1, once per phase).
- **Butchers of Khorne** — `Adamantine Avalanche`: start of Fight phase, one Blessing of Khorne is active for friendly Terminator Squads until end of phase.

All `20` Enhancements and `30` Stratagems for these detachments are registered with their snapshot IDs, costs, turns and phases. [test_world_eaters_secondary_detachments.gd](../../tests/test_world_eaters_secondary_detachments.gd) covers each rule and the target restrictions; `test_world_eaters.gd` and `test_m9_all_factions_secondary_detachments.gd` remain green.

## Rules & Verification Scope

- **Army & Detachment Support**: [world_eaters_rules.gd](../../scripts/edition_11/world_eaters_rules.gd) records all `8` non-Boarding Actions detachments in [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd) and implements all eight detachments, their Enhancements and Stratagems, faction rules, intra-slice leader bindings in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd), and data-free `PreparedTraining` materialization verified by [test_world_eaters.gd](../../tests/test_world_eaters.gd).
- **Exclusions & Known Limitations**: `external_identity_only_datasheet_ids` (`0`) stay excluded from selectable profiles, non-circular `Use model` / oval bases use exact/curated footprints in `data/edition_11/base_footprint_overrides.json`, and separate-machine LAN validation remains deferred. Blood Legions ally-point enforcement is exposed as a helper for the army-construction flow; it is not yet a hard muster gate.
