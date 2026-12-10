# Grey Knights Coverage (11th Edition App v1.1)

## Verified Snapshot Provenance

- **Faction**: Grey Knights (`GK`, Source Book `000000013` — `Grey Knights`, `App v1.1`, errata date `22.07.2026`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `442b1a0753bf76fbdb2dcd8edad30431249bb9234024f473c8ce5f7998467fca`
- **Scoped Catalog JSON SHA-256**: `b15fd9663dfbd92edb589955e64723e218eac53c6237e4d6c115642b555c91fa`
- **Runtime Profile Digest**: `d0b26e586ab1c50f7d481fc1da24835ccf92f6e7de8001adf4baf785307606cc`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 89 | `f75c6b0b07428d6d100aa7bfc3fde2fc7f13372cdceea126c4b76ac178ea9e55` |
| `Source.csv` | 313 | `98f7705db1a8cbded7598cc08a1b8df2940ac617ed6df1ff8efde5f6330cadf9` |
| `Datasheets.csv` | 16880 | `02e95fe45a80762bbd79018934d6b49b803874c1a39c728695f99aad0ba03420` |
| `Datasheets_abilities.csv` | 11612 | `98c030a178c5197cd14730c0cb80914c08e573691d47ce985dcdb0d441760abb` |
| `Datasheets_keywords.csv` | 5395 | `2ee0ba2244a122903b41557f9ec5b9e163b5bd5f47f90286ea3a1c386cf4f0f4` |
| `Datasheets_models.csv` | 1683 | `674c6535e250c64dc11e0602bbdf0e2bf857bc0632da2bf5108db6c6de8bea74` |
| `Datasheets_options.csv` | 6645 | `5688fb9f77aee4646166f3e34aaf60c58cfdb35cf934293e54d422a28c577797` |
| `Datasheets_wargear.csv` | 10145 | `80acbfe9c97709bcc0e70d123f36c75e78e64f1761bc9a699f59a9c6d1ad1eff` |
| `Datasheets_unit_composition.csv` | 1195 | `25963867328073d559def13da710add023b62dd3b1c7c61769098bc4e1c8f2ff` |
| `Datasheets_models_cost.csv` | 3340 | `6240ca42a8d9718050141f51a344d6c278df2e94355407e361e914ce40242019` |
| `Datasheets_stratagems.csv` | 22606 | `17bd5c1a9d477534ee73665823bd5eba22b41823c9bf27b42286089f0fb0788c` |
| `Datasheets_enhancements.csv` | 5033 | `e4b79892dbe593691b07a2e220d58b0c80747d9da9c37ed3e56522ddb52bcfaa` |
| `Datasheets_detachment_abilities.csv` | 3142 | `8fdf37bd3fc806eb8528444e9dacfae1760cc84ec344d5f033299fb47f07b684` |
| `Datasheets_leader.csv` | 467 | `88988db1ebaa9adbd392c9a1c748541015b939c3719a5f83d8a1c21bdfc0ac88` |
| `Stratagems.csv` | 45225 | `e19dfa193ded6099c0a17837facb3f4c3c33b7b1824279932e93c810ac80af5d` |
| `Abilities.csv` | 11145 | `27b8a4cdd8b8fa4ed9a9a7b66a4f3968257b8a721da4c9a1b0fea2bb93616a3a` |
| `Enhancements.csv` | 16651 | `0fe732e340b89d4743900351f141fe36246359cfa638d0c83336eba94fbedf52` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 7390 | `0fd361951033199c30944f1716587ff0c1ac187dcdeb7321592054c30670320b` |
| `Detachments.csv` | 7591 | `504ceb5052227e05285d717a29883506c2e1425e94bacd6f76ef6b7623c6e53e` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`25 / 25` Standard Datasheets)

