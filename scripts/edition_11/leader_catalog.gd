extends RefCounted
## Shared, read-only leader identity facts used by rules and attachment setup.

## Leader definition_id -> bodyguard definition_ids they may lead. Necron pairs are validated against the verified local Necron App v1.2 source datasheet IDs in tests/test_necron_warriors_current.gd; Marine pairs are exercised by the per-character and attachment suites under tests/. Source policy: docs/data/source-assessment.md.
const ATTACHMENTS := {
	"40kdc:11e:adeptus-astartes:captain": ["40kdc:11e:adeptus-astartes:intercessor-squad", "40kdc:11e:adeptus-astartes:terminator-squad", "40kdc:11e:adeptus-astartes:inner-circle-companions"],
	"40kdc:11e:adeptus-astartes:captain-on-bike": ["40kdc:11e:adeptus-astartes:outrider-squad", "40kdc:11e:adeptus-astartes:ravenwing-black-knights"],
	"40kdc:11e:adeptus-astartes:chaplain-on-bike": ["40kdc:11e:adeptus-astartes:outrider-squad", "40kdc:11e:adeptus-astartes:ravenwing-black-knights"],
	"40kdc:11e:adeptus-astartes:sammael": ["40kdc:11e:adeptus-astartes:outrider-squad", "40kdc:11e:adeptus-astartes:ravenwing-black-knights"],
	"40kdc:11e:adeptus-astartes:commander-dante": ["40kdc:11e:adeptus-astartes:assault-intercessors-with-jump-packs", "40kdc:11e:adeptus-astartes:vanguard-veteran-squad-with-jump-packs", "40kdc:11e:adeptus-astartes:sanguinary-guard"],
	"40kdc:11e:adeptus-astartes:ravenwing-command-squad": ["40kdc:11e:adeptus-astartes:outrider-squad", "40kdc:11e:adeptus-astartes:ravenwing-black-knights"],
	"40kdc:11e:adeptus-astartes:judiciar": ["40kdc:11e:adeptus-astartes:inner-circle-companions"],
	"40kdc:11e:adeptus-astartes:ancient": ["40kdc:11e:adeptus-astartes:inner-circle-companions"],
	"40kdc:11e:adeptus-astartes:chaplain": ["40kdc:11e:adeptus-astartes:inner-circle-companions"],
	"40kdc:11e:adeptus-astartes:asmodai": ["40kdc:11e:adeptus-astartes:inner-circle-companions", "40kdc:11e:adeptus-astartes:bladeguard-veteran-squad", "40kdc:11e:adeptus-astartes:infernus-squad", "40kdc:11e:adeptus-astartes:intercessor-squad", "40kdc:11e:adeptus-astartes:assault-intercessor-squad", "40kdc:11e:adeptus-astartes:hellblaster-squad", "40kdc:11e:adeptus-astartes:sternguard-veteran-squad"],
	"40kdc:11e:adeptus-astartes:azrael": ["40kdc:11e:adeptus-astartes:assault-intercessor-squad", "40kdc:11e:adeptus-astartes:bladeguard-veteran-squad", "40kdc:11e:adeptus-astartes:company-heroes", "40kdc:11e:adeptus-astartes:hellblaster-squad", "40kdc:11e:adeptus-astartes:infernus-squad", "40kdc:11e:adeptus-astartes:intercessor-squad", "40kdc:11e:adeptus-astartes:sternguard-veteran-squad", "40kdc:11e:adeptus-astartes:inner-circle-companions"],
	"40kdc:11e:adeptus-astartes:belial": ["40kdc:11e:adeptus-astartes:terminator-assault-squad", "40kdc:11e:adeptus-astartes:terminator-squad", "40kdc:11e:adeptus-astartes:deathwing-knights", "40kdc:11e:adeptus-astartes:deathwing-terminator-squad"],
	"40kdc:11e:adeptus-astartes:ezekiel": ["40kdc:11e:adeptus-astartes:inner-circle-companions", "40kdc:11e:adeptus-astartes:bladeguard-veteran-squad", "40kdc:11e:adeptus-astartes:infernus-squad", "40kdc:11e:adeptus-astartes:intercessor-squad", "40kdc:11e:adeptus-astartes:assault-intercessor-squad", "40kdc:11e:adeptus-astartes:hellblaster-squad", "40kdc:11e:adeptus-astartes:sternguard-veteran-squad"],
	"40kdc:11e:adeptus-astartes:lazarus": ["40kdc:11e:adeptus-astartes:inner-circle-companions", "40kdc:11e:adeptus-astartes:infernus-squad", "40kdc:11e:adeptus-astartes:sternguard-veteran-squad", "40kdc:11e:adeptus-astartes:intercessor-squad", "40kdc:11e:adeptus-astartes:assault-intercessor-squad", "40kdc:11e:adeptus-astartes:hellblaster-squad", "40kdc:11e:adeptus-astartes:bladeguard-veteran-squad"],
	"40kdc:11e:adeptus-astartes:lieutenant": ["40kdc:11e:adeptus-astartes:inner-circle-companions"],
	"40kdc:11e:adeptus-astartes:librarian": ["40kdc:11e:adeptus-astartes:inner-circle-companions"],
	"40kdc:11e:adeptus-astartes:apothecary": ["40kdc:11e:adeptus-astartes:inner-circle-companions"],
	"40kdc:11e:adeptus-astartes:kaius-konorius": ["40kdc:11e:adeptus-astartes:sternguard-veteran-squad", "40kdc:11e:adeptus-astartes:bladeguard-veteran-squad", "40kdc:11e:adeptus-astartes:assault-intercessor-squad", "40kdc:11e:adeptus-astartes:victrix-honour-guard"],
	"40kdc:11e:adeptus-astartes:marneus-calgar": ["40kdc:11e:adeptus-astartes:bladeguard-veteran-squad", "40kdc:11e:adeptus-astartes:terminator-assault-squad", "40kdc:11e:adeptus-astartes:infernus-squad", "40kdc:11e:adeptus-astartes:vanguard-veteran-squad", "40kdc:11e:adeptus-astartes:intercessor-squad", "40kdc:11e:adeptus-astartes:heavy-intercessor-squad", "40kdc:11e:adeptus-astartes:terminator-squad", "40kdc:11e:adeptus-astartes:assault-intercessor-squad", "40kdc:11e:adeptus-astartes:aggressor-squad", "40kdc:11e:adeptus-astartes:sternguard-veteran-squad", "40kdc:11e:adeptus-astartes:company-heroes", "40kdc:11e:adeptus-astartes:victrix-honour-guard", "40kdc:11e:adeptus-astartes:eradicator-squad-with-heavy-bolters", "40kdc:11e:adeptus-astartes:eradicator-squad-with-melta-rifles"],
	"40kdc:11e:adeptus-astartes:kor-sarro-khan": ["40kdc:11e:adeptus-astartes:bladeguard-veteran-squad", "40kdc:11e:adeptus-astartes:sternguard-veteran-squad", "40kdc:11e:adeptus-astartes:intercessor-squad", "40kdc:11e:adeptus-astartes:assault-intercessor-squad", "40kdc:11e:adeptus-astartes:company-heroes", "40kdc:11e:adeptus-astartes:vanguard-veteran-squad"],
	"40kdc:11e:necrons:overlord": ["40kdc:11e:necrons:necron-warriors", "40kdc:11e:necrons:lychguard", "40kdc:11e:necrons:immortals"],
	"40kdc:11e:necrons:overlord-with-translocation-shroud": ["40kdc:11e:necrons:necron-warriors", "40kdc:11e:necrons:lychguard", "40kdc:11e:necrons:immortals"],
	"40kdc:11e:necrons:imotekh-the-stormlord": ["40kdc:11e:necrons:necron-warriors", "40kdc:11e:necrons:lychguard", "40kdc:11e:necrons:immortals"],
	"40kdc:11e:necrons:trazyn-the-infinite": ["40kdc:11e:necrons:necron-warriors", "40kdc:11e:necrons:lychguard", "40kdc:11e:necrons:immortals"],
	"40kdc:11e:necrons:skorpekh-lord": ["40kdc:11e:necrons:skorpekh-destroyers"],
	"40kdc:11e:necrons:lokhust-lord": ["40kdc:11e:necrons:lokhust-destroyers", "40kdc:11e:necrons:lokhust-heavy-destroyers"],
	"40kdc:11e:orks:warboss": ["40kdc:11e:orks:boyz", "40kdc:11e:orks:nobz", "40kdc:11e:orks:breaka-boyz"],
	"40kdc:11e:orks:warboss-in-mega-armour": ["40kdc:11e:orks:meganobz"],
	"40kdc:11e:orks:beastboss": ["40kdc:11e:orks:beast-snagga-boyz"],
	"40kdc:11e:orks:bigboss": ["40kdc:11e:orks:boyz", "40kdc:11e:orks:breaka-boyz", "40kdc:11e:orks:nobz"],
	"40kdc:11e:orks:runtherd": ["40kdc:11e:orks:gretchin"],
	"40kdc:11e:orks:weirdboy": ["40kdc:11e:orks:boyz", "40kdc:11e:orks:beast-snagga-boyz"],
	"40kdc:11e:orks:boss-snikrot": ["40kdc:11e:orks:kommandos"],
	"40kdc:11e:orks:nazdreg": ["40kdc:11e:orks:meganobz"],
	"40kdc:11e:orks:zodgrod-wortsnagga": ["40kdc:11e:orks:gretchin"],
	"40kdc:11e:orks:deffkilla-wartrike": ["40kdc:11e:orks:warbikers"],
	"40kdc:11e:leagues-of-votann:uthar-the-destined": ["40kdc:11e:leagues-of-votann:hearthkyn-warriors", "40kdc:11e:leagues-of-votann:einhyr-hearthguard"],
	"40kdc:11e:leagues-of-votann:kahl": ["40kdc:11e:leagues-of-votann:hearthkyn-warriors", "40kdc:11e:leagues-of-votann:einhyr-hearthguard"],
	"40kdc:11e:leagues-of-votann:einhyr-champion": ["40kdc:11e:leagues-of-votann:einhyr-hearthguard"],
	"40kdc:11e:leagues-of-votann:grimnyr": ["40kdc:11e:leagues-of-votann:hearthkyn-warriors"],
	"40kdc:11e:leagues-of-votann:brokhyr-iron-master": ["40kdc:11e:leagues-of-votann:hearthkyn-warriors", "40kdc:11e:leagues-of-votann:brokhyr-thunderkyn"],
	"40kdc:11e:leagues-of-votann:memnyr-strategist": ["40kdc:11e:leagues-of-votann:ironkin-steeljacks-with-heavy-volkanite-disintegrators", "40kdc:11e:leagues-of-votann:ironkin-steeljacks-with-melee-weapons"],
	"40kdc:11e:leagues-of-votann:berehk-stornbrow": ["40kdc:11e:leagues-of-votann:cthonian-beserks"],
}

static func army_has_calgar(state: Dictionary, player: int) -> bool:
	for model: int in state.get("units", {}):
		if state.units[model].get("owner", -1) == player and str(state.units[model].get("definition_id", "")).get_slice(":", 3) == "marneus-calgar": return true
	return false
