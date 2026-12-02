# Talonstrike Kill Team

Talonstrike Kill Team is admitted from the Deathwatch App datasheet `000003874`. The current Wahapedia 11e page and timestamp-bracketed local Data Export now agree on the model-characteristic assignments. The previously recorded page/export mismatch is resolved for this source capture. The source page was checked on 29 October 2026; the verified export is snapshot `20261029T072022Z-final-integration`, with export timestamp `2026-10-28T23:48:19+03:00` and specification revision `20260817b`.

## Profile and equipment

The ten-model unit contains one Kill Team Sergeant, four Kill Team Heavy Intercessors and five Kill Team Intercessors, all with Jump Packs. The Sergeant and Intercessors use M12", T5, Sv3+, W2, Ld6+, OC1 and 32 mm bases. Heavy Intercessors use M10", T6, Sv3+, W3, Ld6+, OC1 and 40 mm bases. The unit costs 280 points for its first two copies and 300 points for its third copy, with a three-copy limit.

The Sergeant carries a Chainsword and Heavy Bolt Pistol by default. The Sergeant may replace its Chainsword with a Power Fist or Power Weapon, and its Heavy Bolt Pistol with a Hand Flamer or Plasma Pistol. One Intercessor per five models may replace its Heavy Bolt Pistol with a Plasma Pistol, so this ten-model unit permits two. Each Heavy Intercessor may replace its Assault Bolters with Plasma Exterminators. New Army Workshop lists save each model's choices and carry them into the match; older or in-flight unit records retain the public unit-preparation path. Ranged and melee attacks retain their source profiles, including both Plasma Pistol and Plasma Exterminator modes. The saved-equipment migration is documented in the [Talonstrike Workshop evidence](../../../verification/talonstrike-saved-equipment.md).

## Rules and attachments

The unit receives Deep Strike and Combat Doctrines. Talonstrike Doctrines gives its attacks +1 AP in the turn it is set up on the battlefield; melee attacks also gain Lance for that turn. The shared attack plan applies the AP change and routes Lance's +1-to-Wound effect through the normal Charge rule path. Both Captain With Jump Pack and Chaplain With Jump Pack are source-listed Leader targets and are recorded in the Chapter attachment map.

## Local evidence and limits

The focused Talonstrike suite checks source identity and export hashes, the model rows, bases, weapon profiles, options and copy prices, construction admission, materialization for both players, public reversible equipment choices and limits, both Leader links, and the setup-turn AP/Lance behavior. Talonstrike and the catalog, capability, current ability and Leader-link regressions passed 7/7 targeted processes at `.tools/verification/20261029T074509411414Z/results.json` (SHA-256 `94E5F7933CFE3878BDAACF2A8DCEEC891E23EF906B8C9F0E91D6BFC256ECC6DD`; network disabled; the pinned legacy starter was staged by the selected catalog/capability suites; no headless cleanup diagnostics).

This closes Talonstrike's source-bounded local datasheet scope. The whole Space Marine inventory still has one source-blocked Chapter sheet, Crusader Squad remains partial, and cross-sheet roster legality, catalog-wide network validation, human playtesting and full-match certification remain open. The parent Data Export has 68 unrelated structural findings; Talonstrike's isolated subject slice is structurally valid with zero errors. See the [machine-readable source and hash audit](marine-talonstrike-kill-team-audit.json).
