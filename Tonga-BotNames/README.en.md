# Tonga-BotNames

[简体中文](README.md) | **English**

Standalone TONGA plugin: **three-tier bot name pools** (original WW2 English / Chinese clean / Chinese NSFW).

> **AI assistance notice**: code implemented with the help of an AI coding assistant; design and testing by the author.
It can be installed and removed independently and never reads or edits Tonga-Bots files; without it the base mod
keeps its original name generator.

**Requires:** a `Tonga-Bots` plugin with the `Server\Addons.lua` hook layer (`Version 0.1.1-hooks` or newer:
vanilla 12-17 + this repository's `Tonga-Bots-AddonsHook` overlay). Without the hook layer the plugin loads but
has no effect.

---

## Features

Each newly created bot picks a tier by weight:

| Tier | Source | Default weight |
|---|---|---|
| `english` | the base mod's built-in WW2 name generator | `0` (off) |
| `clean` | `data\bot_names_clean.txt` (currently 229 Chinese playful names) | `1` |
| `nsfw` | `data\bot_names_nsfw.txt` (currently 103 Chinese NSFW names) | `0` (off by default) |

- One name per line, freely editable. When reading, blank lines, headers (`===`, `游戏 Bot`, `整理`, `说明`),
  `12. name` numbering and duplicates are skipped.
- If the rolled tier has no usable name (empty list or every name exceeds `BotNameMaxBytes`), the other list is
  tried next; if that also fails, the base mod's English generator is used (that slot is sent as `false`).
- All three weights 0 (or no usable names in the enabled tiers) is equivalent to always using the vanilla English
  generator.

## How it works

- On load and every 5 seconds the plugin broadcasts a batch of 256 name slots over TONGA's cross-plugin `Events`
  bus: `TongaBotsAddon:BotNamesBatch` = `{ names = { name | false, ... }, at = t }`.
- The base mod queues the batch (it accepts a new batch only when fewer than 64 slots are pending) and pops one
  slot per bot it creates.
- A `false` slot makes that bot use the base mod's original English generator.
- The plugin never modifies Tonga-Bots files; all messages are plain data tables.

## Install

1. Make sure `plugins\Tonga-Bots` has `Tonga-Bots-AddonsHook` applied (`plugin.json` `Version` is `0.1.1-hooks`,
   `Server\Addons.lua` exists).
2. Copy this folder to `plugins\Tonga-BotNames\`.
3. Add `Tonga-BotNames` to `plugins\modlist.txt` (after `Tonga-Bots` keeps the log tidy).
4. Restart the server / reload the map.

Uninstall: remove the `Tonga-BotNames` line from `modlist.txt` and delete the folder; vanilla English names return.

## Settings (`Shared\Config.lua`)

| Setting | Default | Meaning |
|---|---|---|
| `BotNameWeightEnglish` | `0` | weight of the base mod's WW2 English names (`0` = off) |
| `BotNameWeightClean` | `1` | weight of `data\bot_names_clean.txt` |
| `BotNameWeightNsfw` | `0` | ⚠️ weight of `data\bot_names_nsfw.txt` (off by default, **please keep it that way**): turn this up and "adult" joke names will flood the server chat, and the admin's report inbox will flood right back. Think twice before enabling — you'll have some explaining to do. You have been warned. |
| `BotNameMaxBytes` | `0` | max bytes per name, `0` = no limit. The base mod prepends `NamePrefix` (`"[BOT] "` = 6 bytes by default); `CreatePlayer` accepts up to 36 bytes total (measured), so keeping names ≤ 30 bytes is safe with the default prefix |

## Chat commands

```
!botnames                              show weights, list sizes, picked counters, batches sent
!botnames set <english|clean|nsfw> 2   change a weight at runtime (memory only; applies to batches within 5 s; edit Config.lua to persist)
```

> After changing a weight, up to 256 names already queued in the base mod are consumed first before the new
> weights fully apply.

## Logs

- `[BotNames] loaded: clean=229 names, nsfw=103 names | weights english=0 clean=1 nsfw=0 | maxBytes=off` (startup)
- `[ADDONS] Tonga-BotNames connected: queued 256 name slot(s)` (base mod received its first batch)
- `[BotNames]` warnings when a list cannot be read or both lists are empty.

## Files

```
plugin.json          manifest (Name=Tonga-BotNames, Version=0.1.0)
Server/init.lua      list loading, weighted name picking, 5 s batch broadcast, !botnames command
Shared/Config.lua    weights and byte cap
data/bot_names_clean.txt
data/bot_names_nsfw.txt
```
