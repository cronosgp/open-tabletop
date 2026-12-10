# Genestealer Cults Coverage (11th Edition App v1.1)

## Verified Snapshot Provenance

- **Faction**: Genestealer Cults (`GC`, Source Book `000000053` — `Genestealer Cults`, `App v1.1`, errata date `22.07.2026`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `8d1e5cbdec7db26c9822b8a341bbf0a3ee205e338d08906700bf51c427fc8b07`
- **Scoped Catalog JSON SHA-256**: `e7eb750925556dc2e383710ff0f2a30694eba8ca7373b25818120c0542144337`
- **Runtime Profile Digest**: `18c8aed91f3672f0c381644b619e5af77091710df7faeb85c0158370268aee18`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 163 | `fb10ca975b528206a508fd237f09543058801d78183f17a043c68d45223895b9` |
| `Source.csv` | 241 | `9154a732b0b9b1a59486e95322f369e4ebfd824884140377a436e1b67f138f18` |
| `Datasheets.csv` | 13736 | `94bbc920a6e106addd365cb2a5160e9a133b6d6d6b10b1a60bea22709d4a0b6c` |
| `Datasheets_abilities.csv` | 18110 | `462ea7d99cc2f0eaa1bb3f954be9bdba0b7f4ac2dfac51b1d01b65efe19717b1` |
| `Datasheets_keywords.csv` | 4219 | `e168130ac61792fa320a95bd80a408ee06227b8b4be079ecff8d3195b19d746a` |
| `Datasheets_models.csv` | 1542 | `fc68e75c23ba1c25595158bb44c36b9f8b4af97b120c49c96a33829ffe9d299c` |
| `Datasheets_options.csv` | 3096 | `44571df1f804d67902b27f57f0b8fa157de0bc82550de3bf88883b829dd209ba` |
| `Datasheets_wargear.csv` | 5726 | `6f1a8ebeb0cdf2acb9510e8340d35dc0f6b748dd2cb58e078f498b7e65509bad` |
| `Datasheets_unit_composition.csv` | 951 | `7da62043e71f82fdd4b733d25faf135faa32e7c6c738d1613bc6f7189d08e3a3` |
| `Datasheets_models_cost.csv` | 2538 | `bc0203ff696c696f3f3d9c67ac02b1d2fa9363fd176e8eb0fe2bbf8c64489d46` |
| `Datasheets_stratagems.csv` | 17481 | `e547312585313604963d736a8f0b413b9f9daaaf9d6a7857f75eb27f82bcb2f2` |
| `Datasheets_enhancements.csv` | 5483 | `c0c77623b453e8067eca42f01eb73b8a8ecfb1857cfbcebb232107713a0343cd` |
| `Datasheets_detachment_abilities.csv` | 2350 | `6e397d4cc7a73b6effe40dd42e01728bd25bf19e6080e90c1a37ee1b2b26cfd1` |
| `Datasheets_leader.csv` | 819 | `f9884b06cf903ffbec9c78b24128d8ec51e32af6ac6abb5a6fab97b875190f20` |
| `Stratagems.csv` | 45232 | `9cbb831a98a4f0870222f755aeb429a4e33da4da4822ead0b1ff84b2789c5784` |
| `Abilities.csv` | 21072 | `2212580f70e26c4689b59fbddedf5eb369602beddac675416c36218b0fb4e11f` |
| `Enhancements.csv` | 17176 | `d4fcfb4fcb5ade57da284e04b8a72280b56b46f9150891ce89dda70b4952f1aa` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 8970 | `4dd7aab0138c149cb28b17c270c5bf1a135a165c0405d0cf34c5b0f98c7fafbf` |
| `Detachments.csv` | 3173 | `6318ee5b06bfcd5037766c07e64d6166be96b6a809cc31d204fb7ea0c481781d` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`24 / 24` Datasheets)

