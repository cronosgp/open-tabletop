# Remaining Space Marine Chapter source blockers

The five inventoried 11e Chapter books contain 76 datasheets and all 76 now have runtime profiles. Wolf Guard Headtakers is partial: the official MFM maps four exact role mixes, and the compatible mixed rows are admitted. The Headtakers-only rows conflict with the selected Wahapedia composition, while other source-permitted role mixes have no explicit MFM cost and remain unpriced. Talonstrike Kill Team's earlier page/export characteristic mismatch is resolved for the current source capture and its local scope is integrated. Source evidence, snapshot hashes and remaining configuration blockers are recorded in the [machine-readable audit](space-marine-chapter-source-blockers-audit.json).

## Wolf Guard Headtakers — `000004131`

The selected Wahapedia composition requires 3–6 Hunting Wolves and 3–6 Wolf Guard Headtakers. Its cost table and local Data Export repeat both six-model prices without identifying the model mix. The official [Munitorum Field Manual](https://mfm.warhammer-community.com/en/space-wolves) now labels all four mixes. This maps all four MFM cost rows: the two mixed rows match the selected Wahapedia minimum, while the Headtakers-only rows do not. Although Wahapedia allows 3–6 models of each role, MFM v1.0 supplies no explicit price row for other role-count combinations; runtime admits only the exact priced 3+3 and 6+6 mixes and leaves other mixes unpriced. Its six source-listed Leader endpoints are selectable for the admitted profiles. See the [Headtakers sheet audit](data/audits/space-marines/marine-wolf-guard-headtakers.md) and [machine-readable source/hash audit](data/audits/space-marines/marine-wolf-guard-headtakers-audit.json).

Update, 29 October 2026: the official [Munitorum Field Manual](https://mfm.warhammer-community.com/en/space-wolves) labels the duplicated cost rows by model mix, resolving the cost mapping:

| MFM-listed composition | Models | 1st–2nd unit cost | 3rd+ unit cost | Matches Wahapedia composition |
|---|---:|---:|---:|---|
| 3 Wolf Guard Headtakers | 3 | 85 pts | 95 pts | No |
| 3 Wolf Guard Headtakers + 3 Hunting Wolves | 6 | 115 pts | 125 pts | Yes |
| 6 Wolf Guard Headtakers | 6 | 170 pts | 180 pts | No |
| 6 Wolf Guard Headtakers + 6 Hunting Wolves | 12 | 230 pts | 240 pts | Yes |

The Headtakers-only options conflict with Wahapedia's selected minimum composition of 3–6 models of each type. Only the exact mixed 3+3 and 6+6 configurations have MFM costs and fit both sources. The 3- and 6-Headtaker-only rows conflict with the Wahapedia minimum; other role-count combinations allowed by the broad 3–6 composition range have no explicit MFM cost row. Runtime admits the two priced compatible mixes and does not infer costs for the rest.

The structurally valid subject slice records both model profiles, four weapon profiles, role-specific composition, the shield replacement, all four abilities and all six Leader endpoint identities with source-file hashes. Local integration covers the two admitted sizes, role stats/weapons, each ability, independent post-split quarry marks, all six public Leader attachments and construction exposure of only the two priced compatible mixes and rejection of incompatible or unpriced mixes. Current page/export and MFM v1.0 checks are complete for this sheet; exact oval-base geometry, human playtesting and full roster legality remain open. See the [Headtakers sheet audit](data/audits/space-marines/marine-wolf-guard-headtakers.md).

## Resolved source record: Talonstrike Kill Team — `000003874`

The current Wahapedia 11e page and the timestamp-bracketed local Data Export agree on the model rows: the Sergeant and Intercessors have M12/T5/W2, while Heavy Intercessors have M10/T6/W3. The clean subject slice has zero structural validation errors. The profile is admitted and its source-bounded local scope passed; see the [Talonstrike sheet report](data/audits/space-marines/marine-talonstrike-kill-team.md) and [machine-readable source/hash audit](data/audits/space-marines/marine-talonstrike-kill-team-audit.json). The overall parent export still contains 68 unrelated structural findings, so this resolution is limited to the Talonstrike source slice.

## Remaining work

- Keep incompatible Headtakers-only and unpriced role-mix configurations out of construction unless the selected Wahapedia/MFM sources provide a compatible composition and explicit price; the two priced mixed configurations and all six Leader endpoints are integrated locally. **Re-check 15 December 2026:** the verified local Wahapedia 11e Space Wolves/Wolf Guard Headtakers slice still contains no role-mixed price rows for combinations beyond the already mapped MFM 3+3/6+6 rows; unpriced mixes therefore remain explicitly fail-closed (`tests/test_wolf_guard_headtakers.gd`).
- Complete human playtesting for the partial Headtakers scope.
- Keep Decimus Kill Team's five-model size out of construction until its listed cost agrees with the six-model minimum composition.
- Keep Crusader Squad's route/coherency search bounded: obstacle/waypoint and coherent-placement search uses finite candidate sets and shared-geometry validation, with multi-transition vertical routing through supported floors; `test_crusader_squad.gd` now includes deterministic multi-model coherency-around-terrain and ground-detour regressions, and MovementPathfinder enforces Pivot Value within the same allowance. Arbitrary terrain networks and exhaustive whole-formation completeness remain open.
- Continue cross-sheet Chapter and roster restriction checks, then perform catalog-wide network validation and human playtesting.

The current inventory is 161 standard Chapter/shared datasheets, 161 runtime profiles and 159 complete local datasheet scopes. Two scopes remain partial: Crusader Squad's bounded movement/coherency coverage and Wolf Guard Headtakers' other source-permitted role mixes without explicit MFM prices and exact oval-base interactions. Decimus Kill Team is complete for its legal ten-model profile; its impossible five-model source-cost row is blocked. The three current Wahapedia pages and clean source slices were rechecked on 30 October. No Chapter runtime record is missing. Forge World, Legends, Boarding Actions and alternate modes require separate inventories. Do not substitute another edition, imported profile, memory or guessed model split to clear a source conflict. Network and human verification remain distinct from passing local checks.
