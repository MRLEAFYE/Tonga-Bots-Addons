# Tonga-Bots-AddonsHook（覆盖补丁，不含完整 Tonga-Bots）

**简体中文** | [English](README.en.md)

给**原版 Tonga-Bots（2026-12-17 快照）** 加一层极薄的 `Server\Addons.lua` 钩子，使本仓库两个独立插件
`Tonga-BotNames` 与 `Tonga-TankGuards` 生效。

> **AI 辅助声明**：代码由 AI 编程助手辅助实现，设计与测试由作者负责。

- 基线：原版 `Tonga-Bots` 2026-12-17（`Tonga-Bots-main (1).zip` 快照，72 个 Lua）。
- 只改 4 个文件 + `plugin.json`，**不包含任何玩法改动**（没有俯冲/神风、坦克弹药脱战、lane 等）。
- 其余 68 个原版 Lua 一字未动（72 原版 + 新增 `Addons.lua` = 73 Lua）。
- 安装后 `plugin.json` 为 `Name = "Tonga-Bots"`、`Version = "0.1.1-hooks"`。

> ⚠️ 包内 3 个被覆盖的 Lua 是**基于原版 12-17 的完整文件**。不要套到旧版本或其它已被改动的 Tonga-Bots 分支上，
> 否则会把这些文件里的其它差异一并覆盖掉。请先备份 `plugins\Tonga-Bots\`，并确认基础版本是原版 12-17。

---

## 文件列表（覆盖到 `plugins\Tonga-Bots\`）

| 路径 | 类型 | 改动说明 |
|---|---|---|
| `Server/Addons.lua` | 新增 | 跨插件总线桥接：名字批次队列 `NextBotName()`；坦克保护状态读取 `IsWreck / IsDriverLocked / IsSpecialTank / ArmourReserved / ReserveVehicles`；卡死弃车上报 `VehicleBailed()`。无插件时返回安全默认值。 |
| `Server/BotNames.lua` | 覆盖 | 原版 WW2 生成器保持不变，`Generate()` 末尾改为 `return Addons.NextBotName() or english`。 |
| `Server/Movement/Driving.lua` | 覆盖 | 选车/占座/登船/步行/瘫船候选过滤接入保护判断；卡死弃车处调 `Addons.VehicleBailed`；驾驶座无人抢座处若 `IsDriverLocked` 则等待 2 秒重试、不弃车。 |
| `Server/TankDeploys.lua` | 覆盖 | `allowed()` 在原版 `NO_BOT` 列表上叠加 `Addons.IsSpecialTank`；`Wanted/Begin` 的坦克上限改走 `tanksOpenFor`：有真人时两队 bot 坦克合计上限 = `6 - Addons.ReserveVehicles()`（无插件时等于原版 3/队）。 |
| `plugin.json` | 覆盖 | `Name = "Tonga-Bots"`、`Version = "0.1.1-hooks"`。 |

（本说明文档 `README.md` 是额外文件，不参与运行。）

## 安装

1. 备份整个 `plugins\Tonga-Bots\`。
2. 把本目录的 `Server` 文件夹和 `plugin.json` 拖进 `plugins\Tonga-Bots\`，Windows 提示同名文件时选择**替换/覆盖**。
   - 或者：把本目录内容直接解压覆盖到 `plugins\Tonga-Bots\`。
3. 确认 `plugins\Tonga-Bots\Server\Addons.lua` 存在。
4. 确认 `plugins\Tonga-Bots\plugin.json`：

   ```json
   {
       "Name": "Tonga-Bots",
       "Version": "0.1.1-hooks",
       "ServerFiles": ["Server/init.lua"],
       "ClientFiles": []
   }
   ```
5. 把 `Tonga-BotNames`、`Tonga-TankGuards` 两个文件夹放进 `plugins\`，并把 `Tonga-Bots`、`Tonga-BotNames`、
   `Tonga-TankGuards` 写入 `plugins\modlist.txt`。

## 跨插件协议（钩子暴露的东西）

所有载荷均为纯 Lua 表（字符串/数字/布尔/表），不传函数：

| 事件 | 方向 | 载荷 | 说明 |
|---|---|---|---|
| `TongaBotsAddon:BotNamesBatch` | 插件 → 基础 | `{ names = { name\|false, ... }, at = t }` | 256 槽一批；基础积压 ≥64 槽时不接新批 |
| `TongaBotsAddon:TankGuards:State` | 插件 → 基础 | `{ wrecked={[id]=true}, driverLocked={[id]=true}, specialPatterns={...}, reserveVehicles=N, reserveArmour=bool, at=t }` | 插件每 `PollSeconds` 广播一次，基础缓存最新快照 |
| `TongaBotsAddon:VehicleBailed` | 基础 → 插件 | `{ id, type, x, y, z }` | 卡死弃车时上报 |

依赖 TONGA 的 VU 风格 `Events:Dispatch(name, payload)` / `Events:Subscribe(name, fn)`。`Events:Dispatch` 出错时钩子
会用 `pcall` 捕获并打印 `[ADDONS] Events:Dispatch unavailable ...`，然后停用附加功能，基础 bot 继续正常运行。

## 验证、卸载与排错

- 下局日志确认：`[ADDONS] Tonga-BotNames connected`、`[ADDONS] Tonga-TankGuards connected`。
- 卸载：用安装前的备份恢复 `plugins\Tonga-Bots\`。只保留钩子而不装插件也安全（等同原版行为）。
- Tonga-Bots 以后从上游更新时，需要基于新的上游文件重新套用这 4 处钩子（或等本仓库更新覆盖包）。
- 若你的基础 Tonga-Bots 不是原版 12-17：请先从 `Tonga-Bots-main (1).zip` 更新，再套用本补丁。
