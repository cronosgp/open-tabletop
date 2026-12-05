# Standard 11th-edition faction inventory

Snapshot checked locally against Wahapedia's 11e Data Export (updated `2026-10-30T22:19:16+03:00`, parent manifest SHA-256 `e292e43a4dc90ed529c60ac988d7f3351ae287a6bdfa8b85e9c818806b9020ef`, all 22 CSV file hashes verified). Because raw multi-faction books also cross-reference allied proxy copies (`subject_datasheet_ids` vs `Datasheets.csv` `faction_id == target`), every M2/M3 slice admits strictly self-faction standard datasheets while excluding Legends, uncosted/external sheets, and Boarding Actions detachments.

## Admitted runtime factions (`992` selectable profiles across `23 / 23` standard factions)

As of 3 December 2026, all **23** standard 11th-edition factions totaling **992** selectable profiles (with **3** explicit exclusions: `convergence-of-dominion/1-models`, `decimus-kill-team/5-models`, and companion-only `sir-hekhtur`) are admitted into the consolidated runtime catalog (`scripts/implemented_army_catalog.gd`) with `548 / 548` source-reviewed saved-equipment schemas (`444` fixed-equipment profiles, `0` awaiting migration, `0` stale, `0` unclassified):

| Faction | Source book ID | Slice manifest / Catalog SHA-256 | Admitted profiles | Notes & exclusions |
|---|---|---|---:|---|
| Space Marines | Shared Codex + 5 Chapter books | Per-sheet audits | 185 | 161 standard + 24 Warhammer Legends profiles; `decimus-kill-team/5-models` remains excluded. See [Space Marines coverage](../space-marines-coverage.md). |
| Necrons | `000000029` (App v1.2) | `651601ce1262` / `cee4e1ebfb73` | 51 | `51/51` Necrons datasheets admitted; `convergence-of-dominion/1-models` excluded. See [Necrons coverage](necrons-coverage.md). |
| Orks | `000000046` (App v1.2) | `e1b230898eed` / `23d403a227ec` | 54 | `54/54` standard datasheets admitted (`23` saved, `31` fixed); 12 Legends & 1 FW excluded. See [Orks coverage](orks-coverage.md). |
| Chaos Knights | `000000070` (App v1.2) | `5723b9486fb7` / `e61d4472d0b3` | 11 | `11/11` datasheets admitted (`8` saved, `3` fixed). See [Chaos Knights coverage](chaos-knights-coverage.md). |
| Imperial Knights | `000000034` (App v1.2) | `681cdc203896` / `12dfb6e3088a` | 12 | `12/12` muster datasheets admitted (`10` saved, `2` fixed); companion `Sir Hekhtur` excluded from muster. See [Imperial Knights coverage](imperial-knights-coverage.md). |
| Leagues of Votann | `000000203` (Faction Pack v1.2) | `7c25aa71c29b` / `4137087c3a2c` | 22 | `22/22` datasheets admitted (`16` saved, `6` fixed). See [Leagues of Votann coverage](leagues-of-votann-coverage.md). |
| Drukhari | `000000031` (App v1.2) | `38f8abf4e699` / `05a8915131ca` | 23 | `23/23` standard datasheets admitted (`17` saved, `6` fixed); Legends `Urien Rakarth` excluded. See [Drukhari coverage](drukhari-coverage.md). |
| Emperor's Children | `000000280` (App v1.2) | `2c13759cbbf0` / `ed76873e6e04` | 23 | `23/23` `EC` datasheets admitted (`14` saved, `9` fixed); CSM `Noise Marines` (`000004099`) excluded. See [Emperor's Children coverage](emperors-children-coverage.md). |
| Genestealer Cults | `000000053` (App v1.1) | `8d1e5cbdec7d` / `e7eb75092555` | 24 | `24/24` datasheets admitted (`8` saved, `16` fixed; `19` Leader + `17` Support links). See [Genestealer Cults coverage](genestealer-cults-coverage.md). |
| Grey Knights | `000000013` (App v1.1) | `442b1a0753bf` / `b15fd9663dfb` | 25 | `25/25` standard datasheets admitted (`20` saved, `5` fixed; `8` disambiguated `grey-knights-*`); Legends excluded. See [Grey Knights coverage](grey-knights-coverage.md). |
| Adeptus Custodes | `000000024` (App) | `de602ea3e5d8` / `e1f7c6df9657` | 27 | `27/27` standard datasheets admitted (`18` saved, `9` fixed); 5 uncosted Legends/IA excluded. See [Adeptus Custodes coverage](adeptus-custodes-coverage.md). |
| Imperial Agents | `000000259` (Faction Pack v1.3) | `f3e4c5dc498e` / `68f74f472223` | 29 | `29/29` self-faction `AoI` datasheets (`16` saved, `13` fixed) + `Assigned Agents` allied costs. See [Imperial Agents coverage](imperial-agents-coverage.md). |
| Chaos Daemons | `000000025` (App v1.1) | `de66325a8194` / `0c5321d3d2ef` | 53 | `53/53` self-faction `CD` datasheets (`12` saved, `41` fixed) + `Daemonic Pact`. See [Chaos Daemons coverage](chaos-daemons-coverage.md). |
| World Eaters | `000000210` (App v1.2) | `df63e64b59a7` / `e4bc61ba78b3` | 30 | `30/30` self-faction `WE` datasheets (`17` saved, `13` fixed). See [World Eaters coverage](world-eaters-coverage.md). |
| Thousand Sons | `000000027` (App v1.2) | `c44486940d44` / `0944c6103556` | 34 | `34/34` self-faction `TS` datasheets (`21` saved, `13` fixed). See [Thousand Sons coverage](thousand-sons-coverage.md). |
| Death Guard | `000000014` (App v1.2) | `4119cff126c3` / `8fa23f1967ea` | 36 | `36/36` self-faction `DG` datasheets (`14` saved, `22` fixed). See [Death Guard coverage](death-guard-coverage.md). |
| Adepta Sororitas | `000000112` (Faction Pack v1.4) | `ba6ff877d630` / `03f785c94b2c` | 33 | `33/33` self-faction `AS` datasheets (`20` saved, `13` fixed). See [Adepta Sororitas coverage](adepta-sororitas-coverage.md). |
| Adeptus Mechanicus | `000000015` (Faction Pack v1.4) | `f5ff13a7816b` / `8af408be05db` | 34 | `34/34` self-faction `AdM` datasheets (`19` saved, `15` fixed). See [Adeptus Mechanicus coverage](adeptus-mechanicus-coverage.md). |
| T'au Empire | `000000028` (App v1.2) | `b42383cfadbe` / `be51d42b6d2a` | 39 | `39/39` self-faction `TAU` datasheets (`28` saved, `11` fixed). See [T'au Empire coverage](tau-empire-coverage.md). |
| Tyranids | `000000020` (Faction Pack v1.3) | `ad3398d2f31a` / `5dfdda258067` | 50 | `50/50` self-faction `TYR` datasheets (`11` saved, `39` fixed); `14` `GC` ally-proxy copies excluded. See [Tyranids coverage](tyranids-coverage.md). |
| Chaos Space Marines | `000000012` (App v1.2) | `9f38e6abfeef` / `5c1f24c694de` | 54 | `54/54` self-faction `CSM` datasheets (`29` saved, `25` fixed); `21` `CD` + `7` `QT` ally-proxy copies & `24` external IDs excluded. See [Chaos Space Marines coverage](chaos-space-marines-coverage.md). |
| Aeldari | `000000186` (Faction Pack v1.4) | `df9dde169a1a` / `fe52b3ee9e2e` | 74 | `74/74` self-faction `AE` datasheets (`47` saved, `27` fixed); `14` `DRU` ally-proxy copies excluded. See [Aeldari coverage](aeldari-coverage.md). |
| Astra Militarum | `000000016` (App v1.2) | `bb6b32d31294` / `3a374f456bb2` | 69 | `69/69` self-faction `AM` datasheets (`54` saved, `15` fixed) + `Brood Brothers Auxilia`; `51` `GC` ally-proxy copies excluded. See [Astra Militarum coverage](astra-militarum-coverage.md). |

All twenty-three active slices reported zero scoped structural findings. Note that local admission and source-bounded unit checks establish clean profile, saved-equipment, Leader-binding, and core faction/detachment execution locally; secondary detachments beyond each faction's implemented detachment(s), full official cross-faction interaction rules, miniature mesh parity in `ForceOrg.json`, human playtests, and separate-machine LAN validation remain open.

The five Space Marine Chapter books remain consolidated into the 161-profile standard Marine audit: shared Codex (85), Black Templars (15), Blood Angels (14), Dark Angels (16), Deathwatch (10) and Space Wolves (21). See [Space Marine coverage](../space-marines-coverage.md).
