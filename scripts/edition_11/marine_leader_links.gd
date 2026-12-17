extends RefCounted
## Leader and Support targets from the pinned Wahapedia e11 common-book export.
const TARGETS := {
	"lieutenant": ["assault-intercessor-squad", "sternguard-veteran-squad", "hellblaster-squad", "desolation-squad", "infernus-squad", "intercessor-squad", "company-heroes", "bladeguard-veteran-squad"],
	"chaplain-with-jump-pack": ["assault-intercessors-with-jump-packs", "vanguard-veteran-squad-with-jump-packs"],
	"ancient": ["desolation-squad", "sternguard-veteran-squad", "hellblaster-squad", "infernus-squad", "assault-intercessor-squad", "intercessor-squad"],
	"judiciar": ["assault-intercessor-squad", "infernus-squad", "sternguard-veteran-squad", "bladeguard-veteran-squad", "intercessor-squad"],
	"librarian": ["intercessor-squad", "hellblaster-squad", "desolation-squad", "assault-intercessor-squad", "sternguard-veteran-squad", "infernus-squad"],
	"captain-in-phobos-armour": ["incursor-squad", "scout-squad", "reiver-squad", "infiltrator-squad", "eliminator-squad"],
	"captain-in-gravis-armour": ["eradicator-squad-with-melta-rifles", "eradicator-squad-with-heavy-bolters", "aggressor-squad", "heavy-intercessor-squad"],
	"captain-titus": ["bladeguard-veteran-squad", "hellblaster-squad", "intercessor-squad", "sternguard-veteran-squad", "assault-intercessor-squad", "infernus-squad"],
	"suboden-khan": ["outrider-squad"],
	"tor-garadon": ["heavy-intercessor-squad", "aggressor-squad", "eradicator-squad-with-melta-rifles", "eradicator-squad-with-heavy-bolters"],
	"techmarine": ["assault-intercessor-squad", "intercessor-squad", "desolation-squad"],
	"adrax-agatone": ["infernus-squad", "sternguard-veteran-squad", "company-heroes", "assault-intercessor-squad", "intercessor-squad", "bladeguard-veteran-squad"],
	"vulkan-hestan": ["assault-intercessor-squad", "bladeguard-veteran-squad", "eradicator-squad-with-melta-rifles", "company-heroes", "infernus-squad"],
	"marneus-calgar": ["heavy-intercessor-squad", "eradicator-squad-with-heavy-bolters", "terminator-squad", "assault-intercessor-squad", "aggressor-squad", "terminator-assault-squad", "victrix-honour-guard", "eradicator-squad-with-melta-rifles", "infernus-squad", "bladeguard-veteran-squad", "sternguard-veteran-squad", "intercessor-squad", "company-heroes"],
	"apothecary": ["desolation-squad", "assault-intercessor-squad", "hellblaster-squad", "bladeguard-veteran-squad", "company-heroes", "sternguard-veteran-squad", "intercessor-squad", "infernus-squad"],
	"lieutenant-in-phobos-armour": ["infiltrator-squad", "incursor-squad", "reiver-squad", "eliminator-squad"],
	"cato-sicarius": ["victrix-honour-guard"],
	"kaius-konorius": ["bladeguard-veteran-squad", "sternguard-veteran-squad", "assault-intercessor-squad", "victrix-honour-guard"],
	"captain": ["company-heroes", "intercessor-squad", "assault-intercessor-squad", "infernus-squad", "hellblaster-squad", "desolation-squad", "bladeguard-veteran-squad", "victrix-honour-guard", "sternguard-veteran-squad"],
	"librarian-in-terminator-armour": ["terminator-squad", "terminator-assault-squad"],
	"chaplain-in-terminator-armour": ["terminator-squad", "terminator-assault-squad"],
	"chaplain": ["assault-intercessor-squad", "bladeguard-veteran-squad", "infernus-squad", "sternguard-veteran-squad", "hellblaster-squad", "intercessor-squad"],
	"chief-librarian-tigurius": ["bladeguard-veteran-squad", "infernus-squad", "desolation-squad", "sternguard-veteran-squad", "intercessor-squad", "assault-intercessor-squad"],
	"darnath-lysander": ["terminator-squad", "terminator-assault-squad"],
	"chaplain-on-bike": ["outrider-squad"],
	"librarian-in-phobos-armour": ["eliminator-squad", "infiltrator-squad", "reiver-squad", "incursor-squad", "scout-squad"],
	"bladeguard-ancient": ["bladeguard-veteran-squad"],
	"iron-father-feirros": ["eradicator-squad-with-heavy-bolters", "aggressor-squad", "eradicator-squad-with-melta-rifles", "heavy-intercessor-squad"],
	"apothecary-biologis": ["heavy-intercessor-squad", "eradicator-squad-with-heavy-bolters", "eradicator-squad-with-melta-rifles", "aggressor-squad"],
	"kayvaan-shrike": ["vanguard-veteran-squad-with-jump-packs", "assault-intercessors-with-jump-packs"],
	"kor-sarro-khan": ["sternguard-veteran-squad", "assault-intercessor-squad", "company-heroes", "intercessor-squad", "bladeguard-veteran-squad"],
	"captain-with-jump-pack": ["vanguard-veteran-squad-with-jump-packs", "assault-intercessors-with-jump-packs"],
	"ancient-in-terminator-armour": ["terminator-squad", "terminator-assault-squad"],
	"captain-in-terminator-armour": ["terminator-squad", "terminator-assault-squad"],
	"captain-on-bike": ["outrider-squad"],
	"wardens-of-ultramar": ["sternguard-veteran-squad", "intercessor-squad", "assault-intercessor-squad", "bladeguard-veteran-squad"],
	"caanok-var": ["terminator-squad", "terminator-assault-squad"]
}

