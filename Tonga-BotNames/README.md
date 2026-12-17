# Tonga-BotNames

Three-tier bot name pools (original WW2 names / Chinese clean / Chinese NSFW lists) as a standalone TONGA plugin.

**Requires:** a `Tonga-Bots` plugin that includes the thin `Server\Addons.lua` hook layer (`Version 0.1.1-hooks` or newer: vanilla upstream Tonga-Bots 12-17 + a few `Addons.*` hook calls; no other custom gameplay modifications). Without that base hook layer this plugin stays loaded but has no effect.

## What it does

Each new bot picks a name tier by weight:

| Tier | Source |
|---|---|
| english | the base mod's original WW2 generator (`0` = off; those slots are sent as `false`) |
| clean | `data\bot_names_clean.txt` (one name per line, edit freely) |
| nsfw | `data\bot_names_nsfw.txt` (one name per line, edit freely) |

The base mod consumes names from this plugin over TONGA's cross-plugin Events bus: on load and every 5 s this plugin
broadcasts `TongaBotsAddon:BotNamesBatch` = `{ names = { name | false, ... }, at = t }` (256 slots). The base queues
the batch (`< 64` pending triggers a top-up) and pops one entry per bot it creates; `false` means "use the base's
WW2 name for this bot" (the english tier or a list with no usable name). If both lists are empty or every name exceeds
`BotNameMaxBytes`, the base's WW2 name is used.

## Install

1. Copy the `Tonga-BotNames` folder into Battlefield V's `plugins` folder next to `Tonga-Bots`.
2. Add `Tonga-BotNames` to `plugins\modlist.txt` (order does not matter; putting it after `Tonga-Bots` keeps
   logs tidy).

## Settings (`Shared\Config.lua`)

| Setting | Default | Meaning |
|---|---|---|
| `BotNameWeightEnglish` | `0` | weight of the base mod's WW2 names (`0` = off) |
| `BotNameWeightClean` | `1` | weight of `data\bot_names_clean.txt` |
| `BotNameWeightNsfw` | `1` | weight of `data\bot_names_nsfw.txt` |
| `BotNameMaxBytes` | `0` | longest name in bytes, `0` = no limit; note the base mod adds `NamePrefix` (`"[BOT] "` = 6 bytes) before `CreatePlayer` (36 bytes verified max) |

Weights can also be changed live in chat (not saved to disk - edit `Config.lua` to persist):

```
!botnames
!botnames set clean 2
!botnames set english 0
```

Log lines: `[BotNames] loaded: clean=229 names, nsfw=103 names | weights ...` at start; `[BotNames]` replies in chat.
The base mod logs `[ADDONS] Tonga-BotNames connected: queued N name slot(s)` once the first batch is accepted (and
`[ADDONS] Events:Dispatch unavailable ...` if the bridge cannot be established). Note: changing weights in chat makes
the next 5 s batch use them, but names already queued in the base are consumed first.
