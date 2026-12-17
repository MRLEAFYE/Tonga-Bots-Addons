# Tonga-TankGuards

Vehicle protection guards (wreck marks after 3 bails, human driver-seat lock, player-only special/summon tanks, vehicle reserve for humans) as a standalone TONGA plugin.

**Requires:** a `Tonga-Bots` plugin that includes the thin `Server\Addons.lua` hook layer (`Version 0.1.1-hooks` or newer: vanilla upstream Tonga-Bots 12-17 + a few `Addons.*` hook calls; no other custom gameplay modifications). Without that base hook layer this plugin stays loaded but has no effect.

## What it does

1. **Wreck mark after 3 bails** - when a bot bails out of a stuck ground vehicle, the base mod reports it over the
   cross-plugin Events bus (`TongaBotsAddon:VehicleBailed`). Three bails within `WreckWindowSeconds` (10 min) mark
   that hull a wreck: bots skip it in every claim pool for the rest of the level, unless it moves more than 5 m from
   where it was marked (then the mark and bail count reset).
2. **Human driver-seat protection** - when a real player leaves the driver seat (seat 0) of a vehicle, bots keep off
   that wheel for `DriverLockSeconds` (60 s): walking bots skip it, an already-riding bot waits instead of bailing.
3. **Player-only special/summon tanks** - controllable type names matching `SpecialTankPatterns` (rocket tanks,
   flame tanks, fixed-gun carriers, ...) are neither deployed into by bots nor claimed on foot: they stay for
   players to buy/summon and press.
4. **Vehicle reserve for humans** - with at least `ReserveMinHumans` (2) humans on the server, bots leave
   `ReserveVehicles` (1) usable free armour vehicles standing on foot. With any human on the server, the vanilla tank
   allowance (3 per team = 6 total) is shared so both teams' bot tanks stay below `6 - ReserveVehicles`; planes are
   already reserved per team by vanilla (one pilot slot kept when a human is on that team).

## How it talks to the base mod

Through TONGA's cross-plugin Events bus, plus a thin hook layer inside vanilla Tonga-Bots (`Server\Addons.lua` +
a few `Addons.*` calls in `BotNames.lua`, `Driving.lua`, `TankDeploys.lua`; vanilla gameplay logic is otherwise untouched):

- this plugin polls `ServerVehicleEntity` 4x a second and broadcasts
  `TongaBotsAddon:TankGuards:State` = `{ wrecked, driverLocked, specialPatterns, reserveVehicles, reserveArmour, at }`;
  the base caches that snapshot and consults it in its claim/deploy checks;
- the base reports each stuck-vehicle bail as `TongaBotsAddon:VehicleBailed` = `{ id, type, x, y, z }`.

## Install

1. Copy the `Tonga-TankGuards` folder into Battlefield V's `plugins` folder next to `Tonga-Bots`.
2. Add `Tonga-TankGuards` to `plugins\modlist.txt` (after `Tonga-Bots` keeps log order tidy).

## Settings (`Shared\Config.lua`)

| Setting | Default | Meaning |
|---|---|---|
| `WreckBails` | `3` | bails counted while stuck that confirm a wreck |
| `WreckWindowSeconds` | `600` | s the bails must all fall within to count together |
| `DriverLockSeconds` | `60` | s after a human leaves seat 0 that bots leave the wheel alone |
| `SpecialTankPatterns` | (10 patterns) | player-only special/summon tank type substrings, any case |
| `ReserveVehicles` | `1` | usable free armour vehicles left open (`0` = off) |
| `ReserveMinHumans` | `2` | humans needed before free armour is reserved (1 human: vanilla AI flow) |
| `PollSeconds` | `0.25` | vehicle poll / state broadcast interval |

## Chat / logs

```
!tankguards          show current wrecks, locks, bails, reserve state, free armour, humans
!tankguards reset    clear all wreck marks and bail counts now
```

Log lines: `[TankGuards] loaded: ...` at start; `[TG-LOCK] human left the driver seat ...`; `[TG-WRECK] id=... marked a
wreck ...` / `[TG-WRECK] cleared ...`; `[TG-STATS] ...` every 60 s. The base mod logs `[ADDONS] Tonga-TankGuards
connected: ...` once the first snapshot arrives (and `[ADDONS] Events:Dispatch unavailable ...` if the bridge cannot
be established).
