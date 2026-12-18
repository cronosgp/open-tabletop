# Open Tabletop — Quickstart (`v0.1.0` Early Access)

Open Tabletop is a free, open-source desktop tabletop tactics client built in Godot 4.7 targeting **Warhammer 40,000 11th Edition**.

---

## 1. Launching & First-Run Setup

- **Windows:** Extract the `.zip` archive to a writable folder and run `open-tabletop.exe`.
  - Because `v0.1.0` binaries are unsigned, Windows SmartScreen may show *"Windows protected your PC"*. Click **More info → Run anyway** after verifying the `SHA256SUMS-windows.txt` checksum.
- **Linux:** Extract the `.tar.gz` archive (`tar -xzf open-tabletop-*.tar.gz`) and run `./open-tabletop.x86_64`.
- **macOS:** Extract the `.zip` archive and open `OpenTabletop.app`.
  - Because `v0.1.0` is unsigned/unnotarized, macOS Gatekeeper may block the first launch. Right-click `OpenTabletop.app` → **Open** (or allow via **System Settings → Privacy & Security**).

On first launch, choose **Continue without models** to play immediately using built-in procedural 3D miniature silhouettes (correct base sizes, hulls, and role profiles with zero external downloads).

---

## 2. Play in Under 60 Seconds

1. **Classic Battles (Recommended First Match):** Click **Classic Battles** on the title screen, pick a **Skirmish** (500 pts) or **Incursion** (1,000 pts) preset, and launch in **Solo vs AI** or **Hot-Seat**.
2. **Tactical Training:** Click **Start tactical training** for a guided two-force Space Marines match with optional ability prompts.
3. **Army Builder & `.otlist` Rosters:** Open **Army & Models** to build lists across 23 standard 11e factions (`992` profiles), validate 11e muster legality, or import/export `.otlist` and BattleScribe/New Recruit JSON rosters.
4. **Battlefield Editor:** Open **Battlefields** to edit or clone 52 official 11e layouts and export custom `.otmap` boards.

---

## 3. Controls

- **Left-click** miniature base: Select unit / model
- **Right-click** board / enemy: Request move or assign target
- **W / A / S / D**: Pan camera · **Middle-drag**: Orbit · **Scroll**: Zoom · **Q / E**: Rotate hull/object · **F**: Focus selected unit · **I**: Inspect datasheet
- **G**: Toggle whole-squad movement · **Y**: Toggle Reaction Yield auto-pass · **F3**: Performance overlay · **F12**: Export allowlisted bug-report ZIP

---

## 4. Multiplayer

- **Direct LAN:** Host opens **New match → Play over LAN**, shares LAN IP + UDP port (`24560` default; LAN discovery on UDP `24562`). Host desktop stays authoritative. Supports up to 4 Spectators, Chess Clock, Match Chat, 3D Pings, and mid-decision reconnect.
- **Online (Room Code · Experimental):** Select **Online (Room Code · Experimental)** and enter a **Noray** relay/rendezvous server (`host:port`). **No default server is bundled** — you can self-host `ghcr.io/foxssake/noray:main` via Docker.

---

## 5. Optional Local `ForceOrg.json` Miniatures

Third-party 3D sculpts are never bundled or transmitted between players. If you have a local `ForceOrg.json` catalog, you can point **Army & Models** to it (converting Unity bundles requires local Python 3.10+ and `UnityPy==1.25.4`).

---

## 6. Early Access Scope & Bug Reports

- **Rules & Capabilities:** Open **Capability Inspector** in Army Library or Help to check exact validation/source status. Stratagems marked **`Log only`** spend CP and record the activation in the match journal — apply their custom tabletop effect manually.
- **Reporting Bugs:** Press **F12** in-game to generate an allowlisted diagnostic ZIP bundle (contains no third-party visuals or rules exports) and attach it to a GitHub issue.
