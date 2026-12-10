# Chaos Space Marines Coverage (11th Edition App)

## Verified Snapshot Provenance

- **Faction**: Chaos Space Marines (`CSM`, Source Book `000000012` — `Chaos Space Marines`, `App`, version `1.2` / errata `26.08.2026 0:00:00`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `9f38e6abfeef617207d0f0c82c58dbf81ddcf00afc1448a356df89c9e90eb902`
- **Scoped Catalog JSON SHA-256**: `5c1f24c694deafa0e19e6d5a67b1075c9169a69a09e76e544097efe6e1e11151`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 463 | `ad95f4be33890fd8aaece4d55459fbf7dda91686f3adba292625ba47e04924a4` |
| `Source.csv` | 317 | `ef788f87842da305f66a51fae709a794b37d1c947b32846bc5aa1bcef8ebcdbe` |
| `Datasheets.csv` | 46490 | `39e8b2a5176809e4998eaba4d8d58386ce00cc3fc829cdbb2e0c705ef3dab80c` |
| `Datasheets_abilities.csv` | 44578 | `1929c9c3896588ba2f9069b6eb32211f8d9fe67b4a8501b563302834f5e65629` |
| `Datasheets_keywords.csv` | 40685 | `e991a5ccce6440865242ac53b746efead67c661cc089ef1fed0178e8dd622f4e` |
| `Datasheets_models.csv` | 5701 | `fc71ee35287e275a06799e8c1488f7382891d49afab71720c4c98e19126f2f7e` |
| `Datasheets_options.csv` | 21344 | `eda73951da822f9d1b71298ac5c04a0bbc873ba3fcfdc15e3c61481fa392e8d3` |
| `Datasheets_wargear.csv` | 33610 | `ad0e14fa6b23214321a0ba2f4f086c566abc19a2f9938e63bfc4035cec0e4459` |
| `Datasheets_unit_composition.csv` | 5082 | `4921b594a22de3d34740b8a413c29a9d31003f4bb197542f55181671593e1cb9` |
| `Datasheets_models_cost.csv` | 8291 | `ba1364d143f446d5c5460ad6d3ce81a533fb713bdb5fbdb59299cf089ee2fd5f` |
| `Datasheets_stratagems.csv` | 106306 | `1f0af0da4044c6b49206dc8281a918eaabc5286ceff2dd31a3ba468acbba28e8` |
| `Datasheets_enhancements.csv` | 16358 | `57ac69a6bd2faac67b6a23de7bed8d4e9d04e36e8575d549010b3711e5a46dab` |
| `Datasheets_detachment_abilities.csv` | 14956 | `886795a00cc0a85f73b8fa06a94edc3356a2118f9a76c86d6a69c6e97575f1c7` |
| `Datasheets_leader.csv` | 3041 | `8d178e0f5a0326fba2b42ca8880965fa7c0e768463f574b8b9ef0ceab3561507` |
| `Stratagems.csv` | 90177 | `a53b6ae596737cd772ac5d0f201cae4fab94c0981f0e8c0f25e23941a4ac3bee` |
| `Abilities.csv` | 16761 | `d09af71a64632e484252617b1cd49014fa46d98522721e761019c65ed742832f` |
| `Enhancements.csv` | 30618 | `483212a9e330954c875c1d3d980e132a97b78cc7570854b5b062705a7cbf31b3` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 36571 | `012e5bcc9f218f07fe0797f9c6a9ab09620b5f3d563959fa9167a7f71caaf4e2` |
| `Detachments.csv` | 8378 | `0d95ae88c3aa2d1b825b26997e33b832e9ed5209174bd30de1999807f80ca85c` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`54 / 54` Self-Faction Standard Datasheets)

All `54` `CSM` standard Chaos Space Marines datasheets from book `000000012` (`0` scoped structural findings) are admitted into the consolidated runtime catalog ([current_reference_chaos_space_marines_profiles.gd](../../scripts/edition_11/current_reference_chaos_space_marines_profiles.gd)), with `29` option-bearing saved-equipment schemas ([chaos_space_marines_saved_equipment.gd](../../scripts/edition_11/chaos_space_marines_saved_equipment.gd)) and `25` option-free fixed-loadout datasheets.

| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification |
| --- | --- | --- | --- | --- |
| `abaddon-the-despoiler` | `000000924` | 60mm | 1: 300 | `fixed_equipment_no_options` |
| `accursed-cultists` | `000002571` | 25mm | 8: 90; 16: 185 | 3rd+: 8: 110; 16: 205 | `fixed_equipment_no_options` |
| `chaos-bikers` | `000000957` | 75 x 42mm | 3: 80; 6: 150 | `saved_equipment_options_reviewed` |
| `chaos-lord` | `000000929` | 40mm | 1: 95 | `saved_equipment_options_reviewed` |
| `chaos-lord-in-terminator-armour` | `000000930` | 40mm | 1: 90 | `saved_equipment_options_reviewed` |
| `chaos-lord-with-jump-pack` | `000003711` | 40mm | 1: 85 | `saved_equipment_options_reviewed` |
| `chaos-space-marines-chaos-land-raider` | `000000962` | Use model | 1: 220 | 3rd+: 1: 240 | `saved_equipment_options_reviewed` |
| `chaos-space-marines-chaos-predator-annihilator` | `000002572` | Use model | 1: 140 | 3rd+: 1: 150 | `saved_equipment_options_reviewed` |
| `chaos-space-marines-chaos-predator-destructor` | `000000963` | Use model | 1: 145 | 3rd+: 1: 155 | `saved_equipment_options_reviewed` |
| `chaos-space-marines-chaos-rhino` | `000000956` | Use model | 1: 65 | 4th+: 1: 75 | `saved_equipment_options_reviewed` |
| `chaos-space-marines-chaos-spawn` | `000000960` | 50mm | 2: 60 | `fixed_equipment_no_options` |
| `chaos-space-marines-chaos-vindicator` | `000000964` | Use model | 1: 180 | 3rd+: 1: 190 | `saved_equipment_options_reviewed` |
| `chaos-space-marines-defiler` | `000000969` | 160mm | 1: 300 | 2nd+: 1: 350 (+15 hades-lascannon, +15 heavy-reaper-autocannon) | `saved_equipment_options_reviewed` |
| `chaos-space-marines-forgefiend` | `000000967` | 120 x 92mm | 1: 155 | 3rd+: 1: 165 (+5 ectoplasma-cannon) | `saved_equipment_options_reviewed` |
| `chaos-space-marines-helbrute` | `000000954` | 60mm | 1: 125 | `saved_equipment_options_reviewed` |
| `chaos-space-marines-heldrake` | `000000961` | 120 x 92mm flying base | 1: 175 | `saved_equipment_options_reviewed` |
| `chaos-space-marines-khorne-lord-of-skulls` | `000000970` | Use model | 1: 450 | 2nd+: 1: 475 | `saved_equipment_options_reviewed` |
| `chaos-space-marines-master-of-executions` | `000001584` | 40mm | 1: 75 | `fixed_equipment_no_options` |
| `chaos-space-marines-maulerfiend` | `000000968` | 120 x 92mm | 1: 125 | `saved_equipment_options_reviewed` |
| `chaos-space-marines-sorcerer` | `000000938` | 40mm | 1: 65 | `fixed_equipment_no_options` |
| `chaos-space-marines-sorcerer-in-terminator-armour` | `000000939` | 40mm | 1: 85 | `saved_equipment_options_reviewed` |
| `chaos-terminator-squad` | `000000947` | 40mm | 5: 185; 10: 370 | 3rd+: 5: 215; 10: 400 | `saved_equipment_options_reviewed` |
| `chosen` | `000000952` | 32mm | 5: 140; 10: 280 | 3rd+: 5: 150; 10: 290 | `saved_equipment_options_reviewed` |
| `cultist-firebrand` | `000003712` | 32mm | 1: 45 | 3rd+: 1: 50 | `fixed_equipment_no_options` |
| `cultist-mob` | `000000946` | 25mm | 10: 50; 20: 90 | `saved_equipment_options_reviewed` |
| `cypher` | `000000926` | 32mm | 1: 95 | `fixed_equipment_no_options` |
| `dark-apostle` | `000000936` | 40mm | 3: 70 | `fixed_equipment_no_options` |
| `dark-commune` | `000002569` | 32mm | 5: 90 | 3rd+: 5: 100 | `fixed_equipment_no_options` |
| `fabius-bile` | `000000928` | 40mm | 2: 110 | `fixed_equipment_no_options` |
| `fellgor-beastmen` | `000001604` | 32mm | 10: 60 | `saved_equipment_options_reviewed` |
| `haarken-worldclaimer` | `000001556` | 40mm | 1: 95 | `fixed_equipment_no_options` |
| `havocs` | `000000966` | 40mm | 5: 135 | 3rd+: 5: 145 | `saved_equipment_options_reviewed` |
| `heretic-astartes-daemon-prince` | `000000937` | 60mm | 1: 155 | `fixed_equipment_no_options` |
| `heretic-astartes-daemon-prince-with-wings` | `000002730` | 60mm | 1: 170 | `fixed_equipment_no_options` |
| `huron-blackheart` | `000000925` | 50mm | 1: 135 | `fixed_equipment_no_options` |
| `kravek-morne` | `000004205` | 50mm | 1: 130 | `fixed_equipment_no_options` |
| `legionaries` | `000002570` | 32mm | 5: 95; 10: 180 | `saved_equipment_options_reviewed` |
| `lord-discordant-on-helstalker` | `000001583` | 120 x 92mm | 1: 155 | `saved_equipment_options_reviewed` |
| `master-of-possession` | `000001581` | 40mm | 1: 65 | `fixed_equipment_no_options` |
| `masters-of-the-maelstrom` | `000004190` | 40mm | 5: 150 | `fixed_equipment_no_options` |
| `mutilators` | `000004206` | 50mm | 3: 165 | 3rd+: 3: 185 | `fixed_equipment_no_options` |
| `nemesis-claw` | `000003876` | 32mm | 5: 105; 10: 190 | `saved_equipment_options_reviewed` |
| `noctilith-crown` | `000001587` | Use model | 1: 125 | `fixed_equipment_no_options` |
| `obliterators` | `000000965` | 50mm | 2: 160 | 3rd+: 2: 170 | `fixed_equipment_no_options` |
| `possessed` | `000000953` | 40mm | 5: 130; 10: 260 | 3rd+: 5: 150; 10: 280 | `saved_equipment_options_reviewed` |
| `raptors` | `000000958` | 32mm | 5: 115; 10: 225 | 3rd+: 5: 125; 10: 235 | `saved_equipment_options_reviewed` |
| `red-corsairs-raiders` | `000004191` | 32mm | 5: 120; 10: 220 | 3rd+: 5: 130; 10: 230 | `saved_equipment_options_reviewed` |
| `red-corsairs-reave-captain` | `000004192` | 40mm | 1: 65 | `saved_equipment_options_reviewed` |
| `traitor-enforcer` | `000002589` | 32mm | 2: 70 | `fixed_equipment_no_options` |
| `traitor-guardsmen-squad` | `000002590` | 25mm | 10: 65 | `saved_equipment_options_reviewed` |
| `vashtorr-the-arkifane` | `000002679` | 80mm | 1: 220 | `fixed_equipment_no_options` |
| `venomcrawler` | `000001586` | 100mm | 1: 120 | 3rd+: 1: 130 | `fixed_equipment_no_options` |
| `warp-talons` | `000000959` | 32mm | 5: 130; 10: 290 | 3rd+: 5: 140; 10: 300 | `fixed_equipment_no_options` |
| `warpsmith` | `000000944` | 60 x 35.5mm | 1: 65 | `fixed_equipment_no_options` |

