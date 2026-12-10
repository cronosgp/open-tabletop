# Emperor's Children Coverage (11th Edition App v1.2)

## Verified Snapshot Provenance

- **Faction**: Emperor's Children (`EC` + `LEGIONS OF EXCESS` allies, Source Book `000000280` — `Emperor’s Children`, `App v1.2`, errata date `26.08.2026`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `2c13759cbbf08eecc6970e0b4d97c23328828d163bf82243869e9049fd663c98`
- **Scoped Catalog JSON SHA-256**: `ed76873e6e04ca54244d8e4057b485cccf8e542058fcef488c89f4831715a29d`
- **Runtime Profile Digest**: `946db770029e8e40ee3c1b1cc0ed7293da040eaebae99a572311aabe75190710`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 189 | `a572751e7050889d3222f91e62c336879017ccdefd10f77ef2a6bddfd1668b2c` |
| `Source.csv` | 227 | `314bc93a2a51a3c5bf61ee5287f02e46923cf9b1ecb3bf5783bf918cb2ecb9e7` |
| `Datasheets.csv` | 14374 | `4889f460b90b142a79f35f1d32191b2e9fd53b60a113c1a82f16596019e81111` |
| `Datasheets_abilities.csv` | 13190 | `a383b3a232eedaf00f883cd7703ebae1b19890a31034f0131a1dddb343c3773f` |
| `Datasheets_keywords.csv` | 5648 | `dc1c9b866e55a60a22b2de182aba7dfce04f4b7e9689df53d1ab761d17708220` |
| `Datasheets_models.csv` | 1499 | `3f7118d460bc78be861d278d49157566fee2024ceb12f018660afdbae024c29e` |
| `Datasheets_options.csv` | 4334 | `6a8cf746f54d4602479acbc963e11b12213b08ba2fe27de48ce9acf4591abb90` |
| `Datasheets_wargear.csv` | 8037 | `61ddb9b97f2f677abef5b9c0e696a51b8b0fad7820c92599ebcebb9d89661560` |
| `Datasheets_unit_composition.csv` | 1219 | `c3369bd24e5a2138864bc6ea47c9db997156a5edfbd7b3e9047e356886f7743f` |
| `Datasheets_models_cost.csv` | 2376 | `c68c5be81b474c64b86738201348c5456a9154ed0d38d9f6ba2f8b3aefb23354` |
| `Datasheets_stratagems.csv` | 22181 | `cc6bf8a3d78c4a38c82e2c433e4470c6e54b6396d8c42c85f8985a541a0ebd91` |
| `Datasheets_enhancements.csv` | 3258 | `7573bb98a6b68cacab1d035620ea4283eaab6e37437496d17f48ca5b8c3dd407` |
| `Datasheets_detachment_abilities.csv` | 3032 | `164b6fc795a66d4df74f01f6b65eebbcc2b8d6aaa019febe588e2aa6e895b6e3` |
| `Datasheets_leader.csv` | 203 | `137378981dbfe145cd57981a6eb1174f4f604333f58a7e243451a6f0dacc2477` |
| `Stratagems.csv` | 89696 | `b04811036431fa90e29dcc89f9fd95e38312ee979bf1349a0cf92a15ba9f8c08` |
| `Abilities.csv` | 13102 | `0796c14ffb95d49d55fb92618360bbed921f27a67c76bc3f52b0b5ff9ef98ab2` |
| `Enhancements.csv` | 17256 | `6d4e72d7fcbf98c3b194e55088554847a758788f00221165d8d37e7ddbb9dd0f` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 26419 | `5be27f696dbf9d88baf6771f625991670430f87728fdee1fb7795eb875fb577b` |
| `Detachments.csv` | 14285 | `4773637b94c925f696b7131bb803ae15031705eeafc934148394c43f7dfc1761` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`23 / 23` Emperor's Children Datasheets)

Book `000000280` (`0` scoped structural findings) contains `24` rows in `Datasheets.csv`, of which `000004099` (`Noise Marines` with `faction_id: CSM`) is a duplicate Chaos Space Marines cross-reference entry and stays explicitly excluded so `noise-marines` resolves strictly to `000004088` (`faction_id: EC`). All `23` Emperor's Children `EC` datasheets are admitted into the consolidated runtime catalog ([current_reference_emperors_children_profiles.gd](../../scripts/edition_11/current_reference_emperors_children_profiles.gd), bringing total admitted profiles to `381` at commit `cb6388d`), with `14` saved-equipment schemas ([emperors_children_saved_equipment.gd](../../scripts/edition_11/emperors_children_saved_equipment.gd), covering all 33 EC `Datasheets_options.csv` rows) and `9` option-free fixed-loadout datasheets (`chaos-spawn`, `daemon-prince-of-slaanesh`, `daemon-prince-of-slaanesh-with-wings`, `fiends`, `flawless-blades`, `fulgrim`, `lucius-the-eternal`, `shalaxi-helbane`, `sorcerer`).

| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification | Saved Equipment Fields |
| --- | --- | --- | --- | --- | --- |
| `chaos-land-raider` | `000004082` | Use model (150 mm circular proxy) | 210 (1st–2nd) / 230 (3rd+) | `saved_equipment_options_reviewed` | `ec_land_raider_havoc_launcher`, `ec_land_raider_pintle_gun` |
| `chaos-rhino` | `000004093` | Use model (120 mm circular proxy) | 70 (1st–3rd) / 80 (4th+) | `saved_equipment_options_reviewed` | `ec_rhino_havoc_launcher`, `ec_rhino_pintle_gun` |
| `chaos-spawn` | `000004090` | 50 mm | 70 (2 models) | `fixed_equipment_no_options` | — |
| `chaos-terminators` | `000004081` | 40 mm | 155 (5 models) | `saved_equipment_options_reviewed` | `ec_terminator_melee`, `ec_terminator_ranged` |
| `daemon-prince-of-slaanesh` | `000004086` | 60 mm | 165 (1st) / 180 (2nd+) | `fixed_equipment_no_options` | — |
| `daemon-prince-of-slaanesh-with-wings` | `000004087` | 60 mm | 205 (1st) / 225 (2nd+) | `fixed_equipment_no_options` | — |
| `daemonettes` | `000004095` | 25 mm | 100 (10 models) | `saved_equipment_options_reviewed` | `ec_daemonette_wargear` |
| `defiler` | `000004208` | 160 mm | 300 (1st) / 350 (2nd+) (+15 per Hades lascannon or Heavy reaper autocannon) | `saved_equipment_options_reviewed` | `ec_defiler_hull_flamer_slot`, `ec_defiler_main_gun`, `ec_defiler_missile_slot`, `ec_defiler_sponson` |
| `fiends` | `000004096` | 75×42 mm (75 mm circular proxy) | 3: 90; 6: 190 | `fixed_equipment_no_options` | — |
| `flawless-blades` | `000004089` | 40 mm | 3: 95; 6: 190 | `fixed_equipment_no_options` | — |
| `fulgrim` | `000004077` | 130 mm | 340 | `fixed_equipment_no_options` | — |
| `heldrake` | `000004092` | 120×92 mm flying base (120 mm circular proxy) | 175 | `saved_equipment_options_reviewed` | `ec_heldrake_ranged` |
| `infractors` | `000004080` | 32 mm | 5: 95; 10: 175 | `saved_equipment_options_reviewed` | `ec_infractor_icon`, `ec_infractor_obsessionist_melee`, `ec_infractor_obsessionist_pistol` |
| `keeper-of-secrets` | `000004097` | 100 mm | 265 (1st–2nd) / 280 (3rd+) | `saved_equipment_options_reviewed` | `ec_keeper_option` |
| `lord-exultant` | `000004078` | 40 mm | 95 (1st–2nd) / 105 (3rd+) | `saved_equipment_options_reviewed` | `ec_lord_exultant_pistol_slot`, `ec_lord_exultant_weapon_slot` |
| `lord-kakophonist` | `000004084` | 40 mm | 70 | `saved_equipment_options_reviewed` | `ec_lord_kakophonist_weapon` |
| `lucius-the-eternal` | `000004083` | 50 mm | 130 | `fixed_equipment_no_options` | — |
| `maulerfiend` | `000004091` | 120×92 mm (120 mm circular proxy) | 120 (1st–2nd) / 130 (3rd+) | `saved_equipment_options_reviewed` | `ec_maulerfiend_secondary` |
| `noise-marines` | `000004088` | 40 mm | 160 (1st–2nd) / 175 (3rd+) (6 models) | `saved_equipment_options_reviewed` | `ec_noise_disharmonist_loadout`, `ec_noise_marine_ranged` |
| `seekers` | `000004098` | 60×35.5 mm (60 mm circular proxy) | 5: 85; 10: 155 | `saved_equipment_options_reviewed` | `ec_seeker_wargear` |
| `shalaxi-helbane` | `000004094` | 100 mm | 315 | `fixed_equipment_no_options` | — |
| `sorcerer` | `000004085` | 40 mm | 55 | `fixed_equipment_no_options` | — |
| `tormentors` | `000004079` | 32 mm | 5: 85; 10: 170 | `saved_equipment_options_reviewed` | `ec_tormentor_icon`, `ec_tormentor_obsessionist_melee`, `ec_tormentor_obsessionist_pistol`, `ec_tormentor_ranged` |

## Secondary Detachment Runtime (`10 / 10` non-Boarding-Actions detachments)

[emperors_children_rules.gd](../../scripts/edition_11/emperors_children_rules.gd) now marks all ten detachments supported and implements their rules, Enhancements and Stratagems:

- **Mercurial Host** — `Quicksilver Grace` (existing primary detachment).
- **Peerless Bladesmen** — `Exquisite Swordsmanship` (existing).
- **Rapid Evisceration** — `Mechanised Murder` (Transports and units that disembarked re-roll Hit and Wound 1s), 4 Enhancements and 6 Stratagems.
- **Carnival of Excess** — `Daemonic Empowerment` (Emperor's Children and Legions of Excess units near each other gain Sustained Hits 1), 4 Enhancements and 6 Stratagems.
- **Coterie of the Conceited** — `Pledges to the Dark Prince` (pledge kills for cumulative Pact points and army bonuses), 4 Enhancements and 6 Stratagems.
- **Slaanesh's Chosen** — `Internal Rivalries` (the Favoured Champions unit re-rolls Wound rolls), 4 Enhancements and 6 Stratagems.
- **Court of the Phoenician** — `Sensational Performance` (units that charged gain Strength and AP on melee attacks), 4 Enhancements and 6 Stratagems.
- **Elegant Brutes** — `Eager to Kill` (Terminator units gain +1 to Charge rolls when set up), 2 Enhancements and 3 Stratagems.
- **Frenzied Host** — `Frantic Focus` (Battleline units that Advance or Fall Back gain Sustained Hits 1), 2 Enhancements and 3 Stratagems.
- **Spectacle of Slaughter** — `Entitled to Victory` (Flawless Blades units gain Fights First), 2 Enhancements and 3 Stratagems.

All eight new detachment capabilities are registered in `capability_registry.json` with the `20261031T053336Z` source provenance and `tests_passed_local_targeted` validation status. [test_emperors_children_secondary_detachments.gd](../../tests/test_emperors_children_secondary_detachments.gd) covers the new rules and enhancement target restrictions; `test_emperors_children.gd` and `test_m9_all_factions_secondary_detachments.gd` remain green. Effects that depend on placement, reserve arrival or per-attack allocation flows are exposed as documented stateful helpers rather than approximations.

## Rules & Verification Scope

- **Army & Detachment Support**: [emperors_children_rules.gd](../../scripts/edition_11/emperors_children_rules.gd) implements `Thrill Seekers` (`000009994` — shoot and declare a charge after Advancing or Falling Back while blocking targets engaged at turn start or already targeted in the same phase), `Pact of Excess` (`000009995` — blocks selecting `Legions of Excess` as standalone Army Faction and restricts `shalaxi-helbane`, `daemonettes`, `fiends`, `keeper-of-secrets`, and `seekers` to `Carnival of Excess` within 500/1000/1500-point battle-size limits), all `10` non-Boarding Actions detachments, their Enhancements and Stratagems, `Defiler` `+15` Hades lascannon and Heavy reaper autocannon wargear surcharges, `Fulgrim` `SUPREME COMMANDER` and three `Daemon Primarch of Slaanesh` modes (`beguiling-form`, `daemonic-speed`, `enthralling-hypnosis`), `Euphoric Strikes`, `Daemonic Patrons`, `Keeper of Secrets` `Shining Aegis` (3+ save), `Instrument of Chaos` (+1 Charge), `Daemonic Icon` (Ld 6), `Lucius` `Fights First` / re-rolls, `4` Leader units (`8` Leader links in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd)), `Chaos Rhino` `4th+` copy tier, and data-free `PreparedTraining` materialization covered by [test_emperors_children.gd](../../tests/test_emperors_children.gd).
- **Legality & Catalog Gates**: All `10` non-Boarding Actions Emperor's Children detachments (excluding Boarding Actions `Sublime Strike` `000001154`) are catalogued in [emperors_children_rules.gd](../../scripts/edition_11/emperors_children_rules.gd) and [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd), with all ten marked `supported: true`; `fulgrim` `SUPREME COMMANDER` checks, Enhancement eligibility, `000004099` CSM duplicate exclusion, and `4th+` copy pricing are enforced in [army_legality.gd](../../scripts/edition_11/army_legality.gd) and [implemented_army_catalog.gd](../../scripts/implemented_army_catalog.gd).
- **Known Limitations**: Allies remain unsupported at Army Builder admission (`allow_allies: false`), `Use model` and oval footprints (`Chaos Land Raider` 150 mm, `Chaos Rhino`/`Maulerfiend`/`Heldrake` 120 mm, `Fiends` 75 mm, `Seekers` 60 mm) use circular proxies, `ForceOrg.json` contains no Emperor's Children miniature meshes, and separate-machine LAN validation remains deferred.

## Datasheet unit abilities (Track A)

All `23` admitted standard Emperor's Children datasheets (`44` Datasheet/Wargear/Primarch ability rows, exposed as `41` unique capability slugs) now have a bounded Track A layer in [emperors_children_unit_abilities.gd](../../scripts/edition_11/emperors_children_unit_abilities.gd). Every slug is either wired to a `faction_registry.gd` combat/movement/defence hook or exposed as an explicit stateful helper for the interactive flow that owns its timing; `OWNERSHIP` / `FACTION_RULES_OWNED` records which slugs stay owned by the faction rules module so the same modifier is never applied twice. Effects remain bounded to their phase/turn flows; they do not claim full rules certification or army legality. Verified locally by [test_emperors_children_datasheet_abilities.gd](../../tests/test_emperors_children_datasheet_abilities.gd).