All `24` App v1.1 Genestealer Cults datasheets from book `000000053` (`0` scoped structural findings) are admitted into the consolidated runtime catalog ([current_reference_genestealer_cults_profiles.gd](../../scripts/edition_11/current_reference_genestealer_cults_profiles.gd), bringing total admitted profiles to `405` at commit `b68bfdf`), with `8` saved-equipment schemas ([genestealer_cults_saved_equipment.gd](../../scripts/edition_11/genestealer_cults_saved_equipment.gd), covering all `20` `Datasheets_options.csv` rows) and `16` option-free fixed-loadout datasheets (`aberrants`, `abominant`, `acolyte-iconward`, `benefictus`, `biophagus`, `clamavus`, `goliath-truck`, `jackal-alphus`, `kelermorph`, `locus`, `magus`, `nexos`, `patriarch`, `primus`, `purestrain-genestealers`, `reductus-saboteur`).

| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification | Saved Equipment Fields |
| --- | --- | --- | --- | --- | --- |
| `aberrants` | `000000514` | 32 mm | 5: 140 / 150 (3rd+); 10: 280 / 290 (3rd+) | `fixed_equipment_no_options` | — |
| `abominant` | `000001546` | 40 mm | 85 (1st–2nd) / 95 (3rd+) | `fixed_equipment_no_options` | — |
| `achilles-ridgerunners` | `000001573` | 120×92 mm (120 mm circular proxy) | 1: 95 / 105 (3rd+); 2: 160 / 170 (3rd+) (+10 per Heavy mining laser) | `saved_equipment_options_reviewed` | `gsc_ridgerunner_main_gun`, `gsc_ridgerunner_support` |
| `acolyte-hybrids-with-autopistols` | `000000511` | 32 mm | 5: 65; 10: 120 | `saved_equipment_options_reviewed` | `gsc_acolyte_auto_loadout`, `gsc_acolyte_leader_melee` |
| `acolyte-hybrids-with-hand-flamers` | `000003716` | 32 mm | 5: 75; 10: 140 | `saved_equipment_options_reviewed` | `gsc_acolyte_flamer_ranged`, `gsc_acolyte_leader_melee` |
| `acolyte-iconward` | `000000510` | 32 mm | 50 | `fixed_equipment_no_options` | — |
| `atalan-jackals` | `000001574` | 60×35.5 mm Jackals (60 mm circular proxy) / 60 mm Wolfquads | 5: 85 / 95 (3rd+); 9: 150 / 160 (3rd+); 10: 150 / 160 (3rd+) | `saved_equipment_options_reviewed` | `gsc_jackal_melee`, `gsc_jackal_ranged`, `gsc_wolfquad_heavy` |
| `benefictus` | `000003715` | 32 mm | 75 | `fixed_equipment_no_options` | — |
| `biophagus` | `000001572` | 25 mm | 50 | `fixed_equipment_no_options` | — |
| `clamavus` | `000001567` | 32 mm | 50 | `fixed_equipment_no_options` | — |
| `goliath-rockgrinder` | `000000521` | Use model (120 mm circular proxy) | 110 (1st–2nd) / 120 (3rd+) | `saved_equipment_options_reviewed` | `gsc_rockgrinder_main_gun` |
| `goliath-truck` | `000000516` | Use model (120 mm circular proxy) | 75 (1st–3rd) / 85 (4th+) | `fixed_equipment_no_options` | — |
| `hybrid-metamorphs` | `000000513` | 32 mm | 5: 75 / 85 (3rd+); 10: 140 / 150 (3rd+) | `saved_equipment_options_reviewed` | `gsc_metamorph_pistol` |
| `jackal-alphus` | `000001565` | 60×35.5 mm (60 mm circular proxy) | 55 | `fixed_equipment_no_options` | — |
| `kelermorph` | `000001570` | 32 mm | 60 | `fixed_equipment_no_options` | — |
| `locus` | `000001568` | 32 mm | 35 | `fixed_equipment_no_options` | — |
| `magus` | `000000508` | 32 mm | 50 | `fixed_equipment_no_options` | — |
| `neophyte-hybrids` | `000000512` | 25 mm (32 mm with Heavy Mining Weapon) | 10: 70; 20: 135 | `saved_equipment_options_reviewed` | `gsc_neophyte_firearm`, `gsc_neophyte_icon`, `gsc_neophyte_leader_loadout` |
| `nexos` | `000001571` | 40 mm | 50 | `fixed_equipment_no_options` | — |
| `patriarch` | `000000507` | 50 mm | 80 | `fixed_equipment_no_options` | — |
| `primus` | `000000509` | 32 mm | 60 | `fixed_equipment_no_options` | — |
| `purestrain-genestealers` | `000000515` | 32 mm | 5: 75 / 85 (3rd+); 10: 140 / 150 (3rd+) | `fixed_equipment_no_options` | — |
| `reductus-saboteur` | `000002525` | 32 mm | 70 (1st–2nd) / 80 (3rd+) | `fixed_equipment_no_options` | — |
| `sanctus` | `000001569` | 32 mm | 60 | `saved_equipment_options_reviewed` | `gsc_sanctus_loadout` |

