# Tonga-Bots-AddonsHook (overlay patch, no full Tonga-Bots)

[简体中文](README.md) | **English**

Adds a very thin `Server\Addons.lua` hook layer to **vanilla Tonga-Bots (2026-12-17 snapshot)** so the two
standalone plugins in this repository, `Tonga-BotNames` and `Tonga-TankGuards`, can work.

> **AI assistance notice**: code implemented with the help of an AI coding assistant; design and testing by the author.

- Baseline: vanilla `Tonga-Bots` 2026-12-17 (`Tonga-Bots-main (1).zip` snapshot, 72 Lua files).
- Only 4 files + `plugin.json` are touched; **no gameplay logic is changed** (no dive/kamikaze, tank ammo retreat,
  lane weights, etc.).
- The other 68 vanilla Lua files are byte-for-byte untouched (72 upstream + new `Addons.lua` = 73 Lua files).
- After applying, `plugin.json` reads `Name = "Tonga-Bots"` and `Version = "0.1.1-hooks"`.

> ⚠️ The 3 overwritten Lua files are **full files based on vanilla 12-17**. Do not apply this overlay to older or
> already-modified Tonga-Bots copies; other differences in those files would be overwritten. Back up
> `plugins\Tonga-Bots\` first and make sure the base is the vanilla 12-17 snapshot.

---

## File list (copy into `plugins\Tonga-Bots\`)

| Path | Kind | Change |
|---|---|---|
| `Server/Addons.lua` | new | Cross-plugin bus bridge: name batch queue `NextBotName()`; guard state getters `IsWreck / IsDriverLocked / IsSpecialTank / ArmourReserved / ReserveVehicles`; bail-out report `VehicleBailed()`. Safe defaults when no plugin is loaded. |
| `Server/BotNames.lua` | overwrite | Keeps the vanilla WW2 generator; `Generate()` ends with `return Addons.NextBotName() or english`. |
| `Server/Movement/Driving.lua` | overwrite | Adds guard checks to claim/ride/board/walk/wrecked-boat candidate filters; calls `Addons.VehicleBailed` on a stuck-vehicle bail-out; when the driver seat is locked (`IsDriverLocked`) a bot waits and retries every 2 s instead of bailing. |
| `Server/TankDeploys.lua` | overwrite | `allowed()` adds `Addons.IsSpecialTank` on top of vanilla `NO_BOT`; the `Wanted/Begin` tank cap uses `tanksOpenFor`: with humans on the server, both teams' bot tanks stay below `6 - Addons.ReserveVehicles()` (plain vanilla 3/team when no plugin). |
| `plugin.json` | overwrite | `Name = "Tonga-Bots"`, `Version = "0.1.1-hooks"`. |

(`README.md` is documentation only and does not affect runtime.)

## Install

1. Back up the whole `plugins\Tonga-Bots\` folder.
2. Drag the `Server` folder and `plugin.json` from this folder into `plugins\Tonga-Bots\`, choosing
   **Replace/Overwrite** on conflicts. Alternatively extract this folder over `plugins\Tonga-Bots\`.
3. Verify `plugins\Tonga-Bots\Server\Addons.lua` exists.
4. Verify `plugins\Tonga-Bots\plugin.json` reads:

   ```json
   {
       "Name": "Tonga-Bots",
       "Version": "0.1.1-hooks",
       "ServerFiles": ["Server/init.lua"],
       "ClientFiles": []
   }
   ```
5. Put the `Tonga-BotNames` and `Tonga-TankGuards` folders into `plugins\`, and add `Tonga-Bots`,
   `Tonga-BotNames`, `Tonga-TankGuards` to `plugins\modlist.txt`.

## Cross-plugin protocol (what the hook exposes)

All payloads are plain Lua tables (strings / numbers / booleans / tables), never functions:

| Event | Direction | Payload | Meaning |
|---|---|---|---|
| `TongaBotsAddon:BotNamesBatch` | plugin → base | `{ names = { name\|false, ... }, at = t }` | 256 slots per batch; the base ignores new batches while ≥64 slots are pending |
| `TongaBotsAddon:TankGuards:State` | plugin → base | `{ wrecked={[id]=true}, driverLocked={[id]=true}, specialPatterns={...}, reserveVehicles=N, reserveArmour=bool, at=t }` | broadcast every `PollSeconds`; the base caches the latest snapshot |
| `TongaBotsAddon:VehicleBailed` | base → plugin | `{ id, type, x, y, z }` | reported on a stuck-vehicle bail-out |

Relies on TONGA's VU-style `Events:Dispatch(name, payload)` / `Events:Subscribe(name, fn)`. If `Events:Dispatch`
fails, the hook catches it with `pcall`, logs `[ADDONS] Events:Dispatch unavailable ...`, and disables the optional
add-ons while vanilla bots keep running.

## Verify, uninstall and troubleshooting

- On the next round check the log for `[ADDONS] Tonga-BotNames connected` and `[ADDONS] Tonga-TankGuards connected`.
- Uninstall: restore `plugins\Tonga-Bots\` from your backup. Keeping the hook with no plugins installed is safe and
  behaves like vanilla.
- When Tonga-Bots updates upstream, reapply these 4 hooks against the new upstream files (or wait for an updated
  overlay here).
- If your base Tonga-Bots is not the vanilla 12-17 snapshot, update it from `Tonga-Bots-main (1).zip` first.
