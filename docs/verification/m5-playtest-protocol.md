# M5 Multi-Matchup Playtest & Release Build Protocol

**Scope:** Defines the human 5-round playtest acceptance protocol across 3+ distinct matchups and the reproducible Windows/Linux native export procedure for Milestone M5. Automated headless suites verify UI layout, focus navigation, localization, and 23-faction ForceOrg parity, but **do not** substitute for human comprehension playtests.

---

## 1. Multi-Matchup Human Playtest Protocol (3+ Distinct Matchups)

Run three or more complete 5-round matches with human players using the isolated playtest launcher (`tools/run_playtest.py`), covering distinct army mechanics:

1. **`marine-tactical-training-v1`** — Space Marines (*Fire and Manoeuvre* vs. *Close Assault*, Gladius abilities, Combat Doctrines, Core Stratagems).
2. **`marines-vs-necrons-v1`** — Space Marines vs. Necrons (*Reanimation Protocols*, *Awakened Dynasty* / *Canoptek Court*).
3. **`marines-vs-tyranids-v1`** — Space Marines vs. Tyranids (*Synapse*, *Shadow in the Warp*, *Invasion Fleet*).
4. *(Optional 4th)* **`marines-vs-astra-militarum-v1`** — Space Marines vs. Astra Militarum (*Voice of Command* Orders, *Combined Arms*).

### Launch a Session

```powershell
python tools/run_playtest.py --matchup marines-vs-necrons-v1 --godot "C:\Godot\4.7.2\Godot_v4.7.2-stable_win64.exe"
```

This creates an isolated `user://` profile and a blank record under `.tools/playtest-<matchup>-<timestamp>/session-record.md`. After completing the 5-round match, fill in:
- `Window size`, `UI scale`, `Locale` (`en` or `pt_BR`), and `Crashes or deadlocks` (`0` / `none` if clean).
- Per-round duration and observed friction/hesitation notes.
- Every gate outcome (`pass`, `partial`, `blocked`, `not observed`) with concrete evidence notes.

### Validate Records

Validate a single session or an entire M5 milestone folder:

```powershell
python tools/validate_playtest.py ".tools/playtest-marines-vs-necrons-.../session-record.md"
python tools/validate_playtest.py --milestone-dir ".tools/playtest-m5" --min-matchups 3
```

---

## 2. Reproducible Windows & Linux Native Builds

Export clean, deterministic release artifacts excluding third-party rules exports, `tests/`, `tools/`, `docs/`, and local ForceOrg caches:

```powershell
# Clean data-free .pck + startup + localization smoke check:
python tools/build_release.py --godot "C:\Godot\4.7.2\Godot_v4.7.2-stable_win64_console.exe" --target pack --version 0.1.0-m5 --timeout 300

# Native Windows executable + deterministic zip (requires Godot 4.7.2 export templates):
python tools/build_release.py --godot "C:\Godot\4.7.2\Godot_v4.7.2-stable_win64_console.exe" --target windows --templates "%APPDATA%\Godot\export_templates\4.7.2.stable" --version 0.1.0-m5

# Native Linux x86_64 binary + deterministic tar.gz (on Linux with 4.7.2 export templates):
python tools/build_release.py --godot /path/to/godot --target linux --templates ~/.local/share/godot/export_templates/4.7.2.stable --version 0.1.0-m5
```

Every run writes:
- `SHA256SUMS-<target>.txt`
- `build-manifest-<target>.json` (with `hygiene_clean: true` verifying zero forbidden paths)

On GitHub Actions, `.github/workflows/release-builds.yml` builds and uploads both `windows-latest` and `ubuntu-latest` native release archives on `workflow_dispatch` or `v*` tags.