## Secondary Detachment Runtime (`9 / 9` non-Boarding-Actions detachments)

[genestealer_cults_rules.gd](../../scripts/edition_11/genestealer_cults_rules.gd) now marks all nine detachments supported and implements their rules, Enhancements and Stratagems:

- **Host of Ascension** — `A Perfect Ambush` (existing primary detachment).
- **Biosanctic Broodsurge** — `Hypermorphic Fury` (existing).
- **Xenocreed Congregation** — `Unquestioning Fanaticism` (led Hybrid units re-roll Advance and Charge; Magus/Primus/Iconward leaders gain Feel No Pain 3+), 4 Enhancements and 6 Stratagems.
- **Outlander Claw** — `Rapid Takeover` (Mounted and Vehicle units gain +1 OC; Atalan Jackals can hold objectives), 4 Enhancements and 6 Stratagems.
- **Brood Brother Auxilia** — `Integrated Tactics` (Astra Militarum units mark overlapping fire for Genestealer Cults Hit bonuses), 4 Enhancements and 2 Stratagems.
- **Final Day** — `Psionic Parasitism` (Tyranids Synapse units parasitise Genestealer Cults units to heal and buff Tyranids), 2 Enhancements and 3 Stratagems.
- **Heroes of the Uprising** — `Killer Reputation` (Kelermorph, Locus, Reductus Saboteur and Sanctus models gain KILLER and re-roll Hit/Wound 1s), 2 Enhancements and 3 Stratagems.
- **Purestrain Broodswarm** — `Enemy Within` (unengaged Purestrain Genestealers can return to Strategic Reserves), 2 Enhancements and 3 Stratagems.
- **Xenocult Masses** — `Hordes of the Faithful` (Neophyte Hybrids in terrain heal 3 wounds each Command phase), 2 Enhancements and 3 Stratagems.

All seven new detachment capabilities are registered in `capability_registry.json` with the `20261031T053336Z` source provenance and `tests_passed_local_targeted` validation status. [test_genestealer_cults_secondary_detachments.gd](../../tests/test_genestealer_cults_secondary_detachments.gd) covers the new rules and enhancement target restrictions; `test_genestealer_cults.gd` and `test_m9_all_factions_secondary_detachments.gd` remain green. Effects that depend on placement, reserve arrival or per-attack allocation flows are exposed as documented stateful helpers rather than approximations.

## Rules & Verification Scope

