# Tonga-Bots Addons Hook（覆盖补丁，不含完整 Tonga-Bots）

给**原版 Tonga-Bots** 加一层极薄的 `Server/Addons.lua` 钩子，让两个独立插件生效：
`Tonga-BotNames` 与 `Tonga-TankGuards`。

- 基线：原版 `Tonga-Bots` 2026-12-17（`Tonga-Bots-main (1).zip` 快照，72 个 Lua）。
- 不含任何旧 custom 玩法改动（俯冲/神风、坦克弹药脱战、lane 等都不在）。
- 安装后 `plugin.json` 版本显示 `0.1.1-hooks`。

## 文件列表（覆盖到 `plugins\Tonga-Bots\`）

| 路径 | 说明 |
|---|---|
| `Server/Addons.lua` | 新增：跨插件总线桥接（取名字批次 / 坦克保护状态 / 上报弃车） |
| `Server/BotNames.lua` | 覆盖：`Generate()` 末尾接 `Addons.NextBotName()` |
| `Server/Movement/Driving.lua` | 覆盖：选车/抢座/登船候选过滤 + 驾驶位锁等待 + 卡死弃车上报 |
| `Server/TankDeploys.lua` | 覆盖：特殊/召唤坦克名单 + 有真人时坦克上限 `6 - ReserveVehicles` |
| `plugin.json` | 覆盖：`Name = "Tonga-Bots"`、`Version = "0.1.1-hooks"` |

其余原版文件（68 个 Lua）不动。

## 安装

1. 备份你的 `plugins\Tonga-Bots` 文件夹（尤其如果它不是原版 12-17）。
2. 把本压缩包里的 `Server` 文件夹和 `plugin.json` 拖进 `plugins\Tonga-Bots\`，提示同名文件时选择**替换/覆盖**。
   （或把压缩包解压到任意目录，再将 `Server`、`plugin.json` 拖入同一目录。）
3. 确认 `plugins\Tonga-Bots\Server\Addons.lua` 已存在，且 `plugins\Tonga-Bots\plugin.json` 的 `Version` 为
   `0.1.1-hooks`。
4. 两个插件 `Tonga-BotNames`、`Tonga-TankGuards` 放到 `plugins\` 并写入 `modlist.txt`。

## 相对原版改了什么（仅钩子，无玩法改动）

| 文件 | 改动 |
|---|---|
| `Server/Addons.lua`（新增） | 跨插件 `Events` 总线桥接：`NextBotName()` 消费 `TongaBotsAddon:BotNamesBatch` 队列；`IsWreck/IsDriverLocked/IsSpecialTank/ArmourReserved/ReserveVehicles` 读取 `TongaBotsAddon:TankGuards:State` 快照；`VehicleBailed()` 上报 `TongaBotsAddon:VehicleBailed`。无插件时全部返回原版默认（无名字批次 / 不拦截）。 |
| `Server/BotNames.lua` | `Generate()` 末尾 `return Addons.NextBotName() or 英文名`。 |
| `Server/Movement/Driving.lua` | 水上/占座/步行/登船/瘫船候选过滤加 `Addons.IsWreck / IsSpecialTank / ArmourReserved / IsDriverLocked`；卡死弃车处调 `Addons.VehicleBailed`；驾驶座无人抢座处若 `IsDriverLocked` 则等待 2 s 重试、不弃车。 |
| `Server/TankDeploys.lua` | `allowed()` 加 `Addons.IsSpecialTank`（叠加在原版 `NO_BOT` 列表上）；`Wanted/Begin` 的坦克上限改走 `tanksOpenFor`：有真人时两队 bot 坦克合计上限 = `6 - Addons.ReserveVehicles()`（无插件时等于原版 3/队）。 |
| `plugin.json` | `Name = "Tonga-Bots"`、`Version = "0.1.1-hooks"`。 |

## 注意

- 这 3 个覆盖文件是基于 **原版 12-17** 的完整文件，**不要用于其它版本或已被改过的 Tonga-Bots**，否则会覆盖该版本
  的其它改动。若你的 Tonga-Bots 版本较旧，请先从原版 12-17 更新再覆盖本补丁。
- 若 `Tonga-Bots` 以后从上游更新，需要重新套用本补丁。
- 撤回：用安装前的备份恢复 `plugins\Tonga-Bots` 即可。
- 下局日志确认钩子生效：`[ADDONS] Tonga-BotNames connected`、`[ADDONS] Tonga-TankGuards connected`；
  若失败会打印 `[ADDONS] Events:Dispatch unavailable ...`。
