# Full 11th-Edition Army Legality Validation (11 Active Factions)

## Provenance and source boundary

Army legality rules in `scripts/edition_11/army_legality.gd` and `scripts/edition_11/detachment_catalog.gd` are derived from the verified local Wahapedia 11th-edition Data Export snapshots and Core Rules Section 25 (*Muster Your Army*):

- **Core Rules reference**: [Wahapedia 11e Core Rules](https://wahapedia.ru/wh40k11ed/the-rules/core-rules/), Section 25 (*Muster Your Army*).
- **Space Marines snapshot**: `20261021T130623Z` (`.tools/wahapedia/11e/space-marines/20261021T130623Z/`).
  - `Datasheets_keywords.csv` SHA-256: `bdb2431dd3a24d34ec91e1aa1e7ddae9da3565faa18a56abcd8ead5247b4e341`
- **Necrons snapshot**: `20261031T053336Z` (`.tools/wahapedia/11e/necrons/20261031T053336Z/`).
  - `Detachments.csv` SHA-256: `d323c5cc7e025ba8c3c004805fedf1adfbf0126305a770e448287d6280b4c536`
  - `Datasheets.csv` SHA-256: `39ce33b9f3031ca127f6e94a5d1039bafa01c93f843008623b54731f397afb9c`
  - `Datasheets_enhancements.csv` SHA-256: `97cd4bf6aac2064a7555dd04a067095e106ff263d57bf13b9d8e79fbe903158f`
- **Orks snapshot**: `20261031T053336Z` (`.tools/wahapedia/11e/orks/20261031T053336Z-orks-slice/`, source book `000000046` App v1.2).
  - Scoped slice manifest SHA-256: `e1b230898eedfa32c66ec839812270a6a3fc364eee9b95732585c204cf9d40f1`
  - `Datasheets.csv` SHA-256: `353a6c7f769435cc4c3ff5b932a39e3b7bbbc9ed58c0f5316f1b60e98b2cd620`
- **Chaos Knights snapshot**: `20261031T053336Z` (`.tools/wahapedia/11e/chaos-knights/20261031T053336Z-chaos-knights-slice/`, source book `000000070` App v1.2).
  - Scoped slice manifest SHA-256: `5723b9486fb7252183d9eddce1f1a01c09acf98a6357d29fcb7ce418e491cef2`
  - `Datasheets.csv` SHA-256: `4fc4d7a03919937bcb629e7631951c0082134d69ce00653a299507dd860bf9a8`
- **Imperial Knights snapshot**: `20261031T053336Z` (`.tools/wahapedia/11e/imperial-knights/20261031T053336Z-imperial-knights-slice/`, source book `000000034` App v1.2).
  - Scoped slice manifest SHA-256: `681cdc20389686dd3e59920e494580ae9bf61a2c21ca74832a5a42db87dbbc4c`
  - `Datasheets.csv` SHA-256: `81e27202965aa68118b47193aa3279313135054e158203e6f3e953832867d590`
- **Leagues of Votann snapshot**: `20261031T053336Z` (`.tools/wahapedia/11e/leagues-of-votann/20261031T053336Z-leagues-of-votann-slice/`, source book `000000203` Faction Pack v1.2).
  - Scoped slice manifest SHA-256: `7c25aa71c29b35f1ca641cf95897559a0da2e99390d4b80fac4da15c20cac3f0`
  - `Datasheets.csv` SHA-256: `70d7e49ed070f9808aa7c9de96ba85f5d0b638d5cc3d9a47a59763571b7ff149`
- **Drukhari snapshot**: `20261031T053336Z` (`.tools/wahapedia/11e/drukhari/20261031T053336Z-drukhari-slice/`, source book `000000031` App v1.2).
  - Scoped slice manifest SHA-256: `38f8abf4e699d3e8be1eb13446b36d1810ce9ab8ce179781e22380cc98878236`
  - `Datasheets.csv` SHA-256: `92db99e3168670ef1ccf4835955bb32fd03af6382a653ad855634a43163dbf5f`
- **Emperor's Children snapshot**: `20261031T053336Z` (`.tools/wahapedia/11e/emperors-children/20261031T053336Z-emperors-children-slice/`, source book `000000280` App v1.2).
  - Scoped slice manifest SHA-256: `2c13759cbbf08eecc6970e0b4d97c23328828d163bf82243869e9049fd663c98`
  - `Datasheets.csv` SHA-256: `4889f460b90b142a79f35f1d32191b2e9fd53b60a113c1a82f16596019e81111`
- **Genestealer Cults snapshot**: `20261031T053336Z` (`.tools/wahapedia/11e/genestealer-cults/20261031T053336Z-genestealer-cults-slice/`, source book `000000053` App v1.1).
  - Scoped slice manifest SHA-256: `8d1e5cbdec7db26c9822b8a341bbf0a3ee205e338d08906700bf51c427fc8b07`
  - `Datasheets.csv` SHA-256: `94bbc920a6e106addd365cb2a5160e9a133b6d6d6b10b1a60bea22709d4a0b6c`
- **Grey Knights snapshot**: `20261031T053336Z` (`.tools/wahapedia/11e/grey-knights/20261031T053336Z-grey-knights-slice/`, source book `000000013` App v1.1).
  - Scoped slice manifest SHA-256: `442b1a0753bf76fbdb2dcd8edad30431249bb9234024f473c8ce5f7998467fca`
  - `Datasheets.csv` SHA-256: `02e95fe45a80762bbd79018934d6b49b803874c1a39c728695f99aad0ba03420`
- **Adeptus Custodes snapshot**: `20261031T053336Z` (`.tools/wahapedia/11e/adeptus-custodes/20261031T053336Z-adeptus-custodes-slice/`, source book `000000024` App).
  - Scoped slice manifest SHA-256: `de602ea3e5d8ffb30a16bbd2181cd91508d37587695312ed5538d5d55b2a432a`
  - `Datasheets.csv` SHA-256: `fbfbc17253eaebbd5d5c98046f3d97aa498465205b3e4be86474f63ee8a4c760`

Any detachment or faction not implemented in the runtime rules engine fails closed rather than silently substituting unverified rules.

## Enforced 11e Muster Your Army Rules

| Rule | Scope & Enforcement |
|---|---|
| **Battle Size & Points Ceiling** | `incursion` (1,000 pts), `strike_force` (2,000 pts), `onslaught` (3,000 pts), `training` (500 pts), or `custom` (explicit limit). Total points = base/tiered copies (`2nd+`, `3rd+`, `4th+`) + wargear surcharges + Enhancements. |
| **Datasheet Repetition Caps** | `incursion`: 2 copies (4 `BATTLELINE` / `DEDICATED TRANSPORT`). `strike_force`: 3 copies (6 `BATTLELINE` / `DEDICATED TRANSPORT`). `onslaught`: 3 copies (6 `BATTLELINE` / `DEDICATED TRANSPORT`). Conditional `BATTLELINE` grants (e.g., Darkflight Pursuit Outriders) apply. |
| **Epic Hero Uniqueness** | At most 1 copy of any datasheet with `EPIC HERO`. |
| **Warlord Eligibility & Companions** | At least 1 `CHARACTER` unit that is not restricted by `cannot_be_warlord` (e.g., `murderfang`, `sir-hekhtur`). `sir-hekhtur` cannot be selected independently in muster lists (only via `canis-rex` runtime companion rules). Conflicting `SUPREME COMMANDER` units (e.g., Roboute Guilliman + Lion El'Jonson) are rejected; a single `SUPREME COMMANDER` (`roboute-guilliman`, `lion-el-jonson`, `the-silent-king`, `ghazghkull-thraka`, `fulgrim`, `patriarch`, or `trajann-valoris`) must be the Warlord. |
| **Enhancement Caps & Eligibility** | At most **3** Enhancements per army; at most 1 per Character; `EPIC HERO` units cannot take Enhancements; no duplicate Enhancement; Enhancement must belong to the player's declared detachment and eligible Character model (e.g., Leagues of Votann `iron-ambassador` requires an Autoch-pattern combi-bolter bearer; Drukhari Enhancements require non-Epic `archon`, `succubus`, or `haemonculus`; Adeptus Custodes `Lions of the Emperor` `lightning-descent` and `leonine-ferocity` require `shield-captain-in-allarus-terminator-armour`). |
| **Space Marine Chapter Lock** | At most one Chapter Faction keyword across the roster; Chapter-locked detachments (`wrath-of-the-rock`, `darkflight-pursuit`, `inner-circle-task-force`, `fist-of-the-god-emperor`, `vow-sworn-crusaders`, `spearpoint-task-force`) bar conflicting Chapters. |
| **Detachment Points (DP) Budget** | `incursion`: 2 DP (or 1 single 3 DP detachment exception); `strike_force`: 4 DP; `onslaught`: 6 DP. Multi-detachment DP math is validated (`ArmyLegality`) and all selected detachments execute simultaneously at runtime across `DetachmentState`, Space Marines, all 22 non-Marine rules modules, `EffectDescriptorEngine`, `FactionInteractiveActions`, and `MatchSave`. |
| **Support-to-Bodyguard Matching** | Every Support unit (`SupportAttachments.BODYGUARDS` / `CONDITIONAL_BODYGUARDS` for Space Marines, Necron Crypteks, Orks, Genestealer Cults `clamavus`/`locus`/`nexos`/`biophagus`, and Adeptus Custodes `knight-centura`) must have an eligible admitted bodyguard slot (allowing the Apothecary + Lieutenant pair). |
| **Dedicated Transport Passenger Check** | List-check verifies enough embarkable non-transport units exist for each `DEDICATED TRANSPORT` copy; pre-deployment formation seal verifies no `DEDICATED TRANSPORT` starts empty. |
| **Reserves Limits (Formation Seal)** | Combined Reserves points ≤ 50% of battle `points_limit`, and non-Deep-Strike Strategic Reserves ≤ 25% of battle `points_limit`. |
| **Warhammer Legends Gate** | `"matched_play"` rejects `source_scope == "Warhammer Legends"`; `"casual_legends"` permits them with an explicit advisory warning. |

## Explicit Scope Boundaries

- **Allies (M2-B)**: `allow_allies: true` admits `Imperial Knights` (`Freeblades`: up to 1 `TITANIC` or 3 `ARMIGER` models) alongside `IMPERIUM` armies and `Chaos Knights` (`Dreadblades`: up to 1 `TITANIC` or 3 `WAR DOG` models) alongside `CHAOS` armies (`scripts/edition_11/ally_rules.gd`). Allied units cannot be Warlord, cannot take Enhancements, and do not gain or trigger `Code Chivalric` or `Harbingers of Dread`. Factions pending M3 catalog admission (`Agents of the Imperium` `Assigned Agents` `000008452`, `Astra Militarum` `Brood Brothers Auxilia`, and `Legiones Daemonica` `Daemonic Pact` `000008434`) expose explicit contracts that fail closed (`catalog_admitted: false`). Mixed non-allied factions still fail closed.
- **Secondary Detachments (M2-C)**: Added `Canoptek Court` (`Necrons`, `000000816`, 2 DP), `Green Tide` (`Orks`, `000000856`, 1 DP), `Spearhead-at-Arms` (`Imperial Knights`, `000001109`, 2 DP), and `Lords of Dread` (`Chaos Knights`, `000001076`, 2 DP) from the verified local Wahapedia 11e snapshot `.tools/wahapedia/11e/space-marines/20261021T130623Z/`:
  - `Abilities.csv` SHA-256: `4922f4c86c5b3ad31d5651feb4b395255a14912ec361e2296f80364a9a731410`
  - `Detachments.csv` SHA-256: `e8790f57ee8210513102bc736ddd72d24e4a70ddffba6f09d92244d68b12c585`
  - `Detachment_abilities.csv` SHA-256: `92121fb215c41e5ff2c7c33a38c7ca0835f91887fb41670dc6a17694d1c3d7fe`
  - `Enhancements.csv` SHA-256: `7df67f570117355fcf1e4f649b33806b7669456ab2fe839741db0ffc7889026f`
  - `Stratagems.csv` SHA-256: `9e01eb024e3fc851e4717f3a4f649b33806b7669456ab2fe839741db0ffc7889026f`
- **MFM vs. Wahapedia price variance**: Decimus Kill Team (210 vs MFM 190) and Crusader Squad (160/305 vs MFM 150/290) retain Wahapedia runtime prices and emit non-blocking advisory warnings.
- **Historical MFM 1.6 Presets**: Preserved under `RosterValidation` for backwards compatibility with legacy checked-roster tests; not certified for current-Codex competitive play.
