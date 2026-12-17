# Tonga-TankGuards

[简体中文](README.md) | **English**

Standalone TONGA plugin: **four vehicle guards** (wreck mark after 3 stuck-bail outs, human driver-seat protection
for 60 s, player-only special/summon tanks, vehicle reserve for humans). It never reads or edits Tonga-Bots files;
without it the base mod keeps vanilla behaviour.

> **AI assistance notice**: code implemented with the help of an AI coding assistant; design and testing by the author.

**Requires:** a `Tonga-Bots` plugin with the `Server\Addons.lua` hook layer (`Version 0.1.1-hooks` or newer:
vanilla 12-17 + this repository's `Tonga-Bots-AddonsHook` overlay). Without the hook layer the plugin loads but
has no effect.

---

## Features

1. **Wreck mark after 3 stuck bail-outs**
   - When a bot bails out of a stuck vehicle, the base mod reports `TongaBotsAddon:VehicleBailed` (normal landing
     craft disembark is not a bail).
   - `WreckBails` (default 3) bails for the same hull within `WreckWindowSeconds` (default 600 s) mark it a wreck:
     bots skip it in every candidate pool (claim, ride, board, walk) for the rest of the level.
   - If the hull later moves more than 5 m from the marked position, the mark and bail count are cleared. All reset
     on map/round change.
2. **Human driver-seat protection (60 s default)**
   - The plugin polls `ServerVehicleEntity` every 0.25 s and checks seat 0 (driver seat) for a human
     (`onlineId ~= 0`).
   - After the human leaves the driver seat, bots keep off that wheel for `DriverLockSeconds` (default 60 s):
     walking bots skip the vehicle; an already-riding bot that needs the wheel **waits and retries every 2 s
     instead of bailing out**.
   - Re-entering by a human or the vehicle leaving the world clears the lock.
3. **Player-only special / summon tanks**
   - `SpecialTankPatterns` substrings (case-insensitive, matched on controllable type names) are added on top of
     vanilla's `NO_BOT` list:
     `StugIV, ChurchillGC, ChurchillGunCarrier, Archer, Sturmtiger, GrilleH, Hummel, Bishop, ChurchillCrocodile, Sherman_Calliope`.
   - Bots neither deploy into nor walk-claim these hulls; they stay for players to buy/summon. Add new
     community-map special tank name substrings to the config list as needed.
4. **Vehicle reserve for humans**
   - On foot: when the server has at least `ReserveMinHumans` (default 2) humans and `ReserveVehicles` (default 1)
     > 0, if empty armour hulls (armour type, crew 0, not wreck-marked) number ≤ `ReserveVehicles`, bots do not
     claim empty armour on foot.
   - Tank deploys: with any human on the server, the combined bot tank cap of both teams is
     `max(0, 6 - ReserveVehicles)` (default 5; vanilla is 3 per team = 6). Planes need no setting: vanilla already
     reserves one pilot slot per team for humans.
   - Set `ReserveVehicles = 0` to disable the reserve entirely.

## How it works

- The plugin polls `ServerVehicleEntity` at 4 Hz and maintains the seat lock, wreck marks, bail counts, free
  armour count and human count.
- Every `PollSeconds` (0.25 s default) it broadcasts a state snapshot over the cross-plugin bus:
  `TongaBotsAddon:TankGuards:State` = `{ wrecked, driverLocked, specialPatterns, reserveVehicles, reserveArmour, at }`.
  The base mod caches the snapshot and calls `Addons.*` from its claim/deploy checks.
- The base mod reports each stuck-vehicle bail-out as `TongaBotsAddon:VehicleBailed` = `{ id, type, x, y, z }`.
- All messages are plain data tables; no Tonga-Bots file is modified.

## Install

1. Make sure `plugins\Tonga-Bots` has `Tonga-Bots-AddonsHook` applied (`plugin.json` `Version` is `0.1.1-hooks`,
   `Server\Addons.lua` exists).
2. Copy this folder to `plugins\Tonga-TankGuards\`.
3. Add `Tonga-TankGuards` to `plugins\modlist.txt` (after `Tonga-Bots` keeps the log tidy).
4. Restart the server / reload the map.

Uninstall: remove the `Tonga-TankGuards` line from `modlist.txt` and delete the folder; vanilla behaviour returns
(no wreck marks / seat lock / special-tank exclusion / reserve).

## Settings (`Shared\Config.lua`)

| Setting | Default | Meaning |
|---|---|---|
| `WreckBails` | `3` | stuck bail-outs that confirm a wreck |
| `WreckWindowSeconds` | `600` | bail counting window in seconds; older bails reset the count |
| `DriverLockSeconds` | `60` | seconds bots leave the wheel alone after a human leaves seat 0 |
| `SpecialTankPatterns` | 10 entries | player-only special/summon tank type substrings (case-insensitive) |
| `ReserveVehicles` | `1` | free armour hulls kept for humans / tank allowance reduction (`0` = off) |
| `ReserveMinHumans` | `2` | minimum humans before free armour is reserved on foot (1 human: vanilla AI flow) |
| `PollSeconds` | `0.25` | poll / state broadcast interval in seconds (4 Hz default) |

## Chat commands

```
!tankguards          show current wrecks / active locks / bails / reserve settings / free armour / humans
!tankguards reset    clear all wreck marks and bail counts now (locks are kept)
```

## Logs

- `[TankGuards] loaded: wreck after 3 bail(s)/600 s, driver lock 60 s, reserve=1 (humans>=2), 10 special pattern(s), poll 0.25 s` (startup)
- `[TG-LOCK] human left the driver seat of id=... - bots wait 60 s`
- `[TG-WRECK] id=... (type) marked a wreck after 3 bails in ... s at [x, z] - bots pass it by`
- `[TG-WRECK] cleared: id=... moved X m from its wreck mark`
- `[TG-STATS] wrecks=... cleared=... locks=... (set ...) bails=... reserve=... reserveArmour=... freeArmour=... humans=...` every 60 s
- Base side: `[ADDONS] Tonga-TankGuards connected: ...`

## Notes

- The free-armour count cannot exclude the base mod's private `wedged()` state (stuck for 5 minutes); wreck marks
  themselves are excluded. The practical impact is small.
- Locks, wreck marks and bail counts all reset on `Level:Loaded`, so nothing leaks across maps/rounds.

## Files

```
plugin.json          manifest (Name=Tonga-TankGuards, Version=0.1.0)
Server/init.lua      vehicle polling, seat-lock/wreck/reserve state machine, bus broadcast and commands
Shared/Config.lua    thresholds and special tank list
```