- **Army & Detachment Support**: [genestealer_cults_rules.gd](../../scripts/edition_11/genestealer_cults_rules.gd) implements `Cult Ambush` (`000008501` — `6/10/14` Resurgence points by battle size, replacement Reserve squads, 32 mm Cult Ambush markers placed `> 8"` from enemy units, enemy-proximity pruning, `Summon the Cult` and `Cult Infiltration` marker repositioning, `Rapid Ingress` exclusion, and Battle Round 3 survival), `Host of Ascension` (`000000884`, `3 DP`, `Take and Hold` / `Reconnaissance` dispositions, `A Perfect Ambush` `000009066` granting Reinforcements `[SUSTAINED HITS 1]` and `[IGNORES COVER]`), all `4` Enhancements (`prowling-agitant`, `a-chink-in-their-armour`, `our-time-is-nigh`, `assassination-edict` restricted to non-Epic-Hero `GENESTEALER CULTS` Character models), `6` Stratagems (`coordinated-trap`, `primed-and-readied`, `tunnel-crawlers`, `lying-in-wait`, `return-to-the-shadows`, `a-deadly-snare`), `Achilles Ridgerunners` `+10` heavy mining laser surcharge (`Flare Launcher` Smokescreen discount / `Spotter` / `Survey Augur`), `Patriarch` `SUPREME COMMANDER`, `Purestrain Genestealers` `Swift and Deadly`, `Neophyte Hybrids` 32 mm heavy-mining-weapon base sizing, `Atalan Jackals` mixed `Wolfquad` 4-wound role, `19` Leader links in [leader_catalog.gd](../../scripts/edition_11/leader_catalog.gd), `17` Support links (`clamavus`, `locus`, `nexos`, `biophagus`) in [support_attachments.gd](../../scripts/edition_11/support_attachments.gd) (`36` total attachment relations matching `Datasheets_leader.csv`), `Goliath Truck` `4th+` copy tier, and data-free `PreparedTraining` materialization covered by [test_genestealer_cults.gd](../../tests/test_genestealer_cults.gd) and [test_space_marine_leader_links.gd](../../tests/test_space_marine_leader_links.gd). All `9` non-Boarding Actions detachments and their Enhancements and Stratagems are now supported.
- **Legality & Catalog Gates**: All `9` non-Boarding Actions Genestealer Cults detachments (excluding Boarding Actions `Cult Unveiled`, `Genespawn Onslaught`, and `Infestation Swarm`) are catalogued in [genestealer_cults_rules.gd](../../scripts/edition_11/genestealer_cults_rules.gd) and [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd), with `host-of-ascension` marked `supported: true`; `patriarch` `SUPREME COMMANDER` checks, Enhancement eligibility, Support-to-Bodyguard matching, and `4th+` copy pricing are enforced in [army_legality.gd](../../scripts/edition_11/army_legality.gd) and [implemented_army_catalog.gd](../../scripts/implemented_army_catalog.gd).
- **Known Limitations**: Allies (including `Brood Brother Auxilia` and `Final Day` external faction allies) stay unsupported (`allow_allies: false`), `Use model` and oval footprints (`Goliath Truck`/`Goliath Rockgrinder`/`Achilles Ridgerunners` 120 mm, `Jackal Alphus`/`Atalan Jackal` 60 mm) use circular proxies, `ForceOrg.json` contains no Genestealer Cults miniature meshes, and separate-machine LAN validation remains deferred.

## Datasheet unit abilities (Track A)

All `24` admitted standard Genestealer Cults datasheets (`50` Datasheet/Wargear/Primarch ability rows, exposed as `46` unique capability slugs) now have a bounded Track A layer in [genestealer_cults_unit_abilities.gd](../../scripts/edition_11/genestealer_cults_unit_abilities.gd). Every slug is either wired to a `faction_registry.gd` combat/movement/defence hook or exposed as an explicit stateful helper for the interactive flow that owns its timing; `OWNERSHIP` / `FACTION_RULES_OWNED` records which slugs stay owned by the faction rules module so the same modifier is never applied twice. Effects remain bounded to their phase/turn flows; they do not claim full rules certification or army legality. Verified locally by [test_genestealer_cults_datasheet_abilities.gd](../../tests/test_genestealer_cults_datasheet_abilities.gd).