All `25` App v1.1 standard Grey Knights datasheets from book `000000013` (`0` scoped structural findings) are admitted into the consolidated runtime catalog ([current_reference_grey_knights_profiles.gd](../../scripts/edition_11/current_reference_grey_knights_profiles.gd), bringing total admitted profiles to `430` at commit `34def6b`), with `20` saved-equipment schemas ([grey_knights_saved_equipment.gd](../../scripts/edition_11/grey_knights_saved_equipment.gd), covering all `42` `Datasheets_options.csv` rows) and `5` option-free fixed-loadout datasheets (`brotherhood-champion`, `brotherhood-chaplain`, `brotherhood-techmarine`, `castellan-crowe`, `grand-master-voldus`). Eight shared Imperial vehicle/walker identities use prefixed `grey-knights-*` canonical slugs (`grey-knights-land-raider`, `grey-knights-land-raider-crusader`, `grey-knights-land-raider-redeemer`, `grey-knights-razorback`, `grey-knights-rhino`, `grey-knights-venerable-dreadnought`, `grey-knights-stormhawk-interceptor`, `grey-knights-stormtalon-gunship`, with unprefixed alias mapping in `ArmyCapabilities.canonical_id`) so Space Marines colliding profiles remain untouched. Two uncosted Warhammer Legends sheets (`Kaldor Draigo` `000000373` and `Brother-captain Stern` `000000377`, source book `000000364`) appear as `external_identity_only` in the slice and stay excluded from selectable profiles.

| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification | Saved Equipment Fields |
| --- | --- | --- | --- | --- | --- |
| `brother-captain` | `000000376` | 40 mm | 100 | `saved_equipment_options_reviewed` | `gk_brother_captain_ranged` |
| `brotherhood-champion` | `000000379` | 32 mm | 75 | `fixed_equipment_no_options` | — |
| `brotherhood-chaplain` | `000001362` | 40 mm | 70 | `fixed_equipment_no_options` | — |
| `brotherhood-librarian` | `000001361` | 40 mm | 95 (1st) / 105 (2nd+) | `saved_equipment_options_reviewed` | `gk_librarian_combi_slot` |
| `brotherhood-techmarine` | `000000399` | 40 mm | 75 | `fixed_equipment_no_options` | — |
| `brotherhood-terminator-squad` | `000000382` | 40 mm | 4: 150; 5: 185; 8: 315; 10: 380 (+5 per Psycannon) | `saved_equipment_options_reviewed` | `gk_terminator_loadout` |
| `castellan-crowe` | `000000380` | 40 mm | 105 | `fixed_equipment_no_options` | — |
| `grand-master` | `000000375` | 40 mm | 100 | `saved_equipment_options_reviewed` | `gk_grand_master_ranged` |
| `grand-master-in-nemesis-dreadknight` | `000001360` | 120×92 mm (120 mm circular proxy) | 210 (1st–2nd) / 225 (3rd+) (+15 per Heavy psycannon or Sublimator) | `saved_equipment_options_reviewed` | `gk_gmndk_fragstorm`, `gk_gmndk_melee`, `gk_gmndk_ranged` |
| `grand-master-voldus` | `000000374` | 40 mm | 130 | `fixed_equipment_no_options` | — |
| `grey-knights-land-raider` | `000000391` | Use model (150 mm circular proxy) | 220 (1st–2nd) / 240 (3rd+) | `saved_equipment_options_reviewed` | `gk_lr_hunter_killer_missile`, `gk_lr_multi_melta`, `gk_lr_storm_bolter` |
| `grey-knights-land-raider-crusader` | `000000392` | Use model (150 mm circular proxy) | 220 (1st–2nd) / 240 (3rd+) | `saved_equipment_options_reviewed` | `gk_lrc_hunter_killer_missile`, `gk_lrc_multi_melta`, `gk_lrc_storm_bolter` |
| `grey-knights-land-raider-redeemer` | `000000393` | Use model (150 mm circular proxy) | 260 (1st–2nd) / 280 (3rd+) | `saved_equipment_options_reviewed` | `gk_lrr_hunter_killer_missile`, `gk_lrr_multi_melta`, `gk_lrr_storm_bolter` |
| `grey-knights-razorback` | `000000395` | Use model (120 mm circular proxy) | 75 (1st–3rd) / 85 (4th+) | `saved_equipment_options_reviewed` | `gk_razorback_hunter_killer_missile`, `gk_razorback_primary`, `gk_razorback_storm_bolter` |
| `grey-knights-rhino` | `000000396` | Use model (120 mm circular proxy) | 70 (1st–3rd) / 80 (4th+) | `saved_equipment_options_reviewed` | `gk_rhino_additional_storm_bolter`, `gk_rhino_hunter_killer_missile` |
| `grey-knights-stormhawk-interceptor` | `000001363` | 120×92 mm flying base (120 mm circular proxy) | 160 | `saved_equipment_options_reviewed` | `gk_stormhawk_missile`, `gk_stormhawk_primary` |
| `grey-knights-stormtalon-gunship` | `000001364` | 120×92 mm flying base (120 mm circular proxy) | 170 | `saved_equipment_options_reviewed` | `gk_stormtalon_missile` |
| `grey-knights-venerable-dreadnought` | `000000400` | 60 mm | 130 (1st–2nd) / 140 (3rd+) | `saved_equipment_options_reviewed` | `gk_ven_dread_primary`, `gk_ven_dread_secondary` |
| `interceptor-squad` | `000000387` | 32 mm | 5: 135 / 145 (3rd+); 10: 270 / 280 (3rd+) | `saved_equipment_options_reviewed` | `gk_interceptor_loadout` |
| `nemesis-dreadknight` | `000000389` | 120×92 mm (120 mm circular proxy) | 205 (1st–2nd) / 220 (3rd+) (+15 per Heavy psycannon) | `saved_equipment_options_reviewed` | `gk_dreadknight_melee`, `gk_dreadknight_ranged` |
| `paladin-squad` | `000000384` | 40 mm | 4: 185 / 225 (3rd+); 5: 230 / 270 (3rd+); 8: 385 / 425 (3rd+); 10: 490 / 530 (3rd+) (+5 per Psycannon) | `saved_equipment_options_reviewed` | `gk_paladin_loadout` |
| `purgation-squad` | `000000388` | 32 mm | 5: 115 / 125 (3rd+); 10: 230 / 240 (3rd+) (+5 per Psycannon) | `saved_equipment_options_reviewed` | `gk_purgation_loadout` |
| `purifier-squad` | `000000383` | 32 mm | 5: 145 / 155 (3rd+); 10: 290 / 300 (3rd+) | `saved_equipment_options_reviewed` | `gk_purifier_loadout` |
| `stormraven-gunship` | `000000398` | 120×92 mm flying base (120 mm circular proxy) | 280 (1st) / 300 (2nd+) (+10 per Hurricane bolter) | `saved_equipment_options_reviewed` | `gk_stormraven_assault_slot`, `gk_stormraven_hurricane_bolters`, `gk_stormraven_typhoon_slot` |
| `strike-squad` | `000000381` | 32 mm | 5: 125; 10: 250 | `saved_equipment_options_reviewed` | `gk_strike_loadout` |

