# Leagues of Votann Coverage (11th Edition Faction Pack v1.2)

## Verified Snapshot Provenance

- **Faction**: Leagues of Votann (`LoV`, Source Book `000000203` — `Leagues of Votann`, `Faction Pack v1.2`, errata date `14.10.2026`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `7c25aa71c29b35f1ca641cf95897559a0da2e99390d4b80fac4da15c20cac3f0`
- **Scoped Catalog JSON SHA-256**: `4137087c3a2c51290829c8979614733c8fa86d058c7e15a48e85130a2ad9e94e`
- **Runtime Profile Digest**: `1de881e727540391c271707ed28aa0421c77ff9992e86eee84acc66c0915925a`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 100 | `9bff7e597a73fc23f822c7dc85c911dbd29d3e3cf7675f7e65b5ddf71b285827` |
| `Source.csv` | 239 | `7ccb7bcc8316289269c5d20deefbdfbc154dced2a16fa2b023351fcc11ec28aa` |
| `Datasheets.csv` | 15734 | `70d7e49ed070f9808aa7c9de96ba85f5d0b638d5cc3d9a47a59763571b7ff149` |
| `Datasheets_abilities.csv` | 13734 | `d97d8b8bf450a7eacce11544b6b61c29e41731ac6637c3f81d0ff3561501a9cf` |
| `Datasheets_keywords.csv` | 3647 | `5be00618a69340f48d7b435c84f86015449920e696b7d8cb5aa139f3f7525bd3` |
| `Datasheets_models.csv` | 1470 | `daddafa45c0156e551abe379c6d942083b0fc492fd68d5aa7a264c62084647d9` |
| `Datasheets_options.csv` | 5386 | `6652c9fed1fe9f32230f34a299fca5b03975eac0ad0a45cbb96375d9d91851a2` |
| `Datasheets_wargear.csv` | 7546 | `6651d4275716d62a84d40194908e8cf01a68751777e2eeced09ea7f3bdcc60a8` |
| `Datasheets_unit_composition.csv` | 1200 | `275ce50d6bb8ea34afc85654a81230da57f65f7770322996eada2840e19beac9` |
| `Datasheets_models_cost.csv` | 2296 | `d0ded8e86118882fcec2ad2be042591412e2d8361ad0af761e9ddf20a387ec64` |
| `Datasheets_stratagems.csv` | 19906 | `c13a01b7e83c89537da66112d3d202a74b2f26fe9ed9721244f870ddcf659cf7` |
| `Datasheets_enhancements.csv` | 3383 | `03919f3234bde0536435a2345ddb47b3431bce99b2ecf4eb5399e7a1fe18c828` |
| `Datasheets_detachment_abilities.csv` | 3032 | `b5e01576178722514170e3ccbc8fdb5546abd6dba7553c0604f557a936b60a87` |
| `Datasheets_leader.csv` | 269 | `841e4bb852af38c75a4bc2ce5fc5e9382a666fc6e6da187059c2d39711e2261b` |
| `Stratagems.csv` | 53030 | `85c1bbafcac2f09588482135e8149fcc43a1a2bcbbf6b669f2326a7d74e6a11c` |
| `Abilities.csv` | 13839 | `8e0b308875accd8d1c9204f2c95e20fc52eb484021553aa66ffaa927b0462ebe` |
| `Enhancements.csv` | 20094 | `4f79ba111052c99614a37d03238c7bb3e43bb0cea6c3e2a4b0bf64a94755487c` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 8383 | `1c53d21e72e3c35ca8f46a5fb952b38949d6f2313e3fcdc60a89c0a6998be40d` |
| `Detachments.csv` | 8659 | `6f2bc61e61d1d6b0fde6609fd004845dc66c0dddb89840bc23b407b7624aef56` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`22 / 22` Datasheets)