## Datasheet Unit-Ability Runtime (`54 / 54` sheets)

[chaos_space_marines_unit_abilities.gd](../../scripts/edition_11/chaos_space_marines_unit_abilities.gd) implements the non-core datasheet layer for every CSM sheet, wired through [chaos_space_marines_rules.gd](../../scripts/edition_11/chaos_space_marines_rules.gd) and the shared `FactionRegistry` hooks. Dark Pact (`Dark Destiny`) feeds the existing `make_dark_pact` path; `Self Repair` runs in the active Command phase. Reaction-window, damage-allocation, Lone Operative, save-characteristic and redeploy effects are exposed as documented helpers because the registry has no matching hook; no effect is silently dropped.

All 98 ability keys are registered in `capability_registry.json` with the `20261031T053336Z` source provenance; [test_chaos_space_marines_datasheet_abilities.gd](../../tests/test_chaos_space_marines_datasheet_abilities.gd) covers representative positive/negative cases.

## Secondary Detachment Runtime (`17 / 17` non-Boarding-Actions detachments)

[chaos_space_marines_rules.gd](../../scripts/edition_11/chaos_space_marines_rules.gd) now marks all seventeen detachments supported and implements their rules, Enhancements and Stratagems:

- **Veterans of the Long War** — `Focus of Hatred` (existing primary detachment).
- **Renegade Raiders** — `Raiders and Reavers` (existing).
- **Pactbound Zealots** — `Marks of Chaos` (each Heretic Astartes unit selects a Mark that upgrades its Dark Pact), 6 Stratagems.
- **Deceptors** — `Masters of Misdirection` (selected Legionaries and Cultist Mobs gain Infiltrators), 4 Enhancements and 6 Stratagems.
- **Dread Talons** — `Terror Descends` (enemies below Starting Strength within 12" test Battle-shock at -1), 4 Enhancements and 6 Stratagems.
- **Fellhammer Siege-host** — `Iron Fortitude` (ranged attacks with Strength greater than Toughness subtract 1 from the Wound roll), 4 Enhancements and 6 Stratagems.
- **Chaos Cult** — `Desperate Devotion` (Damned units can make Desperate Pacts for +2" Move and +2 Charge), 4 Enhancements and 6 Stratagems.
- **Soulforged Warpack** — `Debt to the Soul Forge` (Daemon Vehicles invoke contracts for +1 ranged Wound and +2 melee Attacks), 4 Enhancements and 6 Stratagems.
- **Creations of Bile** — `Experimental Augmentations` (select one or two army-wide augmentations), 4 Enhancements and 6 Stratagems.
- **Cabal of Chaos** — `Empyric Wellspring` (Psyker and Daemon Prince Dark Pacts gain bonuses and generate Empyric tokens), 2 Enhancements and 3 Stratagems.
- **Nightmare Hunt** — `Terror Made Manifest` (Heretic Astartes terror and reserve repositioning), 4 Enhancements and 6 Stratagems.
- **Huron's Marauders** — `Tyrannical Motivation` (select a Vendetta target), 4 Enhancements and 6 Stratagems.
- **Renegade Warband** — `Twisted Doctrine` (select a doctrine each battle round), 4 Enhancements and 6 Stratagems.
- **Warpstrike Champions** — `Warp Portals` (place portals for reserve ingress and teleportation), 4 Enhancements and 6 Stratagems.
- **Cult of the Arkifane** — `Soul Forge Boons` (Soul Forge units gain boons and Dark Pact support), 4 Enhancements and 6 Stratagems.
- **Devotees of Destruction** — `Rain of Ruin` (Warpsmith units bombard and heal through Dark Pacts), 2 Enhancements and 3 Stratagems.
- **Murdertalon Raiders** — `Prey on the Weak` (jump-pack Lords hunt below-half-strength enemies), 2 Enhancements and 3 Stratagems.

All fifteen new detachment capabilities are registered in `capability_registry.json` with the `20261031T053336Z` source provenance and `tests_passed_local_targeted` validation status. [test_chaos_space_marines_secondary_detachments.gd](../../tests/test_chaos_space_marines_secondary_detachments.gd) covers the new rules and representative enhancement effects; `test_chaos_space_marines.gd` and `test_m9_all_factions_secondary_detachments.gd` remain green. Effects that depend on placement, reserve arrival or per-attack allocation flows (for example Warp Portal ingress, Desperate Pact Leadership tests and the Stratagem-specific redeployment windows) are exposed as documented stateful helpers rather than approximations.

## Rules & Verification Scope

- **Army & Detachment Support**: [chaos_space_marines_rules.gd](../../scripts/edition_11/chaos_space_marines_rules.gd) records all `17` non-Boarding Actions detachments in [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd) and implements all seventeen detachments, their Enhancements and Stratagems, faction rules, intra-slice leader bindings in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd), and data-free `PreparedTraining` materialization verified by [test_chaos_space_marines.gd](../../tests/test_chaos_space_marines.gd).
- **Exclusions & Known Limitations**: `external_identity_only_datasheet_ids` (`24`) stay excluded from selectable profiles, non-circular `Use model` / oval bases use exact/curated footprints in `data/edition_11/base_footprint_overrides.json`, and separate-machine LAN validation remains deferred.
