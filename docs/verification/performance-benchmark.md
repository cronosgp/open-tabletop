# Runtime performance telemetry and benchmark guide

Open Tabletop includes an in-engine performance monitor (`PerfMetrics`), a toggleable HUD overlay (`F3`), and an automated OpenGL benchmark suite (`tools/profile_runtime.gd` + `tools/run_perf_benchmark.py`).

## Live performance overlay (`F3`)

- Press `F3` in game to toggle `PerfOverlay` (`scripts/ui/perf_overlay.gd`).
- Enabling the overlay activates `PerfMetrics` (`scripts/ui/perf_metrics.gd`), sampling at 4 Hz with near-zero overhead while disabled.
- Displayed counters: FPS, frame time (`avg` / `p95` / `max` ms), `_process` (`avg` / `p95` ms), input-to-render latency (`p95` ms), OpenGL draw calls, primitives, active scene tree node count, static/VRAM usage, and top `_process`/`_refresh` sub-scopes (`refresh_total`, `camera_update`, `hover_guides`, `hud_sync`, `m11_session`).
- **Save JSON** writes a timestamped snapshot under `user://perf/`; **Reset** clears rolling ring buffers.

## Reproducible benchmark runner

Raw benchmark JSON outputs live under `.tools/` (gitignored; keep telemetry dumps out of Git).

```powershell
# Run OpenGL benchmark and fail if p95 budgets or camera deltas regress
python tools/run_perf_benchmark.py --label after --compare .tools/perf-baseline.json --check-budgets
```

Direct unthrottled OpenGL run (`--disable-vsync`, avoids VSync quantization when measuring CPU/UI frame cost):

```powershell
Godot_v4.7.2-stable_win64_console.exe --disable-vsync --rendering-method gl_compatibility --path . --script tools/profile_runtime.gd -- --label=after-novsync --out=.tools/perf-after-novsync.json
```

## Measured Windows OpenGL (`gl_compatibility`, RX 6750 XT) results

Comparison recorded via `tools/run_perf_benchmark.py --label after --compare .tools/perf-baseline.json --check-budgets` (Godot 4.7.2, 20-unit tactical match):

| Scenario | Baseline `_process` p95 | After `_process` p95 | Baseline Draws | After Draws | Notes |
| --- | --- | --- | --- | --- | --- |
| `match_start` | `193.94 ms` | `0.38 ms` | `246` | `228` | Frame p95 `239.11 -> 44.95 ms` |
| `ui_button_hover` | `1.18 ms` | `0.54 ms` | `249` | `237` | `--disable-vsync`: `0.11 ms` `_process` p95 |
| `board_hover_movement` | `0.82 ms` | `0.19 ms` | `249` | `237` | `--disable-vsync`: `0.06 ms` `_process` p95 |
| `rapid_selection_clicks` | `0.87 ms` | `0.28 ms` | `220` | `208` | Click input p95 `26.55 -> 8.08 ms` |
| `camera_wasd_qe` | `0.82 ms` | `0.48 ms` | `220` | `185` | `pan_distance=10.73`, `orbit_radians=2.748` |

Unthrottled (`--disable-vsync`) selection-click `refresh_total` in `.tools/perf-after-novsync.json` measured `4.59 ms` avg (`6.89 ms` p95, `7.47 ms` max) vs `585.38 ms` baseline `match_start` `refresh_total` avg, with `--disable-vsync` frame p95 at `7.73 ms` (`ui_button_hover`), `1.20 ms` (`board_hover_movement`), `8.70 ms` (`rapid_selection_clicks`), and `1.12 ms` (`camera_wasd_qe`). Initial ForceOrg local OBJ/PNG load on `match_start` (`spawn_pieces`) remains synchronous (~`4.3–5.8 s` on local machine).

## Hardening W1 streamed-visuals benchmark rerun (15 December 2026)

`python tools/run_perf_benchmark.py --godot <Godot 4.7.2 console> --label hardening-after-w1 --compare .tools/perf-baseline.json --check-budgets` ran windowed on the AMD Radeon RX 6750 XT (`forward_plus`, `.tools/perf-hardening-after-w1.json`, 20-unit tactical match). All configured p95 process and camera-delta budgets passed (no `BUDGET FAILURES`), and the baseline comparison improved frame p95 across all five scenarios:

| Scenario | Baseline frame p95 | Hardening frame p95 | Hardening `_process` p95 | Draws | Notes |
| --- | --- | --- | --- | --- | --- |
| `match_start` | `239.11 ms` | `49.20 ms` | `0.17 ms` | `347` | `match_start_first_frame_ms=2383.04 ms`, `time_to_all_visuals_attached_ms=7667.34 ms`, `visuals_ready_frames=249`, `spawn_pieces=205.29 ms`; async loader active |
| `ui_button_hover` | `33.67 ms` | `13.69 ms` | `0.12 ms` | `356` | input latency p95 `0.32 ms` |
| `board_hover_movement` | `33.80 ms` | `15.21 ms` | `1.75 ms` | `361` | input latency p95 `1.81 ms` |
| `rapid_selection_clicks` | `58.69 ms` | `38.48 ms` | `1.86 ms` | `367` | click input latency p95 `34.19 ms` |
| `camera_wasd_qe` | `33.01 ms` | `13.75 ms` | `0.42 ms` | `341` | `pan_distance=11.35`, `orbit_radians=1.442` |

The first-frame setup work still takes ~`2.38 s` in this benchmark profile while visuals stream in over `249` frames with the loading badge; manual qualitative smoothness review in a live ForceOrg match remains open.
