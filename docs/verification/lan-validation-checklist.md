# Separate-Machine LAN Validation Checklist

Separate-machine LAN validation is a physical two-computer integration gate. Loopback runs on a single machine **never** substitute for this checklist.

## Prerequisites

- Two separate computers on the same LAN (or mesh VPN such as Tailscale / ZeroTier), checked out to the **same git commit** and running the **same Godot 4.7.2 build**.
- UDP port `24560` (or the chosen UDP port in **Play over LAN**) allowed inbound on Machine A (Host) firewall.

## 1. Automated Cross-Machine 5-Round Check

On **Machine A (Host)**:

```text
python tools/run_lan_validation.py --role host --godot /path/to/godot
```

On **Machine B (Client)**, using the LAN IPv4 printed by Machine A:

```text
python tools/run_lan_validation.py --role client --godot /path/to/godot --host-address <host-lan-ip>
```

Repeat with `--tactical` on both machines to verify the asymmetric Fire and Manoeuvre vs. Close Assault profile. Confirm both JSON reports under `.tools/` record `exit_code: 0` and **identical** `final_state_sha256`.

For automated bidirectional execution over SSH (including UDP `24560`/`24562` preflight, `mirror`, `tactical`, `reconnect`, `m11` + Spectator/Chess Clock/discovery/remote `.otreplay` playback, `reverse-reconnect`, `reverse-mirror`, and optional `--include-fault-stress`), run `python tools/run_ssh_lan_suite.py --remote <user@host> --local-godot <path-to-godot>`.

## 2. Interactive UI Match & Mid-Decision Recovery

> Automated coverage (14 Dec 2026): `tests/test_lan_gui_checklist_network.gd` via `tools/run_ssh_lan_suite.py --include-gui-checklist [--windowed-host-captures]` drives these same widgets across two PCs (panel copy/scan/host/join, unequal cache, paused banner + blocked mutations, reconnect, `ConfirmationDialog` seat release, UI replay export + remote `ReplayControlsBar` scrubbing) with matching FINAL STATE SHA-256. The steps below remain the human-operated version of this checklist.

1. **Unequal Local Asset Cache:** On Machine A, configure `ForceOrg.json` with local miniatures; on Machine B, choose **Continue without models** (no `ForceOrg.json`).
2. **Host & Join via LAN Panel:** Machine A copies its LAN `IP:Port` from **Play over LAN** (`Copy address`) and presses **Host LAN**. Machine B enters that `IP:Port` and presses **Join**. Verify both armies deploy and reach Turn 1.
3. **Mid-Decision Disconnect & Reconnect:** Open a pending reaction (e.g., `Command Re-roll` or `Fire Overwatch`). Disconnect Machine B's network adapter (or close the client) while Machine A stays running.
   - Verify Machine A displays the **LAN Match Paused** banner with `Release reserved seat` and blocks phase/action mutations while `guest_id == 0`.
   - Reconnect Machine B (via the **Reconnect** banner or **Join**). Verify Machine B restores the exact pending decision and resolves it without duplicate dice or journal entries.
4. **Seat Release Verification:** Disconnect Machine B again, confirm **Release reserved seat** on Machine A, and verify Machine B (or a fresh profile) can claim a new credential.
5. **5-Round Completion & Replay Export/Playback:** Finish the match, click **Export replay** (or open **Battle log** → **Export replay**), transfer the `.otreplay` file from `user://matches/replays/` to Machine B's `user://matches/replays/`, open **Results** → **Watch replay** on Machine B, and scrub through steps in read-only mode.

## 3. Recording Evidence

Record both machines' OS, Godot version, commit SHA, LAN topology, JSON report paths, and matching `FINAL STATE SHA-256` in [verification-results.md](verification-results.md) before promoting M4 from `Loopback Validated` to `LAN-Validated`.
