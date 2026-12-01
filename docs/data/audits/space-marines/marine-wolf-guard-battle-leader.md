# Wolf Guard Battle Leader local datasheet scope

## Source identity

Wolf Guard Battle Leader is Space Wolves App datasheet `000004130` in the selected Warhammer 40,000 11th-edition rules. Its facts come from verified local Wahapedia Data Export snapshot `20261029T003124Z`, updated `2026-10-28T23:48:19+03:00`, using specification revision `20260817b`. The source URL is [Wolf Guard Battle Leader](https://wahapedia.ru/wh40k11ed/factions/space-marines/Wolf-Guard-Battle-Leader). The parent manifest SHA-256 is `457067e2a3aa94f341e020792d56dfae4a36fe30272d0daf7eeb1de6ed2dab9d`; the `remaining-space-wolves-slice` manifest SHA-256 is `d7e1cd38ee48ed72c881e42652e3cf185056736f1e373f625411e1e250dda764`, and its catalog SHA-256 is `5d2041467eb03ecc5cdcd508ccf49f9063c871e39d379fa9fb9e2e6ba2581c3e`. The subject slice has zero structural findings; the parent snapshot has 68 unrelated validation findings. Raw export files remain in ignored `.tools/`. Exact files and source facts are recorded in the [machine-readable audit](marine-wolf-guard-battle-leader-audit.json).

## Integrated local scope

The profile is one 80-point model on a 40 mm base with M7, T5, Sv3+, W5, Ld6+, OC1 and a 4+ invulnerable save. It carries ADEPTUS ASTARTES, SPACE WOLVES, TACTICUS, CHARACTER, IMPERIUM and INFANTRY. The Plasma Pistol has standard and Hazardous supercharge modes. Army Preparation independently replaces the Master-crafted Power Weapon with a Thunder Hammer or the Plasma Pistol with a Storm Shield. The Storm Shield adds one Wound at no points cost and preserves the source-listed 4+ invulnerable save.

Tempered Ferocity grants the unit Sustained Hits 1. Its attacks re-roll Hit rolls of 1 against enemy units within 6 inches of this unit; target distance uses nearest base edges. The attack plan carries this reroll into ranged and melee attacks and keeps it target-specific.

Heroic Last Stand applies to this model only. If it is destroyed in the Fight phase before its unit has been selected to fight, a D6 roll of 2+ leaves it on the battlefield with 1 Wound until its unit fights or the phase ends. It uses the shared temporary-casualty flow. Transhuman Strategist makes the Battle Leader eligible to be the Warlord.

The six source-listed Leader targets remain recorded in export order. All six targets can be selected; Wolf Guard Headtakers is a partial profile available at its admitted mixed 6/12-model sizes, while its incompatible Headtakers-only rows remain blocked.

## Verification and limits

The focused local check covers profile and weapon facts, catalog admission, both loadout replacements and restoration, Warlord eligibility, target-bounded attacks and Heroic Last Stand's roll and cleanup windows. The connected offline regression also covers shared casualty retention and current catalog/Leader behavior. See the audit for exact commands, report hashes and remaining certification limits. Network validation, human playtesting and full army legality remain open.

## Saved army equipment - 14 November 2026

Source-listed equipment now persists in the Army Builder per stable model/copy, is validated before materialization and cannot be reconfigured during readiness once frozen. Existing rules, Chapter and event boundaries remain. See [source-option review, exact verification reports and Godot captures](../../../verification/heavy-saved-equipment.md).
