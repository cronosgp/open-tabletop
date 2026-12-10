# T'au Empire Coverage (11th Edition App)

## Verified Snapshot Provenance

- **Faction**: T'au Empire (`TAU`, Source Book `000000028` — `T’au Empire`, `App`, version `1.2` / errata `26.08.2026 0:00:00`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `b42383cfadbeb274762d93cea5a95e22ae7f63c6de499d70252ad1b953fb834d`
- **Scoped Catalog JSON SHA-256**: `be51d42b6d2a7966db1ecc345beccf86f85d72450e5903ff5fc9835409bfffd4`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 90 | `1cf270632a8d6f385d40315187e4d7dabf9d24717e6530e72857844aee1a754a` |
| `Source.csv` | 296 | `3d5fec6733a8e9a6d09bcd8681f36ef65cc4b39b82f1da093de4abc790e44151` |
| `Datasheets.csv` | 25373 | `2df4e2c095fcca51242439e9f8d55f1835c0b08c3e5abf45d20fc2de6bbf52b1` |
| `Datasheets_abilities.csv` | 23718 | `3ebe711170da75acaad4ebf7afb23d95d7804be7b5690b913d2940f18038f5e9` |
| `Datasheets_keywords.csv` | 6890 | `c22eab0cff60cf0d5a6f284ff218d031feb46d110434f04c5a686f3dcd6b8a2f` |
| `Datasheets_models.csv` | 2604 | `25a290b9f14e56cec42b118d82c7b4ce8a83d848ac0a784d659da93d9375f2c9` |
| `Datasheets_options.csv` | 10398 | `92f6e2f6431c9d6bd3fdcd128900526bcecc1c42038b6e828681cb760dd75fbc` |
| `Datasheets_wargear.csv` | 12345 | `123357a6c67599dd0da00d7e7220ffa3884ead326039ce898957012c17d7b970` |
| `Datasheets_unit_composition.csv` | 2222 | `8652dbcbcca4a24764ba4ec4edd03f9522e8854edd6477f205fb819f6425e936` |
| `Datasheets_models_cost.csv` | 4109 | `05b0346ce2a67875d0334851582b1705db303b3f3a2dcec808688e3719b45e35` |
| `Datasheets_stratagems.csv` | 24406 | `dae49f15ad71875e2e873531e81fbdc5753cda3d49dbcca0bcc5018e6513d2c0` |
| `Datasheets_enhancements.csv` | 2558 | `352c06811bdea4212a6f3c5b2aad5f41ab499f59ecf9e914324861c00fc87c5e` |
| `Datasheets_detachment_abilities.csv` | 3230 | `414adde4901bf75e5f383b90252ce8537879f52998dccad74a2548f63fb84456` |
| `Datasheets_leader.csv` | 621 | `a71a52b49876f4058c55dd6b00eb6879b021c7eef884a44fd2842f5007deb60f` |
| `Stratagems.csv` | 38841 | `53a6908885ab4cf076868996db45841ab9899ffff50d4bcd92bdc7cdff07a4bf` |
| `Abilities.csv` | 11520 | `93cc403c503c4e63ce5b30cc94095a3d8b3f3de6a04f780f6a433c0d6fe4dcff` |
| `Enhancements.csv` | 13884 | `a651bd7b054a1b28860eb9034e2771db4e99649bdd8256b8057942f09b9ba146` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 6203 | `70fe013698025365550a9c3dfaff48c8accba6a399b05e0d5449f4953498ad90` |
| `Detachments.csv` | 1372 | `7199088ad0fe78a5ec00cfe787f653d92a3cc106510852febe6c01ce75199be7` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`39 / 39` Self-Faction Standard Datasheets)

All `39` `TAU` standard T'au Empire datasheets from book `000000028` (`0` scoped structural findings) are admitted into the consolidated runtime catalog ([current_reference_tau_empire_profiles.gd](../../scripts/edition_11/current_reference_tau_empire_profiles.gd)), with `28` option-bearing saved-equipment schemas ([tau_empire_saved_equipment.gd](../../scripts/edition_11/tau_empire_saved_equipment.gd)) and `11` option-free fixed-loadout datasheets.

| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification |
| --- | --- | --- | --- | --- |
| `breacher-team` | `000000412` | 25mm | 10: 80 | `saved_equipment_options_reviewed` |
| `broadside-battlesuits` | `000000433` | 60mm | 1: 75; 2: 150; 3: 255 | 3rd+: 1: 95; 2: 170; 3: 275 (+5 high-yield-missile-pods) | `saved_equipment_options_reviewed` |
| `cadre-fireblade` | `000000405` | 25mm | 1: 50 | `saved_equipment_options_reviewed` |
| `commander-farsight` | `000000406` | 60mm | 1: 70 | `fixed_equipment_no_options` |
| `commander-in-coldstar-battlesuit` | `000000402` | 60mm | 1: 95 | `saved_equipment_options_reviewed` |
| `commander-in-enforcer-battlesuit` | `000001478` | 60mm | 1: 80 | `saved_equipment_options_reviewed` |
| `commander-shadowsun` | `000000407` | 50mm | 1: 100 | `fixed_equipment_no_options` |
| `crisis-fireknife-battlesuits` | `000003700` | 50mm | 3: 100 | 3rd+: 3: 110 (+5 missile-pod) | `saved_equipment_options_reviewed` |
| `crisis-starscythe-battlesuits` | `000003701` | 50mm | 3: 100 | 3rd+: 3: 110 (+5 tau-flamer) | `saved_equipment_options_reviewed` |
| `crisis-sunforge-battlesuits` | `000003699` | 50mm | 3: 125 | 3rd+: 3: 135 | `saved_equipment_options_reviewed` |
| `darkstrider` | `000000410` | 32mm | 1: 60 | `fixed_equipment_no_options` |
| `devilfish` | `000000424` | 60mm flying base | 1: 75 | 4th+: 1: 85 | `saved_equipment_options_reviewed` |
| `ethereal` | `000000404` | 40mm | 1: 50 | `saved_equipment_options_reviewed` |
| `firesight-team` | `000000428` | 40mm | 1: 55 | `fixed_equipment_no_options` |
| `ghostkeel-battlesuit` | `000000420` | 105 x 70mm | 1: 150 | 3rd+: 1: 165 (+15 cyclic-ion-raker) | `saved_equipment_options_reviewed` |
| `hammerhead-gunship` | `000000432` | 60mm flying base | 1: 150 | 3rd+: 1: 160 | `saved_equipment_options_reviewed` |
| `kroot-carnivores` | `000000413` | 28.5mm | 10: 65; 20: 130 | `saved_equipment_options_reviewed` |
| `kroot-farstalkers` | `000002588` | 28.5mm | 12: 75 | 3rd+: 12: 85 | `saved_equipment_options_reviewed` |
| `kroot-flesh-shaper` | `000003704` | 32mm | 1: 45 | `fixed_equipment_no_options` |
| `kroot-hounds` | `000000415` | 28.5mm | 5: 45; 10: 65 | `fixed_equipment_no_options` |
| `kroot-lone-spear` | `000003705` | 90 x 52mm | 1: 80 | `saved_equipment_options_reviewed` |
| `kroot-trail-shaper` | `000003702` | 32mm | 1: 50 | `fixed_equipment_no_options` |
| `kroot-war-shaper` | `000003703` | 32mm | 1: 60 | `saved_equipment_options_reviewed` |
| `krootox-rampagers` | `000003706` | 50mm | 3: 85; 6: 170 | 3rd+: 3: 95; 6: 180 | `fixed_equipment_no_options` |
| `krootox-riders` | `000000414` | 50mm | 1: 45; 2: 60; 3: 90 | `saved_equipment_options_reviewed` |
| `pathfinder-team` | `000000422` | 25mm | 10: 85 | 3rd+: 10: 100 (+5 ion-rifle) | `saved_equipment_options_reviewed` |
| `piranhas` | `000000423` | 60mm flying base | 1: 65; 2: 110; 3: 165 | 3rd+: 1: 75; 2: 120; 3: 175 | `saved_equipment_options_reviewed` |
| `razorshark-strike-fighter` | `000000425` | 120 x 92mm flying base | 1: 160 | `saved_equipment_options_reviewed` |
| `riptide-battlesuit` | `000000421` | 120 x 92mm | 1: 190 | 3rd+: 1: 220 (+25 ion-accelerator) | `saved_equipment_options_reviewed` |
| `sky-ray-gunship` | `000000430` | 60mm flying base | 1: 140 | `saved_equipment_options_reviewed` |
| `stealth-battlesuits` | `000000417` | 32mm | 5: 100 | 3rd+: 5: 110 | `saved_equipment_options_reviewed` |
| `stormsurge` | `000000434` | 170 x 109mm | 1: 375 | 2nd+: 1: 400 | `saved_equipment_options_reviewed` |
| `strike-team` | `000000411` | 25mm | 10: 70 | `saved_equipment_options_reviewed` |
| `sun-shark-bomber` | `000000426` | 120 x 92mm flying base | 1: 150 | `saved_equipment_options_reviewed` |
| `the-twin-lance` | `000004203` | 60mm | 2: 240 | `fixed_equipment_no_options` |
| `tidewall-droneport` | `000000435` | Use model | 1: 85 | `fixed_equipment_no_options` |
| `tidewall-gunrig` | `000000437` | Use model | 1: 90 | `fixed_equipment_no_options` |
| `tidewall-shieldline` | `000000436` | Use model | 1: 85; 2: 105 | `saved_equipment_options_reviewed` |
| `vespid-stingwings` | `000000427` | 28.5mm | 5: 70; 10: 115 | `saved_equipment_options_reviewed` |

