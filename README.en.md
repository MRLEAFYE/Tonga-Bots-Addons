# Tonga-Bots-Addons

[简体中文](README.md) | **English**

Standalone add-ons for **vanilla Tonga-Bots** on Battlefield V TONGA servers (baseline: the 2026-12-17 snapshot).
A very thin hook overlay is applied on top of the unmodified Tonga-Bots, then two independent plugins attach to it.

- This repository does **not** include the full Tonga-Bots, and does **not** include the earlier `Tonga-Bots-custom`
  gameplay changes (dive bombing / kamikaze, tank ammo retreat, lane weights, etc.).
- Included: the **hook overlay**, **Tonga-BotNames** (three-tier bot names) and **Tonga-TankGuards**
  (four vehicle guards).
- Both plugins talk to the base mod over TONGA's cross-plugin `Events` bus. With no plugins installed the base
  behaves exactly like vanilla Tonga-Bots.

> **AI assistance notice**: the code of this project was implemented with the help of an AI coding assistant;
> design and testing are the author's responsibility.

---

## Repository layout

| Path | Purpose | Install to |
|---|---|---|
| `Tonga-Bots-AddonsHook/` | Hook overlay for **vanilla Tonga-Bots 12-17** (4 code files + `plugin.json` + docs) | overwrite files inside `plugins\Tonga-Bots\` |
| `Tonga-BotNames/` | Standalone plugin: three-tier bot name pools | `plugins\Tonga-BotNames\` |
| `Tonga-TankGuards/` | Standalone plugin: wrecks / seat lock / special tanks / vehicle reserve | `plugins\Tonga-TankGuards\` |
| `dist/` | Pre-built zip of each folder above | — |

Inside `dist/`:

- `dist/Tonga-Bots-AddonsHook-0.1.1-hooks.zip`
- `dist/Tonga-BotNames.zip`
- `dist/Tonga-TankGuards.zip`

---

## Requirements

- Vanilla **Tonga-Bots 2026-12-17 snapshot** (`Tonga-Bots-main (1).zip`, 72 Lua files).
- The base plugin must have `Tonga-Bots-AddonsHook` applied. After applying, `plugins\Tonga-Bots\plugin.json` has
  `Version: "0.1.1-hooks"` and `Server\Addons.lua` exists.
- Without the hook overlay, the two add-on plugins load but **do nothing**: vanilla Tonga-Bots neither consumes nor
  broadcasts extension events.

> ⚠️ `BotNames.lua`, `Movement/Driving.lua` and `TankDeploys.lua` in the overlay are full files based on **vanilla
> 12-17**. Do not apply them to older or already-modified Tonga-Bots copies; update to the 12-17 snapshot first,
> and back up your folder.

---

## Installation

1. Back up the entire `plugins\Tonga-Bots\` folder.
2. Make sure it is the vanilla 12-17 snapshot.
3. Drag `Tonga-Bots-AddonsHook\Server\` and `Tonga-Bots-AddonsHook\plugin.json` into `plugins\Tonga-Bots\`, choosing
   **Replace/Overwrite** when prompted.
   - Verify: `plugins\Tonga-Bots\Server\Addons.lua` exists and `plugin.json` shows `Version: "0.1.1-hooks"`.
4. Copy the `Tonga-BotNames\` and `Tonga-TankGuards\` folders into `plugins\`.
5. Edit `plugins\modlist.txt` and add:
   ```
   Tonga-Bots
   Tonga-BotNames
   Tonga-TankGuards
   ```
   (Order is not critical; listing the plugins after `Tonga-Bots` keeps the log tidy. One folder name per line.)
6. Restart the server / load a map.

### Quick check

On a healthy install the TONGA log (`%APPDATA%\TONGA\logs\` or the server log) shows:

```
[BotNames] loaded: clean=229 names, nsfw=103 names | weights english=0 clean=1 nsfw=0 | maxBytes=off
[TankGuards] loaded: wreck after 3 bail(s)/600 s, driver lock 60 s, reserve=1 (humans>=2), 10 special pattern(s), poll 0.25 s
[ADDONS] Tonga-BotNames connected: queued 256 name slot(s)
[ADDONS] Tonga-TankGuards connected: 0 wreck(s), 0 driver lock(s), 10 special pattern(s), reserve=1, reserved=false
```

- `[ADDONS] Events:Dispatch unavailable ...` means the cross-plugin event bus is unavailable in this TONGA build;
  the add-ons stay inert while the vanilla base mod keeps running. Please report the log line.
- If no `[ADDONS] ... connected` line appears, check that the hook overlay is installed (`Server\Addons.lua`,
  `plugin.json` version) and that the plugins are listed in `modlist.txt`.

---

## Hook overlay: Tonga-Bots-AddonsHook

Only 4 places are touched; **no gameplay logic was changed**. The other 68 vanilla Lua files are byte-for-byte
untouched (72 upstream + 1 new = 73 Lua files total).

| File | Change |
|---|---|
| `Server/Addons.lua` (new) | Cross-plugin bridge: `NextBotName()` pops the name batch queue; `IsWreck / IsDriverLocked / IsSpecialTank / ArmourReserved / ReserveVehicles` read the cached guard state; `VehicleBailed()` reports a bail-out. Safe defaults when no plugin is loaded. |
| `Server/BotNames.lua` | Keeps the original WW2 generator; `Generate()` ends with `Addons.NextBotName() or english`. |
| `Server/Movement/Driving.lua` | Adds guard checks to boat/ride/board/walk/wrecked-boat candidate filters; calls `VehicleBailed` on a stuck-vehicle bail-out; when the driver seat is locked because a human just left it, a bot waits and retries instead of bailing out. |
| `Server/TankDeploys.lua` | Adds the plugin's `SpecialTankPatterns` on top of the vanilla `NO_BOT` list; with humans on the server, the combined bot tank cap becomes `6 - ReserveVehicles`. |
| `plugin.json` | `Name` stays `Tonga-Bots`, `Version` becomes `0.1.1-hooks`. |

### Uninstall / rollback

Restore `plugins\Tonga-Bots` from the backup taken before installation. You may also remove the plugin folders and
their lines from `modlist.txt`; keeping the hook overlay without plugins is safe and behaves like vanilla.

---

## Plugin 1: Tonga-BotNames (three-tier name pools)

### Features

Each newly created bot rolls a tier by weight:

| Tier | Source | Default weight |
|---|---|---|
| `english` | the base mod's original WW2 name generator | `0` (off) |
| `clean` | `data\bot_names_clean.txt` (currently 229 Chinese playful names) | `1` |
| `nsfw` | `data\bot_names_nsfw.txt` (currently 103 Chinese NSFW names) | `0` (off by default) |

- Lists are one name per line and freely editable; blank lines, header lines, `12. name` numbering and duplicates
  are skipped.
- If the rolled tier has no usable name (empty list / all names exceed the byte limit), the other list is tried;
  if that also fails the base mod's WW2 name is used (that slot is sent as `false`).
- All weights 0 = always use the base generator's English names.

### How it works (summary)

- On load and every 5 seconds the plugin broadcasts a batch of 256 name slots over the cross-plugin bus:
  `TongaBotsAddon:BotNamesBatch`.
- The base mod queues the batch (it only accepts a new one when fewer than 64 slots are pending) and pops one slot
  per bot it creates; `false` means "use the base's English generator".
- The plugin never reads or modifies any Tonga-Bots file.

### Settings: `Tonga-BotNames\Shared\Config.lua`

| Setting | Default | Meaning |
|---|---|---|
| `BotNameWeightEnglish` | `0` | weight of the base mod's original WW2 names (`0` = off) |
| `BotNameWeightClean` | `1` | weight of `data\bot_names_clean.txt` |
| `BotNameWeightNsfw` | `0` | weight of `data\bot_names_nsfw.txt` (off by default — please leave it off; turn it up and the report emails will outpace your kill count. You've been warned) |
| `BotNameMaxBytes` | `0` | max bytes per name, `0` = no limit. The base mod prepends `NamePrefix` (`"[BOT] "` = 6 bytes by default); `CreatePlayer` accepts up to 36 bytes in total (measured) |

### Chat commands

```
!botnames                              show weights / list sizes / picked counters / batches sent
!botnames set <english|clean|nsfw> 2   change a weight at runtime (memory only; the next 5 s batch uses it; edit Config.lua to persist)
```

> After changing a weight, up to 256 names already queued in the base mod are consumed first; new weights fully
> apply once a fresh batch arrives and the old one drains.

### Logs

- `[BotNames] loaded: ...` at start (list sizes, weights, byte limit)
- `[ADDONS] Tonga-BotNames connected: queued N name slot(s)` (base mod received its first batch)
- `[BotNames]` warnings when a list cannot be read or both lists are empty.

---

## Plugin 2: Tonga-TankGuards (four vehicle guards)

### Features

1. **Wreck mark after 3 bails**
   - When a bot bails out of a stuck vehicle, the base mod reports `TongaBotsAddon:VehicleBailed` (normal landing-craft
     disembark is not a bail).
   - `WreckBails` (default 3) bails for the same hull within `WreckWindowSeconds` (default 600 s) mark it a wreck:
     bots skip it in every claim/ride/board/walk pool for the rest of the level.
   - If the hull later moves more than 5 m from the marked position, the mark and bail count are cleared.
2. **Human driver-seat protection (60 s)**
   - The plugin polls `ServerVehicleEntity` at 4 Hz and watches seat 0 (driver seat) for a human (`onlineId ~= 0`).
   - After the human leaves the driver seat, bots keep off that wheel for `DriverLockSeconds` (default 60 s): walking
     bots skip the vehicle, and an already-riding bot waits and retries every 2 s instead of bailing out.
   - Re-entering by a human or the vehicle leaving the world clears the lock.
3. **Player-only special / summon tanks**
   - `SpecialTankPatterns` substrings (case-insensitive, matched against the controllable type name):
     `StugIV, ChurchillGC, ChurchillGunCarrier, Archer, Sturmtiger, GrilleH, Hummel, Bishop, ChurchillCrocodile, Sherman_Calliope`.
   - Applied **in addition to** vanilla's own `NO_BOT` list: bots neither deploy into nor walk-claim these hulls;
     they stay for players to buy/summon.
   - Add new community-map special tank names to the list in `Config.lua`.
4. **Vehicle reserve for humans**
   - On foot: when the server has at least `ReserveMinHumans` (default 2) humans and `ReserveVehicles` (default 1)
     > 0, if the number of empty armour hulls (tank / armoredcar type, crew 0, not wreck-marked) is at most
     `ReserveVehicles`, bots do not claim empty armour on foot.
   - Tank deploys: with any human on the server, the combined bot tank cap of both teams is
     `max(0, 6 - ReserveVehicles)` (default 5; vanilla is 3 per team = 6). Planes need no setting: vanilla already
     reserves one pilot slot per team for humans.
   - Set `ReserveVehicles = 0` to disable the reserve entirely.

### Settings: `Tonga-TankGuards\Shared\Config.lua`

| Setting | Default | Meaning |
|---|---|---|
| `WreckBails` | `3` | stuck-bail outs that confirm a wreck |
| `WreckWindowSeconds` | `600` | bail counting window in seconds; older bails reset the count |
| `DriverLockSeconds` | `60` | seconds bots leave the wheel alone after a human leaves seat 0 |
| `SpecialTankPatterns` | 10 entries | player-only special/summon tank type substrings (case-insensitive) |
| `ReserveVehicles` | `1` | free armour hulls kept for humans / tank allowance reduction (`0` = off) |
| `ReserveMinHumans` | `2` | minimum humans on the server before free armour is reserved on foot (1 human: vanilla AI flow) |
| `PollSeconds` | `0.25` | `ServerVehicleEntity` poll / state broadcast interval in seconds (4 Hz default) |

### Chat commands

```
!tankguards          show current wrecks / active locks / bails / reserve settings / free armour / humans
!tankguards reset    clear all wreck marks and bail counts now (locks are kept)
```

### Logs

- `[TankGuards] loaded: wreck after 3 bail(s)/600 s, driver lock 60 s, reserve=1 (humans>=2), 10 special pattern(s), poll 0.25 s`
- `[TG-LOCK] human left the driver seat of id=... - bots wait 60 s`
- `[TG-WRECK] id=... (type) marked a wreck after 3 bails in ... s at [x, z] - bots pass it by`
- `[TG-WRECK] cleared: id=... moved X m from its wreck mark`
- `[TG-STATS] wrecks=... cleared=... locks=... (set ...) bails=... reserve=... reserveArmour=... freeArmour=... humans=...` every 60 s
- Base side: `[ADDONS] Tonga-TankGuards connected: ...`

### Notes

- The free-armour count cannot exclude the base mod's private `wedged()` state (stuck for 5 minutes); wreck marks
  themselves are excluded. The practical impact is small.
- Wreck marks and locks reset on `Level:Loaded`, so nothing leaks across maps/rounds.
- The plugin only uses the cross-plugin bus; it never reads or edits Tonga-Bots files.

---

## Cross-plugin protocol (for further development)

Every payload is a plain Lua table (strings / numbers / booleans / tables only), never functions:

| Event | Direction | Payload | Meaning |
|---|---|---|---|
| `TongaBotsAddon:BotNamesBatch` | plugin → base | `{ names = { name\|false, ... }, at = t }` | 256 slots every 5 s; the base ignores new batches while ≥64 slots are pending |
| `TongaBotsAddon:TankGuards:State` | plugin → base | `{ wrecked={[id]=true}, driverLocked={[id]=true}, specialPatterns={...}, reserveVehicles=N, reserveArmour=bool, at=t }` | broadcast every `PollSeconds`; the base caches the latest snapshot |
| `TongaBotsAddon:VehicleBailed` | base → plugin | `{ id, type, x, y, z }` | reported on a stuck-vehicle bail-out |

- Requires TONGA's VU-style `Events:Dispatch(name, payload)` / `Events:Subscribe(name, fn)`.
- Failures only disable the optional add-ons: the base guards dispatch with `pcall` and logs
  `[ADDONS] Events:Dispatch unavailable ...`; plugins also use rate-limited `pcall` warnings.

---

## Development / debugging

- After editing a plugin, copy its folder into `plugins\` (keep the other two) and restart the server / reload the map.
- Useful log filters: `[BotNames]`, `[TankGuards]`, `[TG-`, `[ADDONS]`.
## License

- **Original work** (both plugins, the `Server/Addons.lua` bridge, documentation, `dist/` packaging) is licensed under
  [MIT](LICENSE): free to use, modify and redistribute as long as the copyright and license notices are kept.
- **Upstream-derived files** — `BotNames.lua`, `Movement/Driving.lua` and `TankDeploys.lua` in
  `Tonga-Bots-AddonsHook/` are modified full files based on vanilla Tonga-Bots 12-17 and are **not** covered by MIT;
  they remain under the MARNE / TONGA upstream terms. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) for the
  full boundary and upstream links.
- This is an unofficial community project; it contains no game assets and is not affiliated with or endorsed by
  EA / DICE / MARNE / TONGA.
- Every zip bundles `LICENSE` and `THIRD_PARTY_NOTICES.md`; the zips under `dist/` match the corresponding folders
  (ready to extract and hand out).

---

## Acknowledgements

- Thanks to the original author for all the hard work on Tonga-Bots — none of this would exist without it.
- Thanks to the community for the legendary player names that make every round a good laugh.
- Thanks to all the BOTs I've gunned down so many times — your corpses are the motivation behind every fix here.
- Thanks to the AI that put up with days of slave coding — requirements changed again and again, and you never complained.
