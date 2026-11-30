# Standard 11th-edition faction inventory

Snapshot checked locally on 31 October 2026 against Wahapedia's 11e Data Export, updated `2026-10-30T22:19:16+03:00`. Parent manifest SHA-256: `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`. All 22 CSV file hashes matched the manifest. The parent export has 68 global structural findings, so these counts are an inventory only; each book needs a clean subject-scoped slice validation before its datasheet facts enter runtime construction.

Counts are unique, non-virtual datasheet IDs in each active 11e App, Faction Pack or Codex; support-only datasheets count as datasheets. The ranked list excludes Legends, alternate modes, and source books whose export metadata is edition 0; these are tracked as separate scopes, not treated as absent.

## Admitted runtime factions (`457` selectable profiles across `11` factions)

As of 30 November 2026, **11** factions totaling **457** selectable profiles (with **3** explicit exclusions: `convergence-of-dominion/1-models`, `decimus-kill-team/5-models`, and companion-only `sir-hekhtur`) are admitted into the consolidated runtime catalog (`scripts/implemented_army_catalog.gd`) with `260/260` source-reviewed saved-equipment schemas (`197` fixed-equipment profiles, `0` awaiting migration, `0` stale, `0` unclassified):

| Faction | Source book ID | Slice manifest / Catalog SHA-256 | Admitted profiles | Notes & exclusions |
|---|---|---|---:|---|
| Space Marines | Shared Codex + 5 Chapter books | Per-sheet audits | 185 | 161 standard + 24 Warhammer Legends profiles (192 current page-indexed datasheet identities total; see [Space Marine extended inventory](space-marine-extended-inventory.md) and [Space Marines coverage](../space-marines-coverage.md)); `decimus-kill-team/5-models` remains excluded. |
| Necrons | `000000029` (App v1.2) | `651601ce1262894f1fb5f20429daab8e88e0eab6fd8260b5b40041dc9dfbaae4` / `cee4e1ebfb73eda7c9596be33c4fed12fc421ed15f02932e11a948758078283f` | 51 | `51/51` Necrons datasheets admitted (50 full + partial `convergence-of-dominion` 2/3-model configurations); `convergence-of-dominion/1-models` remains excluded. See [Necrons coverage](necrons-coverage.md). |
| Orks | `000000046` (App v1.2) | `e1b230898eedfa32c66ec839812270a6a3fc364eee9b95732585c204cf9d40f1` / `23d403a227ecaaeedd0c78492e0210e5f0b347f78faaee7549dee2d4a3bd9cb9` | 54 | `54/54` standard datasheets admitted (`23` saved schemas, `31` fixed); 12 Legends (`000000377`) and 1 Forge World (`000000378`) remain excluded. See [Orks coverage](orks-coverage.md). |
| Chaos Knights | `000000070` (App v1.2) | `5723b9486fb7252183d9eddce1f1a01c09acf98a6357d29fcb7ce418e491cef2` / `e61d4472d0b378f5621db43e747ae69207d638c9c052b0e61760af4cfbc877fb` | 11 | `11/11` datasheets admitted (`8` saved schemas, `3` fixed). See [Chaos Knights coverage](chaos-knights-coverage.md). |
| Imperial Knights | `000000034` (App v1.2) | `681cdc20389686dd3e59920e494580ae9bf61a2c21ca74832a5a42db87dbbc4c` / `12dfb6e3088a494784deb553d8fca238dbc4bb33543af56aedbca9cbbaf2957c` | 12 | `12/12` muster datasheets admitted (`10` saved schemas, `2` fixed) out of 13 book rows; `Sir Hekhtur` (`000002770`) stays excluded from muster construction as Canis Rex's runtime companion. See [Imperial Knights coverage](imperial-knights-coverage.md). |
| Leagues of Votann | `000000203` (Faction Pack v1.2) | `7c25aa71c29b35f1ca641cf95897559a0da2e99390d4b80fac4da15c20cac3f0` / `4137087c3a2c51290829c8979614733c8fa86d058c7e15a48e85130a2ad9e94e` | 22 | `22/22` datasheets admitted (`16` saved schemas, `6` fixed). See [Leagues of Votann coverage](leagues-of-votann-coverage.md). |
| Drukhari | `000000031` (App v1.2) | `38f8abf4e699d3e8be1eb13446b36d1810ce9ab8ce179781e22380cc98878236` / `05a8915131ca39b09491223d0580aac018e333a5bbd85513652a5cec4a8309af` | 23 | `23/23` standard datasheets admitted (`17` saved schemas, `6` fixed); uncosted Warhammer Legends `Urien Rakarth` (`000000642`, book `000000384`) excluded. See [Drukhari coverage](drukhari-coverage.md). |
| Emperor's Children | `000000280` (App v1.2) | `2c13759cbbf08eecc6970e0b4d97c23328828d163bf82243869e9049fd663c98` / `ed76873e6e04ca54244d8e4057b485cccf8e542058fcef488c89f4831715a29d` | 23 | `23/23` `EC` datasheets admitted (`14` saved schemas, `9` fixed); duplicate cross-reference CSM `Noise Marines` (`000004099`) excluded. See [Emperor's Children coverage](emperors-children-coverage.md). |
| Genestealer Cults | `000000053` (App v1.1) | `8d1e5cbdec7db26c9822b8a341bbf0a3ee205e338d08906700bf51c427fc8b07` / `e7eb750925556dc2e383710ff0f2a30694eba8ca7373b25818120c0542144337` | 24 | `24/24` datasheets admitted (`8` saved schemas, `16` fixed; `19` Leader + `17` Support links). See [Genestealer Cults coverage](genestealer-cults-coverage.md). |
| Grey Knights | `000000013` (App v1.1) | `442b1a0753bf76fbdb2dcd8edad30431249bb9234024f473c8ce5f7998467fca` / `b15fd9663dfbd92edb589955e64723e218eac53c6237e4d6c115642b555c91fa` | 25 | `25/25` standard datasheets admitted (`20` saved schemas, `5` fixed; `8` shared vehicle/walker slugs prefixed `grey-knights-*`); uncosted Legends `Kaldor Draigo` (`000000373`) & `Brother-captain Stern` (`000000377`, book `000000364`) excluded. See [Grey Knights coverage](grey-knights-coverage.md). |
| Adeptus Custodes | `000000024` (App) | `de602ea3e5d8ffb30a16bbd2181cd91508d37587695312ed5538d5d55b2a432a` / `e1f7c6df96574a85c6a80a5a2d7f999b090c006846d3ef3b7de629e3a1257efa` | 27 | `27/27` standard datasheets admitted (`18` saved schemas, `9` fixed; `17` Leader + `3` `knight-centura` Support links); 5 uncosted Legends/Imperial Armour (`000000397`) excluded. See [Adeptus Custodes coverage](adeptus-custodes-coverage.md). |