## Datasheet Unit-Ability Runtime (`39 / 39` sheets)

[tau_empire_unit_abilities.gd](../../scripts/edition_11/tau_empire_unit_abilities.gd) implements the non-core datasheet layer for every T'au sheet. Observer/Spotted and Markerlight handling remains in [tau_empire_rules.gd](../../scripts/edition_11/tau_empire_rules.gd); the datasheet layer adds 74 ability slugs across commanders, battlesuits, vehicles, fortifications, Kroot auxiliaries and The Twin Lance. Visibility-dependent Tidewall Cover, per-roll ignores, once-per-selection re-rolls, deployment windows and optional wargear that the saved-equipment adapter does not yet carry are exposed as explicit helpers rather than approximated.

All 71 T'au-specific ability keys are registered in `capability_registry.json` with the `20261031T053336Z` source provenance; [test_tau_empire_datasheet_abilities.gd](../../tests/test_tau_empire_datasheet_abilities.gd) covers representative positive/negative cases.

## Secondary Detachment Runtime (`7 / 7` non-Boarding-Actions detachments)

[tau_empire_rules.gd](../../scripts/edition_11/tau_empire_rules.gd) now marks all seven detachments supported and implements their rules, Enhancements and Stratagems:

- **Kauyon** — `Patient Hunter` (rounds 3–5 Sustained Hits 1; Guided ignores BS/Hit modifiers).
- **Mont'ka** — `Killing Blow` (rounds 1–3 Assault; Guided Lethal Hits).
- **Retaliation Cadre** — `Bonded Heroes` (Battlesuit ranged attacks within 12" gain +1 S and within 8" gain +1 AP), 4 Enhancements and 6 Stratagems.
- **Kroot Hunting Pack** — `Hunter's Instincts` (+1 Hit below Starting Strength, +1 Wound below Half-strength) and `Skirmish Fighters` (6+ melee / 5+ ranged invulnerable saves), 4 Enhancements and 6 Stratagems.
- **Auxiliary Cadre** — `Integrated Command Structure` (Kroot/Vespid prey-marking for +3" detection; Ghostkeel/Stealth Battlesuits preserve hidden status), 2 Enhancements and 3 Stratagems.
- **Experimental Prototype Cadre** — `Superior Craftsmanship` (+6" range for Battlesuit Character ranged attacks), 3 Enhancements and 1 Stratagem.
- **Advanced Acquisition Cadre** — `Expert Fieldcraft` (Pathfinder Team/Stealth Battlesuits shooting does not prevent being hidden), 2 Enhancements and 3 Stratagems.

[test_tau_empire_secondary_detachments.gd](../../tests/test_tau_empire_secondary_detachments.gd) covers the new rules and enhancement target restrictions; `test_tau_empire.gd` and `test_m9_all_factions_secondary_detachments.gd` remain green.

## Rules & Verification Scope

- **Army & Detachment Support**: [tau_empire_rules.gd](../../scripts/edition_11/tau_empire_rules.gd) records all `7` non-Boarding Actions detachments in [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd) and implements all seven detachments, their Enhancements and Stratagems, faction rules, intra-slice leader bindings in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd), and data-free `PreparedTraining` materialization verified by [test_tau_empire.gd](../../tests/test_tau_empire.gd).
- **Exclusions & Known Limitations**: `external_identity_only_datasheet_ids` (`2`) stay excluded from selectable profiles, non-circular `Use model` / oval bases use exact/curated footprints in `data/edition_11/base_footprint_overrides.json`, and separate-machine LAN validation remains deferred. Detection-range and hidden-status helpers are exposed for the owning visibility flow; Legends/Forge World content is out of current scope by user decision.