## Secondary Detachment Runtime (`9 / 9` non-Boarding-Actions detachments)

[grey_knights_rules.gd](../../scripts/edition_11/grey_knights_rules.gd) now marks all nine detachments supported and implements their rules, Enhancements and Stratagems:

- **Brotherhood Strike** — `Fury of Titan` (existing primary detachment).
- **Warpbane Task Force** — `Hallowed Ground` (existing).
- **Hallowed Conclave** — `Duty Before All` (Grey Knights Terminators can shoot and charge after Fall Back), 4 Enhancements and 6 Stratagems.
- **Banishers** — `Channelled Force` (a Leadership test when selected to fight grants Sustained Hits or Lethal Hits to psychic melee weapons), 4 Enhancements and 6 Stratagems.
- **Sanctic Spearhead** — `Mailed Fist` (Grey Knights Vehicles Advance a fixed 6" and gain Assault), 4 Enhancements and 6 Stratagems.
- **Augurium Task Force** — `Prescient Redeployment` (from the second battle round a unit can be returned to Strategic Reserves), 4 Enhancements and 6 Stratagems.
- **Argent Assault** — `Dauntless Champions` (Paladin Squads gain +1 to wound when their Strength is lower than the target's Toughness), 2 Enhancements and 3 Stratagems.
- **Fires of Purgation** — `Searing Soulflame` (Purgation Squads impose -1 on Battle-shock rolls when pinning targets), 2 Enhancements and 3 Stratagems.
- **Immaterial Interdiction** — `Echojump` (Interceptor Squads can surge after shooting), 2 Enhancements and 3 Stratagems.

All seven new detachment capabilities are registered in `capability_registry.json` with the `20261031T053336Z` source provenance and `tests_passed_local_targeted` validation status. [test_grey_knights_secondary_detachments.gd](../../tests/test_grey_knights_secondary_detachments.gd) covers the new rules and enhancement target restrictions; `test_grey_knights.gd` and `test_m9_all_factions_secondary_detachments.gd` remain green. Effects that depend on placement, reserve arrival or per-attack allocation flows are exposed as documented stateful helpers rather than approximations.

## Rules & Verification Scope

- **Army & Detachment Support**: [grey_knights_rules.gd](../../scripts/edition_11/grey_knights_rules.gd) implements `Gate of Infinity` (`000010345` — `2/3/4` units by battle size plus `Tome of Forbidden Ways` `+1` limit, end-of-opponent-Fight-phase Strategic Reserves pickup and Round 1 ingress allowance), all `9` non-Boarding Actions detachments, their Enhancements and Stratagems, wargear surcharges (`+5` Psycannon on Brotherhood Terminator Squad / Paladin Squad / Purgation Squad, `+15` Heavy psycannon on Nemesis Dreadknight / Grand Master in Nemesis Dreadknight, `+15` Sublimator on GMNDK, `+10` Hurricane bolter on Stormraven Gunship), `Brotherhood Techmarine` `Blessing of the Omnissiah` / `Guardians of the Machine` / 12" `Lone Operative`, `Brotherhood Librarian` `Sanctic Hood` (4+ Psychic FNP) / `Haloed in Soulfire` 18", `Brotherhood Chaplain` `Zealous Path` / `Litanies of Sanctity`, `Castellan Crowe` `+1` `Purifying Flame` attacks, `Grand Master` `Might of Titan` / `Warrior Strategist`, `Voldus` `Sanctuary` / `Hammer Aflame`, `Terminator`/`Paladin` `Ancient's Banner` / `Apothecary's Narthecium`, `GMNDK` `Surge of Wrath`, `Stormraven` `Armoured Resilience`, `16` standard Leader links in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd) (`0` Support attachments), `Razorback`/`Rhino` `4th+` copy tiers, and data-free `PreparedTraining` materialization covered by [test_grey_knights.gd](../../tests/test_grey_knights.gd).
- **Legality & Catalog Gates**: All `9` non-Boarding Actions Grey Knights detachments (excluding Boarding Actions `Void Purge Force` and `Baneslayer Strike`) are catalogued in [grey_knights_rules.gd](../../scripts/edition_11/grey_knights_rules.gd) and [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd), with all nine marked `supported: true`; `grey-knights-*` slug disambiguation, Legends exclusion (`000000373`, `000000377`), Enhancement eligibility, and `4th+` copy tiers are enforced in [army_legality.gd](../../scripts/edition_11/army_legality.gd), [army_capabilities.gd](../../scripts/edition_11/army_capabilities.gd), and [implemented_army_catalog.gd](../../scripts/implemented_army_catalog.gd).
- **Known Limitations**: Uncosted Warhammer Legends `Kaldor Draigo` (`000000373`) and `Brother-captain Stern` (`000000377`) stay excluded, Allies remain unsupported (`allow_allies: false`), `Use model` and `120×92 mm` bases (`Land Raider` variants 150 mm; `Razorback`/`Rhino`/Dreadknight/flyer variants 120 mm) use circular proxies, `ForceOrg.json` contains no Grey Knights miniature meshes, and separate-machine LAN validation remains deferred.

## Datasheet unit abilities (Track A)

All `25` admitted standard Grey Knights datasheets (`39` Datasheet/Wargear/Primarch ability rows, exposed as `34` unique capability slugs) now have a bounded Track A layer in [grey_knights_unit_abilities.gd](../../scripts/edition_11/grey_knights_unit_abilities.gd). Every slug is either wired to a `faction_registry.gd` combat/movement/defence hook or exposed as an explicit stateful helper for the interactive flow that owns its timing; `OWNERSHIP` / `FACTION_RULES_OWNED` records which slugs stay owned by the faction rules module so the same modifier is never applied twice. Effects remain bounded to their phase/turn flows; they do not claim full rules certification or army legality. Verified locally by [test_grey_knights_datasheet_abilities.gd](../../tests/test_grey_knights_datasheet_abilities.gd).
