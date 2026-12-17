# Online P2P multiplayer with Room Codes (Noray)

Open Tabletop can connect two players behind home routers without a project-operated game server. The host desktop remains authoritative for all rules, dice, saves, and replays. An optional **Noray** rendezvous/relay service is used only to exchange UDP endpoints and, when NAT hole punching is blocked, forward opaque ENet UDP packets.

## Player flow

1. Open **New match → Play over LAN**, switch **Connection mode** to **Online (Room Code)**.
2. Enter the **Relay / Noray Server** address (`host:port`, for example `relay.example.com:8890`). This address is stored locally in `ui_settings.cfg`.
3. As host, choose **Host Online**. Once registration finishes, the panel shows a copyable **Room Code** (for example `OT-7K3M-9P2X`) and a copy button.
4. Share the room code out of band (chat or voice). The guest opens the same panel, enters the server and room code, then chooses **Join Online** or **Spectate Online**.
5. Direct NAT hole punching is attempted first. If it times out, the guest automatically retries through the Noray UDP relay and the panel badge changes to **UDP Relay**. If the relay is unavailable, fall back to Direct LAN or a VPN with a port-forwarded host.

Disconnected guests can choose **Reconnect** from the status banner. The reconnect coordinator remembers the Noray server, room code, and role without asking for the code again. Guest credentials and seat reservations are unchanged from Direct LAN play.

## Privacy and authority boundaries

- **No rules or assets leave the host PC.** Only ENet match traffic and unit-type/loadout identifiers travel between peers, exactly as on Direct LAN.
- **No central match state.** Noray handles room registration, peer endpoint exchange, and UDP relaying only. The host remains the single source of truth for commands, snapshots, and results.
- **No account service.** Room codes are ephemeral rendezvous identifiers; no project-operated game server or account system is required.
- **Direct LAN stays offline.** Host LAN / Join / Spectate and LAN discovery continue to work without internet access or any Noray server.

## Self-hosting Noray

Noray is an open-source MIT project (`foxssake/noray`). One Docker command starts a relay you control:

```text
docker run --rm -p 8890:8890 -p 8809:8809/udp -p 49152-51200:49152-51200/udp ghcr.io/foxssake/noray:main
```

Expose:

- `8890/tcp` — control channel (the `Relay / Noray Server` address uses this port).
- `8809/udp` — UDP remote-address registrar.
- `49152-51200/udp` (or your configured range) — UDP relay ports. If relay traffic fails behind Docker, use `--network host`.

Then enter `your-server-host:8890` in the **Relay / Noray Server** field. Leaving the field empty is valid for offline/Direct LAN play; no default third-party relay is bundled.

## Testing and limitations

Offline loopback verification uses `tools/mock_noray_server.py` (stdlib-only Python; supports `--force-relay` for deterministic relay fallback tests):

```text
python -m unittest tests.test_mock_noray_server
python tools/run_noray_loopback.py --godot <Godot 4.7.2 console>
godot --headless --path . --script res://tests/test_noray_transport_network.gd
godot --headless --path . --script res://tests/test_noray_ui.gd
python tools/localization_tool.py audit
python tools/verify.py --profile demo --network --workers 4 --timeout 300
```

Loopback tests verify protocol registration, direct NAT punch and forced relay match command round-trips, spectator admission, reconnect through the Room Code, cancellation/failure states, UI mode switching and localization. `tools/run_noray_loopback.py` is the CI gate used by `.github/workflows/verify.yml` (headless import plus the standalone orchestrator). They do not replace separate-machine testing across real NATs with an external self-hosted Noray instance.
