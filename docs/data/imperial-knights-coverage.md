# Imperial Knights Coverage (11th Edition App v1.2)

## Verified Snapshot Provenance

- **Faction**: Imperial Knights (`QI`, Source Book `000000034` — `Imperial Knights`, `App v1.2`, errata date `26.08.2026`)
- **Snapshot ID**: `20261031T053336Z` (`export_updated_at`: `2026-10-30T22:19:16+03:00`)
- **Parent Snapshot Manifest SHA-256**: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`
- **Scoped Slice Manifest SHA-256**: `681cdc20389686dd3e59920e494580ae9bf61a2c21ca74832a5a42db87dbbc4c`
- **Scoped Catalog JSON SHA-256**: `12dfb6e3088a494784deb553d8fca238dbc4bb33543af56aedbca9cbbaf2957c`
- **Runtime Profile Digest**: `f45466e1518e49b4e63d8b3e68aa24e3b518ac51d53b18f271651b751902a48d`

### Slice File SHA-256 Checksums

| File | Bytes | SHA-256 |
| --- | ---: | --- |
| `Factions.csv` | 97 | `865884223034f24e8affa27b096b852cee49113f5c106b092c792bccfa2938ee` |
| `Source.csv` | 222 | `b89de8be475984b79fd4ad58810bac7ad47651aefa5bb40c8ff1ae96402010d4` |
| `Datasheets.csv` | 10018 | `81e27202965aa68118b47193aa3279313135054e158203e6f3e953832867d590` |
| `Datasheets_abilities.csv` | 7364 | `c5db75c45e3710858dff83510af742d79bcb324a22e8128082476f1a2ea8a118` |
| `Datasheets_keywords.csv` | 3228 | `1294a397c32f79ad3b658e4c4223b56f7a55ea17680032a6ca7e246144b43d83` |
| `Datasheets_models.csv` | 1280 | `7e7b966d7ca6547e328d903a717fc07f7dfb30000d9cd207dcf66f5abe46284f` |
| `Datasheets_options.csv` | 3092 | `6d9676b3691423994ab7338aa6739d663802f96cd38a6a4c8f2806524a98d445` |
| `Datasheets_wargear.csv` | 7339 | `265e329873ffc680bff638c4d1133cfec5a627a138d59cd00ffc9ad46fca9b3d` |
| `Datasheets_unit_composition.csv` | 579 | `61d40a5a76b9a8889347fc1284a757af16f55d9eff03e7550100aa53a35c3ada` |
| `Datasheets_models_cost.csv` | 1437 | `055a209267522133bf5b2d508aed2cba387eef88b97ed69b9e6bf22f65d50af8` |
| `Datasheets_stratagems.csv` | 13431 | `bdc77f3eaafe6a64ae07d83e79d22709203e8fcf2cd8996da79dbc34ae9c4d3d` |
| `Datasheets_enhancements.csv` | 4958 | `00fedc62c62e7ecfa7809e153c96a3ccfe5386a49376d887c6c05f363a773c52` |
| `Datasheets_detachment_abilities.csv` | 2130 | `faa46bd1a92d568dda8a9fe44dbcf385ca3e80ab82f685fd3394c79a95dbae90` |
| `Datasheets_leader.csv` | 27 | `7a547c829682f010c1d3bdda8eed1789ac4d3079c62fd7ad9e6703235fe1b824` |
| `Stratagems.csv` | 34528 | `853e6cce463582654833f04dfe8b90d617cf247146a9bade0a46f6855f3a75ee` |
| `Abilities.csv` | 11107 | `15179220b4419c119a002301585679ec6afb17e264b32bd3512135a63acab62f` |
| `Enhancements.csv` | 12769 | `1867b80f28aa2e845f9391050d92f9d02db7c7bbac03db40cb3c6164a9d08363` |
| `Enhancements_wargear.csv` | 89 | `3465cfebb46f621f7800fb35fdb107fd81ac24e8ab6f251558fdd6d697ae6e1a` |
| `Detachment_abilities.csv` | 7232 | `d3d76dc29f6b18565828ce88270800c05140f49139221c84b82af15166f91adf` |
| `Detachments.csv` | 6248 | `72c84a0bc70d31eb30c4fac7acd53a887a5390f112fa24bf64308e1c99855b2c` |
| `Detachments_chapter_dp.csv` | 30 | `714f5f72254c42bbcd5a45e0c9aecec1a7eb69bca018f1efb7d0d2e2c0de0e07` |
| `Last_update.csv` | 39 | `a5aade6952965f3d43829353ed61936fd159dfb4058b329b171e439d081c33b0` |

## Admitted Coverage Scope (`12 / 12` Muster Datasheets + `Sir Hekhtur` Companion)

Book `000000034` contains `13` total datasheets (`0` scoped structural findings). All `12` selectable muster datasheets are admitted into the consolidated runtime catalog ([current_reference_imperial_knights_profiles.gd](../../scripts/edition_11/current_reference_imperial_knights_profiles.gd)), with `10` saved-equipment schemas ([imperial_knights_saved_equipment.gd](../../scripts/edition_11/imperial_knights_saved_equipment.gd)) and `2` fixed-loadout muster datasheets (`canis-rex`, `knight-defender`). `sir-hekhtur` (`000002770`, 25 mm) is tracked as Canis Rex's runtime companion profile (`companion_only: true`, zero muster cost) and remains explicitly excluded from standalone Army Builder selection (`"Runtime companion unit only; cannot be added to muster lists."`).

| Datasheet | ID | Base | Points (Copy Tiers & Wargear) | Option Classification | Saved Equipment Fields |
| --- | --- | --- | --- | --- | --- |
| `armiger-helverin` | `000001481` | 100 mm | 140 | `saved_equipment_options_reviewed` | `ik_helverin_pintle` |
| `armiger-warglaive` | `000001482` | 100 mm | 140 | `saved_equipment_options_reviewed` | `ik_warglaive_pintle` |
| `canis-rex` | `000001484` | 170×109 mm (170 mm circular proxy) | 415 | `fixed_equipment_no_options` | — |
| `knight-castellan` | `000001485` | 170×109 mm (170 mm circular proxy) | 425 (1st) / 450 (2nd+) | `saved_equipment_options_reviewed` | `ik_castellan_carapace` |
| `knight-crusader` | `000000859` | 170×109 mm (170 mm circular proxy) | 395 (1st) / 415 (2nd+) (+15 per Rapid-fire battle cannon) | `saved_equipment_options_reviewed` | `ik_crusader_carapace`, `ik_crusader_pintle`, `ik_crusader_primary` |
| `knight-defender` | `000004149` | 170×109 mm (170 mm circular proxy) | 385 (1st) / 405 (2nd+) | `fixed_equipment_no_options` | — |
| `knight-errant` | `000000856` | 170×109 mm (170 mm circular proxy) | 355 (1st–2nd) / 370 (3rd+) | `saved_equipment_options_reviewed` | `ik_errant_carapace`, `ik_errant_melee`, `ik_errant_pintle` |
| `knight-gallant` | `000000858` | 170×109 mm (170 mm circular proxy) | 355 (1st–2nd) / 370 (3rd+) | `saved_equipment_options_reviewed` | `ik_gallant_carapace`, `ik_gallant_pintle` |
| `knight-paladin` | `000000855` | 170×109 mm (170 mm circular proxy) | 375 (1st–2nd) / 390 (3rd+) | `saved_equipment_options_reviewed` | `ik_paladin_carapace`, `ik_paladin_melee`, `ik_paladin_pintle` |
| `knight-preceptor` | `000001483` | 170×109 mm (170 mm circular proxy) | 365 (1st–2nd) / 380 (3rd+) | `saved_equipment_options_reviewed` | `ik_preceptor_carapace`, `ik_preceptor_melee`, `ik_preceptor_secondary` |
| `knight-valiant` | `000001486` | 170×109 mm (170 mm circular proxy) | 390 (1st–2nd) / 405 (3rd+) | `saved_equipment_options_reviewed` | `ik_valiant_carapace` |
| `knight-warden` | `000000857` | 170×109 mm (170 mm circular proxy) | 365 (1st–2nd) / 380 (3rd+) | `saved_equipment_options_reviewed` | `ik_warden_carapace`, `ik_warden_melee`, `ik_warden_pintle` |

## Rules & Verification Scope

## Detachment coverage

All `8 / 8` standard (non-Boarding-Actions) Imperial Knights detachments are implemented. `Valourstrike Lance` (`000001106`) and `Spearhead-At-Arms` (`000001109`) keep their existing modules; [imperial_knights_secondary_detachments.gd](../../scripts/edition_11/imperial_knights_secondary_detachments.gd) adds `Questor Forgepact` (`000000988`), `Gate Warden Lance` (`000001107`), `Questoris Companions` (`000001108`), `Freeblade Company` (`000001145`), `Dominus Foebreakers` (`000001219`) and `Throne-Bonded Outriders` (`000001167`), for `26` Enhancements and `39` Stratagems across the faction. The faction slice contains no Boarding Actions detachments.

The local slice omits `Magos Questoris` and `IN THE SHADOW OF GIANTS` for `Questor Forgepact`. Both were resolved against the live Wahapedia 11e Imperial Knights page (`App 11 v2.8.1`, October 2026) on 9 December 2026; the local slice remains authoritative for every other row. `Gate Warden Lance` models the two foundation objectives and defensive line; `Questoris Companions` models additional Oaths and Valour's Reward expend/refresh; `Freeblade Company` grants Feel No Pain 6+ and the Command-phase wound regain; `Dominus Foebreakers` grants `DOMINUS` +1 Hit against units in terrain areas; and `Throne-Bonded Outriders` grants bonded `ARMIGER` units `[IGNORES COVER]` and carries the `armigers` exclusivity tag. `valourstrike-lance` retains `full-tilt` at 2 CP while `freeblade-company-full-tilt` preserves its distinct source id at 1 CP. Non-Character and upgrade Enhancements (`DOMINUS`, `ARMIGER`, `TECH-PRIEST`) are enforced per datasheet, and `Canis Rex` remains rejected as an Epic Hero. Verified locally by [test_imperial_knights_secondary_detachments.gd](../../tests/test_imperial_knights_secondary_detachments.gd); full roster legality and separate-machine LAN validation remain separate gates.

## Rules & Verification Scope

- **Army & Detachment Support**: [imperial_knights_rules.gd](../../scripts/edition_11/imperial_knights_rules.gd) implements `Code Chivalric` (`000008458` — 3 Deeds, 3 Qualities, manual +2 CP vs. random +3 CP Honoured transition), `Super-heavy Walker` (`000008460`), `Valourstrike Lance` (`000001106`, `2 DP`, `Purge the Foe` disposition, `Bold Gallantry` Assault grant), all `4` Valourstrike Enhancements (`bearer-of-the-evanescent-ion`, `bearer-of-the-iron-chalice`, `bearer-of-the-judicants-helm`, `bearer-of-the-lancers-sigil`), `6` Valourstrike Stratagems, `7` Bondsman abilities targeting friendly `ARMIGER` units, `Canis Rex` (`Legendary Freeblade` -1 CP discount, once-per-battle `Chainbreaker`, and `DeadlyDemise.begin` -> `Sir Hekhtur` companion deployment + `Lay Low the Tyrants` deed hold until Hekhtur is also destroyed), Crusader `+15` rapid-fire battle cannon surcharge, Knight Defender `Conversion` 4+ Critical Hit at >18", Knight Castellan `Titan Hunter` Damage re-roll, and data-free `PreparedTraining` materialization covered by [test_imperial_knights.gd](../../tests/test_imperial_knights.gd). The `6` new standard detachments, `22` more Enhancements and `33` more Stratagems live in [imperial_knights_secondary_detachments.gd](../../scripts/edition_11/imperial_knights_secondary_detachments.gd).
- **Legality & Catalog Gates**: All 8 non-Boarding Actions Imperial Knights detachments are catalogued in [detachment_catalog.gd](../../scripts/edition_11/detachment_catalog.gd) with `supported: true`; standalone `sir-hekhtur` admission and `cannot_be_warlord` Warlord checks are enforced in [army_legality.gd](../../scripts/edition_11/army_legality.gd) and [implemented_army_catalog.gd](../../scripts/implemented_army_catalog.gd).
- **Known Limitations**: Stratagem, Oath and Bondsman effects are bounded to their phase/turn flows; `Questor Forgepact` Adeptus Mechanicus muster is a bounded keyword-checked helper and `ally_rules.gd`'s contracts are unchanged; Freeblade Allies remain unsupported (`allow_allies: false`); Questoris/Dominus `170×109 mm` oval footprints use `170 mm` circular proxies; `ForceOrg.json` contains no Imperial Knights miniature meshes; and separate-machine LAN validation remains deferred.

## Datasheet unit abilities (Track A)

All `12` admitted standard Imperial Knights datasheets (`22` Datasheet/Wargear/Primarch ability rows, exposed as `21` unique capability slugs) now have a bounded Track A layer in [imperial_knights_unit_abilities.gd](../../scripts/edition_11/imperial_knights_unit_abilities.gd). Every slug is either wired to a `faction_registry.gd` combat/movement/defence hook or exposed as an explicit stateful helper for the interactive flow that owns its timing; `OWNERSHIP` / `FACTION_RULES_OWNED` records which slugs stay owned by the faction rules module so the same modifier is never applied twice. Effects remain bounded to their phase/turn flows; they do not claim full rules certification or army legality. Verified locally by [test_imperial_knights_datasheet_abilities.gd](../../tests/test_imperial_knights_datasheet_abilities.gd).
