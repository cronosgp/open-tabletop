"""Run offline checks in an isolated project; standard library, Python 3.10+."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import socket
import subprocess
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone

ROOT = Path(__file__).resolve().parents[1]
DEMO = {"test_rules", "test_data_pack", "test_model_cache",
        "test_forceorg_catalog", "test_forceorg_catalog_download", "test_model_download", "test_network", "test_army_builder"}
QUICK_PROFILES = {"focused", "targeted"}
VARIANTS = {"test_attack_plan_network": ["--ranged-test"],
            "test_current_reference_match_network": ["--tactical-profile-test"],
            "test_saved_armies_network": ["--budget-mismatch-test", "--stratagem-test", "--movement-rerolls-test", "--attack-rerolls-test", "--save-rerolls-test", "--damage-rerolls-test", "--hazard-rerolls-test", "--count-rerolls-test", "--escape-rerolls-test"],
            "test_movement_rerolls_network": ["--advance-test"],
            "test_attack_rerolls_network": ["--wound-test", "--save-test", "--damage-test", "--hazard-test", "--count-test"],
            "test_damage_allocation_network": ["--melee-test"],
            "test_equipment_network": ["--melee-test", "--vehicle-test"],
            "test_weapon_selection_network": ["--allocation-test", "--random-test"]}
ERROR = re.compile(r"SCRIPT ERROR:|(?:^|\n)ERROR:|(?:^|\n)FAIL(?:\s|:)|\b[1-9]\d* failures\b")
# Godot 4.7.2's headless dummy renderer reports these RID cleanup messages
# after an otherwise clean process exit, including on the normal project startup.
# Keep them in raw logs and reports, but do not treat shutdown-only diagnostics as
# runtime/test failures. Other ERROR/SCRIPT ERROR output remains fatal.
HEADLESS_RID_CLEANUP = re.compile(
    r"(?m)^ERROR: \d+ RID allocations of type '.+' were leaked at exit\.$"
)
PRELOAD = re.compile(r'preload\("res://([^"\n]+\.gd)"\)')

# These vertical slices use current-catalog templates in the prepared-match
# flow. Their dependency graph also includes the legacy combat constructor,
# which remains available for separate historical exercises.
CURRENT_CATALOG_MATCH_SUITES = {
    # Explicitly asserts absence of the historical pack while checking the
    # current visual-name catalog. The negative fixture path is not a dependency.
    "test_model_catalog_names",
    "test_saved_match_interruption",
    "test_blood_angels_captain",
    "test_sanguinary_priest",
	"test_baal_predator",
    "test_execrator",
    "test_crusader_squad",
    "test_sword_brethren_squad",
    "test_assault_intercessor_current",
    "test_assault_intercessors_with_jump_packs",
    "test_bladeguard_veteran_squad",
    "test_desolation_squad",
    "test_eliminators",
    "test_hellblaster_squad",
    "test_intercessor_current",
    "test_invader_atvs",
	"test_outrider_squad_current",
	"test_land_speeder_vengeance",
	"test_nephilim_jetfighter",
	"test_stormhawk_interceptor",
	"test_stormtalon_gunship",
	"test_cerberus",
	"test_dreadnought_legends",
	"test_venerable_dreadnought_legends",
	"test_typhon_legends",
	"test_land_raider_excelsior",
	"test_falchion_legends",
	"test_mastodon_legends",
	"test_hammerfall_bunker",
	"test_razorback_legends",
	"test_rhino_primaris_legends",
	"test_scout_bike_squad_legends",
	"test_ravenwing_dark_talon",
	"test_lion_eljonson",
	"test_emperors_champion",
	"test_black_templars_vehicles",
	"test_marine_repulsor_combat_embarkation",
	"test_space_marine_leader_links",
	"test_ravenwing_darkshroud",
	"test_ravenwing_black_knights",
	"test_inner_circle_companions",
	"test_asmodai",
	"test_lazarus",
	"test_azrael",
	"test_belial",
	"test_ezekiel",
	"test_sammael",
	"test_ravenwing_command_squad",
	"test_deathwing_knights",
    "test_deathwing_terminator_squad",
    "test_sternguard_veteran_squad",
    "test_deathwatch_veterans",
    "test_deathwatch_terminator_squad",
    "test_implemented_catalog",
    "test_leader_catalog",
    "test_blood_claws",
    "test_grey_hunters",
    "test_fenrisian_wolves",
    "test_wolf_guard_terminators",
    "test_thunderwolf_cavalry",
    "test_wulfen",
    "test_wulfen_storm_shields",
    "test_space_wolves_walkers",
    "test_wolf_scouts",
    "test_wolf_guard_headtakers",
    "test_arjac_rockfist",
    "test_logan_grimnar",
    "test_ragnar_blackmane",
    "test_ulrik_the_slayer",
    "test_iron_priest",
    "test_wolf_guard_battle_leader",
    "test_wolf_priest",
      "test_njal_stormcaller",
    "test_fortis_kill_team",
    "test_talonstrike_kill_team",
    "test_spectrus_kill_team",
    "test_watch_master",
    "test_watch_captain_artemis",
    "test_orks_core_rules",
    "test_orks_batch1",
    "test_orks_batch2",
    "test_orks_batch3",
    "test_orks_batch4",
    "test_orks_batch5_6",
    "test_chaos_knights",
    "test_imperial_knights",
    "test_leagues_of_votann",
    "test_drukhari",
    "test_emperors_children",
    "test_genestealer_cults",
    "test_grey_knights",
    "test_adeptus_custodes",
    "test_imperial_agents",
    "test_chaos_daemons",
    "test_world_eaters",
    "test_thousand_sons",
    "test_death_guard",
    "test_adepta_sororitas",
    "test_adeptus_mechanicus",
    "test_tau_empire",
    "test_tyranids",
    "test_chaos_space_marines",
    "test_aeldari",
    "test_astra_militarum",
    "test_allies_legality",
    "test_secondary_detachments",
    "test_chaos_knights_secondary_detachments",
    "test_imperial_knights_secondary_detachments",
    "test_m8_deployment_maps_and_twists",
    "test_m8_tactical_and_fixed_secondaries",
    "test_m9_trigger_registry_and_vanguard",
    "test_m9_all_factions_secondary_detachments",
    "test_m10_tabletop_aids_audio_feel",
    "test_m11_lan_social_rpc_and_ai",
    "test_m12_roster_inspector_visuals",
    "test_indomitor_kill_team",
    "test_terminator_squad_current",
    "test_terminator_assault_squad",
    "test_aggressors",
    "test_adrax_agatone",
    "test_aethon_shaan",
    "test_ancients",
    "test_apothecary",
    "test_biologis",
    "test_ballistus_dreadnought",
    "test_techmarine",
    "test_brutalis_dreadnought",
    "test_terminator_ancient",
    "test_terminator_captain",
    "test_terminator_chaplain",
    "test_captain_current",
    "test_captain_on_bike",
    "test_captain_with_jump_pack",
    "test_phobos_lieutenant",
    "test_gravis_captain",
    "test_core_reactions",
    "test_company_heroes_current",
    "test_chaplain_current",
    "test_captain_phobos",
    "test_captain_titus",
    "test_castellan",
	"test_crusade_ancient",
	"test_marshal",
	"test_high_marshal_helbrecht",
	"test_chaplain_grimaldus",
    "test_cato_sicarius",
    "test_chief_librarian_tigurius",
    "test_iron_father_feirros",
    "test_judiciar",
    "test_marneus_calgar",
    "test_guilliman",
    "test_tor_garadon",
    "test_suboden_khan",
    "test_vulkan_hestan",
    "test_marine_wardens_profile",
    "test_victrix_honour_guard",
    "test_judiciar_profile_parity",
    "test_captain_phobos_profile_parity",
    "test_kayvaan_shrike",
    "test_librarian_phobos",
    "test_librarian_current",
    "test_librarian_terminator",
    "test_kor_sarro_khan",
    "test_eradicator_melta_rifles",
    "test_eradicator_heavy_bolters",
    "test_firestrike_servo_turrets",
    "test_gladiator_lancer",
    "test_gladiator_valiant",
    "test_gladiator_reaper_current",
    "test_incursor_squad",
    "test_inceptor_squad",
    "test_infiltrator_squad",
    "test_infernus_squad_current",
    "test_invictor_tactical_warsuit",
    "test_marine_drop_pod",
    "test_marine_transport_admission",
    "test_marine_firing_deck",
    "test_marine_impulsor_options",
    "test_storm_speeder_hammerstrike",
    "test_storm_speeder_hailstrike",
    "test_storm_speeder_thunderstrike",
    "test_reiver_squad",
    "test_marine_lieutenant",
    "test_lieutenant_combi_weapon",
    "test_tactical_combat_flow",
    "test_tactical_training",
    "test_classic_formations",
    "test_classic_battles_ui",
    "test_multi_detachment_runtime",
    "test_local_match_vertical_slice",
    "test_current_reference_match_network",
    "test_lan_reconnect_mid_decision_network",
    "test_journal_compaction_slots",
    "test_save_migration",
    "test_match_replay",
    "test_roll_choice_ui",
    "test_doctrine_choice_ui",
    "test_save_outcome_ui",
    "test_selection_response",
    "test_redemptor_dreadnought",
    "test_vanguard_veterans",
    "test_darnath_lysander",
    "test_caanok_var",
    "test_kaius_konorius",
    # Current-catalog saved-loadout, saved-equipment and Necron suites resolve
    # current-reference profiles and never read the historical starter pack,
    # even though their transitive graphs include broad shared catalog scripts.
    "test_aggressor_saved_loadout",
    "test_aircraft_saved_loadouts",
    "test_ancient_saved_loadout",
    "test_baal_predator_saved_loadout",
    "test_brutalis_saved_loadout",
    "test_captain_on_bike_saved_loadout",
    "test_captain_saved_loadout",
    "test_castellan_saved_loadout",
    "test_character_artillery_saved_loadouts",
    "test_crusader_saved_equipment",
    "test_death_company_captain_saved_loadouts",
    "test_death_company_dreadnought_saved_loadout",
    "test_death_company_saved_loadouts",
    "test_deathwatch_saved_loadouts",
    "test_deathwing_saved_loadouts",
    "test_decimus_saved_equipment",
    "test_dreadnought_saved_loadouts",
    "test_fortis_saved_equipment",
    "test_gravis_captain_saved_loadout",
    "test_heavy_saved_loadouts",
    "test_hellblaster_saved_loadout",
    "test_indomitor_saved_equipment",
    "test_invictor_saved_loadout",
    "test_jump_pack_captain_saved_loadouts",
    "test_land_speeder_saved_loadout",
    "test_land_speeder_vengeance_saved_loadout",
    "test_large_transport_saved_loadouts",
    "test_lieutenant_saved_loadout",
    "test_marine_saved_loadouts",
    "test_marshal_saved_loadout",
    "test_mixed_space_wolves_saved_loadouts",
    "test_necron_annihilation_barge",
    "test_necron_convergence_dominion",
    "test_necron_crypteks",
    "test_necron_imotekh",
    "test_necron_illuminor_szeras",
    "test_necron_geomancer",
    "test_necron_nekrosor_ammentar",
    "test_necron_trazyn_the_infinite",
    "test_necron_catacomb_command_barge",
    "test_necron_canoptek_wraiths",
    "test_necron_tomb_blades",
    "test_necron_ghost_ark",
    "test_necron_night_scythe",
    "test_necron_tesseract_vault",
    "test_necron_silent_king",
    "test_necron_cryptothralls",
    "test_necron_deceiver",
    "test_necron_destroyer_lords",
    "test_necron_doom_scythe",
    "test_necron_lokhust_destroyers",
    "test_necron_lokhust_heavy_destroyers",
    "test_necron_macrocytes",
    "test_necron_monolith",
    "test_necron_nightbringer",
    "test_necron_obelisk",
    "test_necron_ophydian_destroyers",
    "test_necron_overlords_lychguard",
    "test_necron_saved_equipment",
    "test_necron_skorpekh_destroyers",
    "test_necron_spyders",
    "test_necron_tomb_crawlers",
    "test_necron_transcendent_ctan",
    "test_necron_triarch_praetorians",
    "test_necron_triarch_stalker",
    "test_necron_void_dragon",
    "test_optional_vehicle_saved_loadouts",
    "test_predator_annihilator_saved_loadout",
    "test_predator_destructor_saved_loadout",
    "test_ravenwing_saved_equipment",
    "test_sanguinary_guard_saved_loadouts",
    "test_saved_mission_pair_resume",
    "test_scout_bike_saved_equipment",
    "test_sergeant_squad_saved_loadouts",
    "test_space_wolves_squad_saved_loadouts",
    "test_space_wolves_walker_saved_loadouts",
    "test_specialist_squad_saved_loadouts",
    "test_spectrus_saved_equipment",
    "test_squad_specialist_saved_loadouts",
    "test_sword_brethren_saved_equipment",
    "test_talonstrike_saved_equipment",
    "test_tarantula_sentry_saved_loadouts",
    "test_templar_gladiator_saved_loadouts",
    "test_terminator_captain_saved_loadout",
    "test_terminator_saved_loadouts",
    "test_transport_saved_loadouts",
    "test_vanguard_saved_equipment",
    "test_map_object_catalog",
    "test_battlefield_validator",
    "test_battlefield_library_io",
    "test_custom_battlefield_match",
    "test_official_11e_boards",
    "test_battlefield_editor_ui",
    "test_joypad_navigation_ui",
    "test_soak_regression_fight_stall",
}

# These regressions use synthetic identities directly and do not resolve the
# historical starter catalog, even though their transitive preload graphs
# include broad catalog scripts.
DATA_FREE_RUNTIME_SUITES = {
    # Inline current-catalog identities only; ArmyCapabilities keeps the legacy
    # starter-pack loader behind an optional branch that this suite never hits.
    "test_army_legality",
    "test_cato_profile_parity",
    "test_aethon_shaan_profile_parity",
    "test_army_builder",
    "test_apothecary_profile_parity",
    "test_apothecary_biologis_profile_parity",
    "test_space_marine_leader_links",
    "test_marine_transport_profiles",
    "test_marine_transport_rules",
    "test_marine_transport_weapon_options",
    "test_marine_transport_destruction",
    "test_marine_machine_spirits",
    "test_rhino_saved_loadout",
    "test_saved_loadout_restart",
    # Tier 1-3 UX/flow suites launch current-catalog matches explicitly
    # (current_marine_templates=true), so they never read the legacy
    # starter snapshot even though their launchers share its name.
    "test_batch_movement",
    "test_reaction_autopass",
    "test_decision_camera",
    "test_gameplay_flow_overhaul",
    # Workstream 1/4 hardening suites use fake mappings, current-reference
    # training fixtures or synthetic catalog dicts; their shared preload graph
    # references the starter pack only inside optional runtime branches.
    "test_async_board_visual_loader",
    "test_async_ai_planning",
    "test_declarative_effects",
    "test_declarative_parity",
}


def has_headless_rid_cleanup(output):
    return bool(HEADLESS_RID_CLEANUP.search(re.sub(r"\x1b\[[0-9;]*m", "", output)))


def failed(code, output):
    output = re.sub(r"\x1b\[[0-9;]*m", "", output)
    output = HEADLESS_RID_CLEANUP.sub("", output)
    return code != 0 or bool(ERROR.search(output))


def select_suites(profile, suites, requested, network):
    requested = list(requested or [])
    unknown = sorted(set(requested) - set(suites))
    if unknown:
        raise ValueError("Unknown suite: " + ", ".join(unknown))
    if profile in QUICK_PROFILES and not requested:
        raise ValueError("The %s profile requires at least one --only suite" % profile)
    if profile == "demo" and set(requested) - DEMO:
        raise ValueError("Selected suite requires --profile full, targeted or focused")
    selected = requested or list(suites)
    if profile == "focused":
        needs_data = [name for name in selected if needs_legacy_starter(name)]
        if needs_data:
            raise ValueError("Selected suite needs the legacy starter snapshot; use --profile targeted or full: " + ", ".join(needs_data))
    elif profile == "nightly":
        selected = [name for name in selected if not needs_legacy_starter(name)]
    network_suites = {name for name in selected if name == "test_network" or name.endswith("_network")}
    if network_suites and not network:
        if requested:
            raise ValueError("Selected network suite requires --network")
        selected = [name for name in selected if name not in network_suites]
    return [name for name in selected if profile != "demo" or name in DEMO]


def is_network_suite(name):
    return name == "test_network" or name.endswith("_network")


def partition_suites(selected):
    """Split into (regular, network); network pairs share one loopback port
    and must run sequentially, regular suites are parallel-safe."""
    regular = [name for name in selected if not is_network_suite(name)]
    network = [name for name in selected if is_network_suite(name)]
    return regular, network


def parse_shard(value):
    """Parse a 1-based ``I/K`` shard spec; ``None``/empty means no sharding."""
    if not value:
        return None
    parts = str(value).split("/")
    if len(parts) != 2:
        raise ValueError("Invalid --shard %r; expected I/K with 1 <= I <= K" % value)
    try:
        index, count = int(parts[0]), int(parts[1])
    except ValueError:
        raise ValueError("Invalid --shard %r; expected I/K with 1 <= I <= K" % value) from None
    if count < 1 or not 1 <= index <= count:
        raise ValueError("Invalid --shard %r; expected 1 <= I <= K" % value)
    return index, count


def apply_shard(suites, shard):
    """Round-robin slice: shard I of K takes suites at indices I-1 mod K."""
    if shard is None:
        return list(suites)
    index, count = shard
    return [name for position, name in enumerate(suites) if position % count == index - 1]


def result_labels(selected_suites):
    """Deterministic report order: scaffolding, then suites in selection order
    (network host/client pairs and variants adjacent to their suite)."""
    labels = ["import", "python", "startup"]
    for suite in selected_suites:
        if is_network_suite(suite):
            base = suite
            labels.append(base + "_host")
            labels.append(base + "_client")
            for variant in VARIANTS.get(suite, []):
                variant_label = base + "_" + variant.removeprefix("--")
                labels.append(variant_label + "_host")
                labels.append(variant_label + "_client")
        else:
            labels.append(suite)
    return labels


def sort_results(results, selected_suites):
    order = {label: position for position, label in enumerate(result_labels(selected_suites))}
    return sorted(results, key=lambda result: order.get(result.get("name", ""), len(order)))


# Runtime test entry points that launch starter-11e-v1 fixtures without a static
# preload() path to res://data/imported/starter-11e-v1.
LEGACY_RUNTIME_LAUNCHERS = (
    "_start_objectives",
    "_start_allocation_practice",
    "_toggle_combat",
    "_start_prepared_match",
    "scenes/attack_lab.tscn",
)


def needs_legacy_starter(suite):
    if suite in DATA_FREE_RUNTIME_SUITES:
        return False
    # These UI tests start practice matches through main.tscn at runtime, so
    # their data dependency is not visible to the static preload walker.
    if suite in {
        "test_action_guidance", "test_gameplay_layout", "test_unit_choice_help_ui",
        "test_selection_card", "test_local_models", "test_match_save",
        "test_movement_network", "test_attack_plan_network", "test_damage_allocation_network",
        "test_session_recovery_network",
    }:
        return True
    if suite in CURRENT_CATALOG_MATCH_SUITES:
        return False
    suite_path = ROOT / "tests" / (suite + ".gd")
    if suite_path.is_file():
        suite_source = suite_path.read_text(encoding="utf-8")
        if any(token in suite_source for token in LEGACY_RUNTIME_LAUNCHERS):
            return True
    pending = [suite_path]
    visited = set()
    while pending:
        path = pending.pop()
        if path in visited or not path.is_file():
            continue
        visited.add(path)
        source = path.read_text(encoding="utf-8")
        if "res://data/imported/starter-11e-v1" in source:
            return True
        for preload in PRELOAD.findall(source):
            dependency = ROOT / preload
            if dependency.is_file():
                pending.append(dependency)
    return False


def requires_legacy_starter(profile, selected_suites):
    # The allowlisted demo and nightly data-free sweep are clean-checkout baselines;
    # optional legacy fixtures belong only to targeted or full validation profiles.
    if profile in ("demo", "nightly"):
        return False
    return profile == "full" or any(needs_legacy_starter(suite) for suite in selected_suites)


def python_command(profile):
    command = [sys.executable, "-m", "unittest"]
    if profile in QUICK_PROFILES:
        return command + ["tests.test_architecture", "tests.test_verification"]
    return command + ["discover", "-s", "tests", "-p", "test_*.py"]


def suite_names():
    return sorted(path.stem for path in (ROOT / "tests").glob("test_*.gd"))


def report_metadata(profile, engine, selected_suites, network, timeout, started_at,
                    workers=1, shard=None, skip_python=False):
    return {
        "report_version": 1,
        "profile": profile,
        "godot": str(Path(engine).resolve()),
        "timeout_seconds": timeout,
        "selected_suites": list(selected_suites),
        "legacy_starter_staged": requires_legacy_starter(profile, selected_suites),
        "network": network,
        "workers": workers,
        "shard": ("%d/%d" % shard) if shard else None,
        "skip_python": bool(skip_python),
        "started_at_utc": started_at,
    }


# Per-suite wall-clock floors (seconds) for suites whose cross-surface
# pathfinder/certificate matrices legitimately exceed the shared timeout
# on development hardware. test_fist_god_emperor steady-state is ~400s.
SUITE_TIMEOUT_OVERRIDES = {
    "test_fist_god_emperor": 900.0,
}

# Suites that assert the historical starter pack is ABSENT (clean
# current-catalog fixture). They run against a second staged project
# without the starter snapshot even in --profile full, where other suites
# in the same run still need it staged.
CLEAN_CATALOG_ONLY_SUITES = {
    "test_model_catalog_names",
}


def stage(destination, profile, selected_suites=(), include_starter=None, project_name="project"):
    project = destination / project_name
    project.mkdir()
    shutil.copy2(ROOT / "project.godot", project)
    if (ROOT / "export_presets.cfg").is_file():
        shutil.copy2(ROOT / "export_presets.cfg", project)
    for name in ("scripts", "scenes", "tests", "tools", "assets", "themes"):
        source = ROOT / name
        if source.is_dir():
            shutil.copytree(source, project / name, ignore=shutil.ignore_patterns("__pycache__"))
    # Offline source-audit tests depend on this small project-authored context file.
    # Do not stage downloaded Wahapedia catalogs or the rest of the documentation.
    (project / "docs").mkdir()
    shutil.copy2(ROOT / "docs/wahapedia-keyword-context.json", project / "docs/wahapedia-keyword-context.json")
    shutil.copytree(ROOT / "data/packs", project / "data/packs")
    if (ROOT / "data/edition_11").is_dir():
        shutil.copytree(ROOT / "data/edition_11", project / "data/edition_11")
    if (ROOT / "data/battlefields").is_dir():
        shutil.copytree(ROOT / "data/battlefields", project / "data/battlefields")
    if (ROOT / "data/locales").is_dir():
        shutil.copytree(ROOT / "data/locales", project / "data/locales")
    if (ROOT / "data/dev").is_dir():
        shutil.copytree(ROOT / "data/dev", project / "data/dev")
    if (ROOT / ".github/workflows").is_dir():
        shutil.copytree(ROOT / ".github/workflows", project / ".github/workflows")
    want_starter = requires_legacy_starter(profile, selected_suites) if include_starter is None else include_starter
    if want_starter:
        source = ROOT / "data/imported/starter-11e-v1"
        lock = json.loads((ROOT / "data/starter.lock.json").read_text(encoding="utf-8"))
        for faction in ("adeptus-astartes", "necrons"):
            if not (source / faction / "manifest.json").is_file():
                raise ValueError("Data-backed checks require data/imported/starter-11e-v1; see docs/verification/verification.md")
            manifest = json.loads((source / faction / "manifest.json").read_text(encoding="utf-8"))
            digest = hashlib.sha256((source / faction / "units.json").read_bytes()).hexdigest()
            if digest != lock["units_sha256"][faction] or manifest["units_sha256"] != digest or manifest["source"]["revision"] != lock["revision"]:
                raise ValueError("Starter data differs from lock; run tools/prepare_starter.py --check")
        shutil.copytree(source, project / "data/imported/starter-11e-v1")
    (project / ".tools").mkdir()
    return project


class Runner:
    def __init__(self, engine, project, directory, timeout):
        self.engine, self.project, self.directory, self.timeout = engine, project, directory, timeout
        self.results = []
        self._results_lock = threading.Lock()

    def start(self, label, command):
        profile = self.directory / "profiles" / label
        profile.mkdir(parents=True)
        env = os.environ.copy()
        # Godot resolves user:// via APPDATA/XDG_DATA_HOME and editor cache via LOCALAPPDATA/XDG_CACHE_HOME.
        env.update(APPDATA=str(profile), LOCALAPPDATA=str(profile),
                   XDG_DATA_HOME=str(profile), XDG_CACHE_HOME=str(profile),
                   TMP=str(profile), TEMP=str(profile), TMPDIR=str(profile))
        log = self.directory / (label + ".log")
        stream = log.open("w", encoding="utf-8")
        try:
            process = subprocess.Popen(command, cwd=self.project, env=env,
                                       stdout=stream, stderr=subprocess.STDOUT)
        except BaseException:
            stream.close()
            raise
        return process, stream, log, time.monotonic()

    def finish(self, label, job, timeout=None):
        process, stream, log, started = job
        expired = False
        early_failure = False
        try:
            deadline = started + (timeout if timeout else self.timeout)
            while process.poll() is None:
                if log.is_file():
                    partial = log.read_text(encoding="utf-8", errors="replace")
                    if failed(0, partial):
                        early_failure = True
                        process.kill()
                        process.wait()
                        break
                remaining = deadline - time.monotonic()
                if remaining <= 0:
                    expired = True
                    process.kill()
                    process.wait()
                    break
                time.sleep(min(0.1, remaining))
        finally:
            stream.close()
        output = log.read_text(encoding="utf-8", errors="replace")
        status = "timeout" if expired else "failed" if early_failure or failed(process.returncode, output) else "passed"
        result = dict(name=label, status=status, exit_code=process.returncode,
                      seconds=round(time.monotonic() - started, 2), log=str(log),
                      stopped_on_error=early_failure,
                      headless_rid_cleanup_diagnostics=has_headless_rid_cleanup(output))
        with self._results_lock:
            self.results.append(result)
            print(f"{status.upper():7} {label}", flush=True)
            if status != "passed":
                print(output[-3500:], flush=True)

    def command(self, label, script=None, flags=()):
        command = [self.engine, "--headless", "--path", str(self.project),
                   "--log-file", str(self.directory / (label + ".engine.log"))]
        if script:
            command += ["--script", "tests/" + script + ".gd"]
        else:
            command += ["--quit-after", "5"]
        if flags:
            command += ["--", *flags]
        return command

    def run(self, label, command, timeout=None):
        self.finish(label, self.start(label, command), timeout)

    def network(self, script, extra=()):
        label = script + ("_" + extra[0].removeprefix("--") if extra else "")
        host = self.start(label + "_host", self.command(label + "_host", script, ("--host-test", *extra)))
        client = None
        try:
            time.sleep(0.7)
            client = self.start(label + "_client", self.command(label + "_client", script, ("--client-test", *extra)))
            self.finish(label + "_host", host)
            self.finish(label + "_client", client)
        finally:
            for job in (host, client):
                if job and job[0].poll() is None:
                    job[0].kill()
                    job[0].wait()
                if job:
                    job[1].close()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    parser.add_argument("--profile", choices=("demo", "focused", "targeted", "nightly", "full"), default="demo")
    parser.add_argument("--network", action="store_true", help="Run sequential host/client loopback pairs")
    parser.add_argument("--only", action="append", help="Exact Godot test stem; repeat to select several")
    parser.add_argument("--timeout", type=float, default=45, help="Seconds per process")
    parser.add_argument("--workers", type=int, default=1,
                        help="Parallel regular-suite workers (network suites always run sequentially)")
    parser.add_argument("--shard", default="", help="1-based I/K round-robin shard of the selected suites")
    parser.add_argument("--skip-python", action="store_true",
                        help="Skip the Python unittest step (another invocation already ran it)")
    parser.add_argument("--list-suites", action="store_true", help="List exact Godot test names and exit without running checks")
    args = parser.parse_args()
    suites = suite_names()
    if args.list_suites:
        print("Available Godot suites:")
        print("\n".join(suites))
        return 0
    if args.timeout <= 0:
        parser.error("--timeout must be positive")
    if args.workers < 1:
        parser.error("--workers must be >= 1")
    engine = shutil.which(args.godot)
    if not engine:
        parser.error("Godot not found; pass --godot /path/to/godot")
    try:
        shard = parse_shard(args.shard)
        selected_suites = apply_shard(select_suites(args.profile, suites, args.only, args.network), shard)
    except ValueError as error:
        parser.error(str(error))
    run_network = args.network and any(is_network_suite(name) for name in selected_suites)
    started_at = datetime.now(timezone.utc).isoformat()
    directory = ROOT / ".tools/verification" / datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
    directory.mkdir(parents=True)
    print("Report directory:", directory, flush=True)
    network_lock = None
    try:
        if run_network:
            network_lock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            if hasattr(socket, "SO_EXCLUSIVEADDRUSE"):
                network_lock.setsockopt(socket.SOL_SOCKET, socket.SO_EXCLUSIVEADDRUSE, 1)
            try:
                network_lock.bind(("127.0.0.1", 24561))
            except OSError as error:
                raise ValueError("Another network verification may be running (TCP guard port 24561 is busy). Run suites sequentially.") from error
        project = stage(directory, args.profile, selected_suites)
        runner = Runner(str(Path(engine).resolve()), project, directory, args.timeout)
        # Import in isolation first so fresh checkouts resolve resources/UIDs.
        runner.timeout = max(120, args.timeout)
        runner.run("import", [runner.engine, "--headless", "--path", str(project),
                              "--log-file", str(directory / "import.engine.log"), "--editor", "--import"])
        runner.timeout = args.timeout
        scaffolding_ok = runner.results[-1]["status"] == "passed"
        if scaffolding_ok and not args.skip_python:
            runner.run("python", python_command(args.profile))
            scaffolding_ok = runner.results[-1]["status"] == "passed"
        if scaffolding_ok and args.profile not in QUICK_PROFILES:
            runner.run("startup", runner.command("startup"))
            scaffolding_ok = runner.results[-1]["status"] == "passed"
        if scaffolding_ok:
            regular_suites, network_suites = partition_suites(selected_suites)
            clean_runner = None
            clean_suites = {name for name in regular_suites if name in CLEAN_CATALOG_ONLY_SUITES}
            if clean_suites:
                clean_project = stage(directory, args.profile, sorted(clean_suites),
                                      include_starter=False, project_name="project-clean-catalog")
                clean_runner = Runner(str(Path(engine).resolve()), clean_project, directory, max(120, args.timeout))
                clean_runner.run("import-clean-catalog", [clean_runner.engine, "--headless", "--path", str(clean_project),
                              "--log-file", str(directory / "import-clean-catalog.engine.log"), "--editor", "--import"])
                clean_runner.timeout = args.timeout
                if clean_runner.results[-1]["status"] != "passed":
                    scaffolding_ok = False

            def run_regular(suite):
                active = clean_runner if clean_runner is not None and suite in clean_suites else runner
                active.run(suite, active.command(suite, suite), SUITE_TIMEOUT_OVERRIDES.get(suite))

            if scaffolding_ok:
                if args.workers > 1 and len(regular_suites) > 1:
                    with ThreadPoolExecutor(max_workers=args.workers) as pool:
                        list(pool.map(run_regular, regular_suites))
                else:
                    for suite in regular_suites:
                        run_regular(suite)
                if run_network:
                    for suite in network_suites:
                        runner.network(suite)
                        for variant in VARIANTS.get(suite, []):
                            runner.network(suite, (variant,))
            if clean_runner is not None:
                runner.results.extend(clean_runner.results)
        report = report_metadata(args.profile, engine, selected_suites, run_network, args.timeout,
                                 started_at, workers=args.workers, shard=shard,
                                 skip_python=args.skip_python)
        report["results"] = sort_results(runner.results, selected_suites)
        (directory / "results.json").write_text(json.dumps(report, indent=2), encoding="utf-8")
        passed = all(result["status"] == "passed" for result in runner.results)
        print(f"{len(runner.results)} processes; {'PASS' if passed else 'FAIL'}; {directory / 'results.json'}")
        return 0 if passed else 1
    except (OSError, ValueError) as error:
        print(f"Verification could not run: {error}", file=sys.stderr)
        return 2
    finally:
        if network_lock is not None:
            network_lock.close()


if __name__ == "__main__":
    sys.exit(main())