## Chapter-book targets are kept separate from the common-book source audit.
const CHAPTER_TARGETS := {
	"captain-in-phobos-armour": ["spectrus-kill-team", "wolf-scouts"],
	"lieutenant-in-phobos-armour": ["spectrus-kill-team", "wolf-scouts"],
	"librarian-in-phobos-armour": ["spectrus-kill-team", "wolf-scouts"],
	"captain-in-gravis-armour": ["indomitor-kill-team"],
	"apothecary-biologis": ["indomitor-kill-team"],
	"watch-master": ["deathwatch-veterans", "fortis-kill-team", "decimus-kill-team"],
	"watch-captain-artemis": ["deathwatch-veterans", "fortis-kill-team", "decimus-kill-team"],
	"chaplain-grimaldus": ["assault-intercessor-squad", "infernus-squad", "intercessor-squad", "crusader-squad", "sword-brethren-squad"],
	"captain-on-bike": ["ravenwing-black-knights"],
	"chaplain-with-jump-pack": ["talonstrike-kill-team", "death-company-marines-with-jump-packs"],
	"sammael": ["outrider-squad", "ravenwing-black-knights"],
	"ravenwing-command-squad": ["outrider-squad", "ravenwing-black-knights"],
	"chaplain-on-bike": ["ravenwing-black-knights"],
	"asmodai": ["inner-circle-companions", "bladeguard-veteran-squad", "infernus-squad", "intercessor-squad", "assault-intercessor-squad", "hellblaster-squad", "sternguard-veteran-squad"],
	"judiciar": ["inner-circle-companions", "deathwatch-veterans", "fortis-kill-team", "decimus-kill-team", "crusader-squad", "sword-brethren-squad"],
	"lazarus": ["inner-circle-companions", "infernus-squad", "sternguard-veteran-squad", "intercessor-squad", "assault-intercessor-squad", "company-heroes", "bladeguard-veteran-squad"],
	"ancient": ["inner-circle-companions", "deathwatch-veterans", "fortis-kill-team", "decimus-kill-team", "sword-brethren-squad", "crusader-squad"],
	"ezekiel": ["assault-intercessor-squad", "bladeguard-veteran-squad", "hellblaster-squad", "infernus-squad", "intercessor-squad", "sternguard-veteran-squad", "inner-circle-companions"],
	"chaplain": ["inner-circle-companions", "deathwatch-veterans", "fortis-kill-team", "decimus-kill-team", "death-company-marines", "crusader-squad", "sword-brethren-squad"],
	"lieutenant": ["inner-circle-companions", "deathwatch-veterans", "fortis-kill-team", "decimus-kill-team", "crusader-squad", "sword-brethren-squad"],
	"librarian": ["inner-circle-companions", "deathwatch-veterans", "fortis-kill-team", "decimus-kill-team"],
	"techmarine": ["fortis-kill-team", "decimus-kill-team", "crusader-squad", "sword-brethren-squad"],
	"azrael": ["assault-intercessor-squad", "bladeguard-veteran-squad", "company-heroes", "hellblaster-squad", "infernus-squad", "intercessor-squad", "sternguard-veteran-squad", "inner-circle-companions"],
	"belial": ["terminator-assault-squad", "terminator-squad", "deathwing-knights", "deathwing-terminator-squad"],
	"ancient-in-terminator-armour": ["deathwing-knights", "deathwing-terminator-squad", "deathwatch-terminator-squad", "wolf-guard-terminators"],
	"captain-in-terminator-armour": ["deathwing-knights", "deathwing-terminator-squad", "deathwatch-terminator-squad", "wolf-guard-terminators"],
	"chaplain-in-terminator-armour": ["deathwing-knights", "deathwing-terminator-squad", "deathwatch-terminator-squad", "wolf-guard-terminators"],
	"librarian-in-terminator-armour": ["deathwing-knights", "deathwing-terminator-squad", "deathwatch-terminator-squad", "wolf-guard-terminators"],
	"captain": ["inner-circle-companions", "deathwatch-veterans", "fortis-kill-team", "decimus-kill-team", "crusader-squad", "sword-brethren-squad"],
	"apothecary": ["inner-circle-companions", "deathwatch-veterans", "fortis-kill-team", "decimus-kill-team", "crusader-squad", "sword-brethren-squad"],
	"emperor-s-champion": ["assault-intercessor-squad", "intercessor-squad", "sternguard-veteran-squad", "crusader-squad", "sword-brethren-squad"],
	"crusade-ancient": ["crusader-squad", "sword-brethren-squad"],
	"high-marshal-helbrecht": ["assault-intercessor-squad", "bladeguard-veteran-squad", "company-heroes", "intercessor-squad", "crusader-squad", "sword-brethren-squad"],
	"castellan": ["assault-intercessor-squad", "bladeguard-veteran-squad", "company-heroes", "infernus-squad", "intercessor-squad", "sternguard-veteran-squad", "crusader-squad", "sword-brethren-squad"],
	"marshal": ["assault-intercessor-squad", "bladeguard-veteran-squad", "infernus-squad", "intercessor-squad", "sternguard-veteran-squad", "crusader-squad", "sword-brethren-squad"],
	"execrator": ["crusader-squad", "sword-brethren-squad"],
	"blood-angels-captain": ["sternguard-veteran-squad", "company-heroes", "intercessor-squad", "assault-intercessor-squad", "infernus-squad"],
	"sanguinary-priest": ["assault-intercessor-squad", "bladeguard-veteran-squad", "company-heroes", "desolation-squad", "hellblaster-squad", "infernus-squad", "intercessor-squad", "sternguard-veteran-squad"],
	"death-company-captain": ["death-company-marines"],
	"death-company-captain-with-jump-pack": ["death-company-marines-with-jump-packs"],
	"captain-with-jump-pack": ["sanguinary-guard", "talonstrike-kill-team"],
	"commander-dante": ["assault-intercessors-with-jump-packs", "vanguard-veteran-squad-with-jump-packs", "sanguinary-guard"],
	"astorath": ["death-company-marines-with-jump-packs"],
	"lemartes": ["death-company-marines-with-jump-packs"],
	"arjac-rockfist": ["terminator-squad", "terminator-assault-squad", "wolf-guard-terminators"],
	"logan-grimnar": ["terminator-squad", "terminator-assault-squad", "wolf-guard-terminators"],
	"ragnar-blackmane": ["wolf-guard-headtakers", "blood-claws"],
	"ulrik-the-slayer": ["grey-hunters", "assault-intercessor-squad", "wolf-guard-headtakers", "blood-claws", "bladeguard-veteran-squad", "intercessor-squad"],
	"iron-priest": ["intercessor-squad", "wolf-guard-headtakers", "blood-claws", "assault-intercessor-squad", "grey-hunters"],
	"wolf-guard-battle-leader": ["wolf-guard-headtakers", "bladeguard-veteran-squad", "blood-claws", "intercessor-squad", "grey-hunters", "assault-intercessor-squad"],
	"wolf-priest": ["wolf-guard-headtakers", "assault-intercessor-squad", "grey-hunters", "blood-claws", "bladeguard-veteran-squad", "intercessor-squad"],
	"njal-stormcaller": ["bladeguard-veteran-squad", "assault-intercessor-squad", "intercessor-squad", "blood-claws", "grey-hunters", "wolf-guard-headtakers"],
}

static func targets(source: String) -> Array:
	var result: Array = []
	var base_value: Variant = TARGETS.get(source, [])
	if base_value is Array:
		var base: Array = base_value
		result = base.duplicate()
	var chapter_value: Variant = CHAPTER_TARGETS.get(source, [])
	if chapter_value is Array:
		var chapter: Array = chapter_value
		for target: Variant in chapter:
			if target not in result: result.append(target)
	return result