All `22` Faction Pack v1.2 Leagues of Votann datasheets from book `000000203` (`0` scoped structural findings) are admitted into the consolidated runtime catalog ([current_reference_votann_profiles.gd](../../scripts/edition_11/current_reference_votann_profiles.gd)), with `16` saved-equipment schemas ([votann_saved_equipment.gd](../../scripts/edition_11/votann_saved_equipment.gd), covering all 16 sheets with `Datasheets_options.csv` rows, including `berehk-stornbrow`'s single `"None"` row) and `6` option-free fixed-loadout datasheets (`arkanyst-evaluator`, `brokhyr-iron-master`, `buri-aegnirssen`, `grimnyr`, `memnyr-strategist`, `uthar-the-destined`).

| Datasheet | ID | Base | Points (Copy Tiers) | Option Classification | Saved Equipment Fields |
| --- | --- | --- | --- | --- | --- |
| `arkanyst-evaluator` | `000004142` | 32 mm | 70 | `fixed_equipment_no_options` | — |
| `berehk-stornbrow` | `000004201` | 40 mm | 85 | `saved_equipment_options_reviewed` | `lov_berehk_loadout` |
| `brokhyr-iron-master` | `000002597` | 32 mm / 28.5 mm Assistant / 25 mm E-COGs | 70 (5 models) | `fixed_equipment_no_options` | — |
| `brokhyr-thunderkyn` | `000002603` | 40 mm | 3: 80 / 90 (3rd+); 6: 170 / 180 (3rd+) | `saved_equipment_options_reviewed` | `lov_thunderkyn_weapon` |
| `buri-aegnirssen` | `000004140` | 40 mm | 85 | `fixed_equipment_no_options` | — |
| `cthonian-beserks` | `000002600` | 28.5 mm (50 mm mole grenade launcher) | 5: 90; 10: 180 | `saved_equipment_options_reviewed` | `lov_beserks_base_melee`, `lov_beserks_mole_launchers`, `lov_beserks_twin_gauntlets` |
| `cthonian-earthshakers` | `000004145` | 80 mm | 100 (2 models) | `saved_equipment_options_reviewed` | `lov_earthshakers_ordnance` |
| `einhyr-champion` | `000002595` | 40 mm | 65 | `saved_equipment_options_reviewed` | `lov_einhyr_champion_crest`, `lov_einhyr_champion_melee` |
| `einhyr-hearthguard` | `000002599` | 32 mm | 5: 130 / 140 (3rd+); 10: 270 / 280 (3rd+) | `saved_equipment_options_reviewed` | `lov_hearthguard_hesyr_crest`, `lov_hearthguard_hesyr_melee`, `lov_hearthguard_melee`, `lov_hearthguard_ranged` |
| `grimnyr` | `000002596` | 40 mm / 25 mm CORVs | 65 (3 models) | `fixed_equipment_no_options` | — |
| `hearthkyn-warriors` | `000002598` | 28.5 mm | 90 (10 models) | `saved_equipment_options_reviewed` | `lov_warriors_theyn_melee`, `lov_warriors_theyn_ranged`, `lov_warriors_warrior_loadout` |
| `hekaton-land-fortress` | `000002604` | Use model (60 mm circular proxy) | 250 (1st) / 270 (2nd+) | `saved_equipment_options_reviewed` | `lov_hekaton_main`, `lov_hekaton_scanner`, `lov_hekaton_sponsons` |
| `hernkyn-pioneers` | `000002601` | 90×52 mm (90 mm circular proxy) | 3: 85 / 95 (3rd+); 6: 170 / 180 (3rd+) | `saved_equipment_options_reviewed` | `lov_pioneers_special`, `lov_pioneers_wargear` |
| `hernkyn-yaegirs` | `000003710` | 28.5 mm | 90 (10 models) | `saved_equipment_options_reviewed` | `lov_yaegirs_apm_launcher`, `lov_yaegirs_magna_coil_rifle`, `lov_yaegirs_squad_loadout` |
| `ironkin-steeljacks-with-heavy-volkanite-disintegrators` | `000004143` | 40 mm | 3: 80 / 90 (3rd+); 6: 170 / 180 (3rd+) | `saved_equipment_options_reviewed` | `lov_steeljacks_volkanite_theyn` |
| `ironkin-steeljacks-with-melee-weapons` | `000004144` | 40 mm | 3: 75 / 85 (3rd+); 6: 150 / 160 (3rd+) | `saved_equipment_options_reviewed` | `lov_steeljacks_melee_weapon` |
| `kahl` | `000002594` | 40 mm | 65 | `saved_equipment_options_reviewed` | `lov_kahl_crest`, `lov_kahl_melee`, `lov_kahl_ranged` |
| `kapricus-carrier` | `000004147` | 105×70 mm (105 mm circular proxy) | 70 (1st–3rd) / 80 (4th+) | `saved_equipment_options_reviewed` | `lov_kapricus_smoke` |
| `kapricus-defenders` | `000004146` | 105×70 mm (105 mm circular proxy) | 1: 75 / 95 (3rd+); 2: 150 / 170 (3rd+) | `saved_equipment_options_reviewed` | `lov_defenders_smoke`, `lov_defenders_weapon` |
| `memnyr-strategist` | `000004141` | 32 mm | 45 | `fixed_equipment_no_options` | — |
| `sagitaur` | `000002602` | Use model (60 mm circular proxy) | 85 (1st–3rd) / 95 (4th+) | `saved_equipment_options_reviewed` | `lov_sagitaur_main` |
| `uthar-the-destined` | `000002593` | 40 mm | 100 | `fixed_equipment_no_options` | — |

## Rules & Verification Scope

- **Army & Detachment Support**: [votann_rules.gd](../../scripts/edition_11/votann_rules.gd) implements `Prioritised Efficiency` (`000010432`, Yield Points pool and end-of-own-Command-phase `Hostile Acquisition` vs. >= 7 YP `Fortify Takeover` switching), `Needgaârd Oathband` (`000001096`, `2 DP`, `Purge the Foe` disposition, `Martial Leverage` `000010434`) and `Hearthband` (`000001001`), plus `Conversion` (4+ Critical Hit at >12"), `Overcharge` (-2 Hazardous modifier), `Grimnyr` CORVs & `Brôkhyr Iron-master` E-COGs retinue cleanup, `11` Leader links in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd), `Sagitaur` / `Kapricus Carrier` `4th+` tiered pricing, and data-free `PreparedTraining` materialization covered by [test_leagues_of_votann.gd](../../tests/test_leagues_of_votann.gd). [votann_secondary_detachments.gd](../../scripts/edition_11/votann_secondary_detachments.gd) adds the eight remaining standard detachments - `Persecution Prospect` (`000001097`), `Dêlve Assault Shift` (`000001098`), `Brandfast Oathband` (`000001099`), `Hearthfyre Arsenal` (`000001100`), `Mercenary Oathband` (`000001137`), `Armoured Trailblazers` (`000001194`), `Farseekers` (`000001195`) and `Hearthguard Covenant` (`000001196`) - together with all `34` Enhancements and `51` Stratagems. `Hearthguard Covenant`'s reused names are disambiguated with `hearthguard-covenant-*` keys while preserving their distinct source IDs and stricter `KÂHL`-only `Ironskein`; `Dêlve Assault Shift` grants `CTHONIAN BESERKS` `BATTLELINE`; `Mercenary Oathband` replaces the default efficiency mode with its 3YP `Ruthless Reinvestment` switch. Verified by [test_votann_secondary_detachments.gd](../../tests/test_votann_secondary_detachments.gd).
- **Legality & Catalog Gates**: All `10 / 10` non-Boarding Actions Votann detachments are supported in [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd); `iron-ambassador` bearer checks, `Hearthguard Covenant`'s `KÂHL`-only `Ironskein`, `Dêlve Assault Shift`'s `CTHONIAN BESERKS` Battleline copy cap and `4th+` copy tiers are enforced in [army_legality.gd](../../scripts/edition_11/army_legality.gd), [army_capabilities.gd](../../scripts/edition_11/army_capabilities.gd) and [implemented_army_catalog.gd](../../scripts/implemented_army_catalog.gd).
- **Known Limitations**: The `2` Boarding Actions detachments (`Void Salvagers`, `Hearthfire Strike`) remain excluded; `Use model` / oval bases use circular proxies (`60 mm`, `90 mm`, `105 mm`); stratagem and Yield Point effects are bounded to their phase/turn flows; `ForceOrg.json` contains no Leagues of Votann miniature meshes; full roster legality and separate-machine LAN validation remain deferred.

## Datasheet unit abilities (Track A)

All `22` admitted standard Leagues of Votann datasheets (`51` Datasheet/Wargear/Primarch ability rows, exposed as `43` unique capability slugs) now have a bounded Track A layer in [votann_unit_abilities.gd](../../scripts/edition_11/votann_unit_abilities.gd). Every slug is either wired to a `faction_registry.gd` combat/movement/defence hook or exposed as an explicit stateful helper for the interactive flow that owns its timing; `OWNERSHIP` / `FACTION_RULES_OWNED` records which slugs stay owned by the faction rules module so the same modifier is never applied twice. Effects remain bounded to their phase/turn flows; they do not claim full rules certification or army legality. Verified locally by [test_votann_datasheet_abilities.gd](../../tests/test_votann_datasheet_abilities.gd).