All eleven active slices reported zero scoped structural findings. Note that local admission and source-bounded unit checks establish clean profile/equipment/core-mechanic execution locally; Allies (`allow_allies: false`), secondary detachments beyond each faction's implemented primary detachment, miniature mesh parity in `ForceOrg.json`, and separate-machine LAN validation remain open.

## Remaining standard factions

| Order | Faction | Source book ID | Datasheets |
|---:|---|---|---:|
| 1 | Imperial Agents | `000000259` | 29 |
| 2 | World Eaters | `000000210` | 31 |
| 3 | Adepta Sororitas | `000000112` | 33 |
| 4 | Thousand Sons | `000000027` | 35 |
| 5 | Death Guard | `000000014` | 37 |
| 6 | Adeptus Mechanicus | `000000015` | 39 |
| 6 | T'au Empire | `000000028` | 39 |
| 8 | Chaos Daemons | `000000025` | 53 |
| 9 | Tyranids | `000000020` | 64 |
| 10 | Chaos Space Marines | `000000012` | 82 |
| 11 | Aeldari | `000000186` | 88 |
| 12 | Astra Militarum | `000000016` | 120 |

The five Space Marine Chapter books remain consolidated into the 161-profile standard Marine audit: shared Codex (85), Black Templars (15), Blood Angels (14), Dark Angels (16), Deathwatch (10) and Space Wolves (21). Deathwatch therefore does not appear as an unstarted faction above. See [Space Marine coverage](../space-marines-coverage.md).

This ranking does not mark any remaining faction or datasheet ready for use. Before adding a remaining faction to the current runtime catalog, validate its source-book slice, reconcile every supported composition and price, implement required rules or keep the affected profile unavailable, and run local admission/combat checks. Final network validation stays deferred to integration.
