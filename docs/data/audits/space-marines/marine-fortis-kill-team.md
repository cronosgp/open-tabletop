# Fortis Kill Team

Fortis Kill Team is admitted from the Deathwatch App datasheet `000002780` in the verified Wahapedia 11th-edition export. The source page was checked on 28 October 2026; the fixed profile and equipment facts below are bounded to snapshot `20261021T130623Z`, specification revision `20260817b`.

## Profile and composition

The unit contains ten models, costs 210 points for the first or second copy and 225 points for each later copy, and uses M6", T5, Sv3+, W2, Ld6+, OC2 on 32 mm bases. The export composition is one Castellan/Superfrag carrier, one Kill Team Sergeant, two Plasma Incinerator Intercessors, two Deathwatch Bolt Rifle Intercessors, two Heavy Bolt Pistol/Chainsword Intercessors and two Pyreblaster Intercessors.

The runtime profile exposes all listed ranged and melee weapon profiles, including both Plasma Incinerator and Plasma Pistol modes, both Grenade Launcher modes, and the Superfrag, Superkrak and Vengor launcher profiles. Setup choices preserve the export's model-specific restrictions: the Sergeant's listed melee and ranged replacements, one Grenade Launcher per five models on eligible Deathwatch Bolt Rifle carriers, one Plasma Pistol replacement across the two Plasma Incinerator models, and the unique launcher carrier's choice of Superkrak or Vengor.

## Rules and attachments

Fortis Doctrines gives the unit's attacks +1 to Hit against an enemy unit below its Starting Strength. It also gives +1 to Wound against an enemy unit at or below half-strength. The implementation counts living models, so wounds lost by a surviving multi-wound model do not lower the tier. The modifiers go through the shared attack plan's normal modifier caps and ignores. Combat Doctrines is inherited as the faction ability.

The source lists Captain, Chaplain, Librarian, Techmarine, Watch Master and Watch Captain Artemis as Leader endpoints, and Ancient, Apothecary, Judiciar and Lieutenant as Support endpoints. All ten relations are represented in the local link maps; this does not imply that every endpoint's rules or every army attachment combination is certified.

## Local evidence and limits

The focused Fortis suite checks source identity and hashes, profile and weapon data, composition, construction price, public setup options and their limits, ownership rejection, attack modifiers at all three target-strength tiers, and the one-model damaged-target boundary. Fortis, construction catalog, capabilities, current unit abilities, Marine Leader links and contact actions passed 8/8 targeted processes at `.tools/verification/20261028T230231390978Z/results.json` (SHA-256 `876e1b8ec45263712179e9cb46a36fca342833c7bccae2bb2fcb436a5f8e2995`; network disabled, legacy starter staged, no cleanup diagnostics).

## Saved-equipment migration — 15 November 2026

The per-model Army Workshop migration is documented separately in [Fortis saved-equipment evidence](../../../verification/fortis-saved-equipment.md). It binds the exact saved fields and option groups to the verified local 11e export while retaining the profile factory's earlier origin snapshot. The implementation reuses the existing factory, copy prices, composition and Fortis rules; this migration adds neither rules effects nor points. Its local verifier and actual UI captures do not certify complete Fortis rules, army legality, event costs or sculpt matching.

This closes only Fortis's declared source-bounded local scope. Network validation, human playtesting, complete Space Marine army legality and full-match certification remain open. The current chapter inventory still lacks seven Deathwatch and 21 Space Wolves runtime profiles. Forge World, Legends, Boarding Actions and other modes remain separate inventories. See the [machine-readable source/hash audit](marine-fortis-kill-team-audit.json).
