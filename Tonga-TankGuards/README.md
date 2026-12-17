# Tonga-TankGuards

**简体中文** | [English](README.en.md)

TONGA 独立插件：**载具保护四项**（卡死弃车 3 次判废车、真人驾驶位 60 秒保护、特殊/召唤坦克玩家专用、
真人车辆预留）。不读写任何 Tonga-Bots 文件；不装它时基础 mod 保持原版行为。

> **AI 辅助声明**：代码由 AI 编程助手辅助实现，设计与测试由作者负责。

**依赖：** 带 `Server\Addons.lua` 钩子层的 `Tonga-Bots`（`Version 0.1.1-hooks` 及以上：原版 12-17 + 本仓库
`Tonga-Bots-AddonsHook` 覆盖补丁）。没有钩子层时插件会加载但不会生效。

---

## 功能

1. **卡死弃车 3 次判废车**
   - bot 因卡住而弃车时，基础 mod 发 `TongaBotsAddon:VehicleBailed`（正常登陆艇靠岸下船不算）。
   - 同一载具在 `WreckWindowSeconds`（默认 600 秒）内被弃 `WreckBails`（默认 3）次 → 标记为废车；本局 bot 在
     选车、占座、登船、步行拿车等所有候选池里都跳过它。
   - 载具之后从标记点移动超过 5 m，废车标记解除且弃车计数清零。换图 / 换局全部重置。
2. **真人驾驶位保护（默认 60 秒）**
   - 插件每 0.25 秒遍历 `ServerVehicleEntity`，检查 0 号座（驾驶位）是否有真人（`onlineId ~= 0`）。
   - 真人离开驾驶位后 `DriverLockSeconds`（默认 60 秒）内：步行 bot 跳过这辆车；已在车上的 bot 需要接管驾驶座时
     **等待并每 2 秒重试，不弃车**。
   - 真人重新坐回驾驶位或车辆离开世界时锁解除。
3. **特殊 / 召唤坦克玩家专用**
   - `SpecialTankPatterns` 子串（不区分大小写，匹配可操作载具类型名）叠加在原版 `NO_BOT` 名单之上：
     `StugIV, ChurchillGC, ChurchillGunCarrier, Archer, Sturmtiger, GrilleH, Hummel, Bishop, ChurchillCrocodile, Sherman_Calliope`。
   - bot 既不部署进这些车，也不步行去抢；留给玩家购买/召唤。社区地图的新特殊坦克可直接把类型名子串加进配置列表。
4. **真人车辆预留**
   - 步行/抢车：服务器真人不少于 `ReserveMinHumans`（默认 2）且 `ReserveVehicles`（默认 1）> 0 时，
     若空闲装甲车（装甲类型，乘员 0，未被判废车）数量 ≤ `ReserveVehicles`，bot 不抢空装甲车。
   - 坦克部署：服务器只要有真人，两队 bot 坦克合计上限 = `max(0, 6 - ReserveVehicles)`（默认 5；原版是每队 3 共 6）。
     飞机不需要该设置：原版本身为每队保留 1 个飞行员位给真人。
   - 把 `ReserveVehicles` 设为 `0` 可完全关闭预留。

## 工作原理

- 插件 4 Hz 轮询 `ServerVehicleEntity`，维护座位锁、废车标记、弃车计数、空闲装甲车与真人数量。
- 每 `PollSeconds`（默认 0.25 秒）向跨插件总线广播状态快照
  `TongaBotsAddon:TankGuards:State` = `{ wrecked, driverLocked, specialPatterns, reserveVehicles, reserveArmour, at }`；
  基础 mod 缓存快照并在选车/部署检查中调用 `Addons.*`。
- 基础 mod 在卡死弃车处上报 `TongaBotsAddon:VehicleBailed` = `{ id, type, x, y, z }`。
- 所有通信只传纯数据表，不修改 Tonga-Bots 文件。

## 安装

1. 确保 `plugins\Tonga-Bots` 已安装 `Tonga-Bots-AddonsHook`（`plugin.json` 的 `Version` 为 `0.1.1-hooks`，存在 `Server\Addons.lua`）。
2. 把本文件夹复制到 `plugins\Tonga-TankGuards\`。
3. 在 `plugins\modlist.txt` 中加入 `Tonga-TankGuards`（放在 `Tonga-Bots` 之后日志更整洁）。
4. 重启服务器 / 换图。

卸载：从 `modlist.txt` 删掉 `Tonga-TankGuards` 并删除文件夹，即回到原版行为（无废车/座位锁/特殊坦克过滤/预留）。

## 设置（`Shared\Config.lua`）

| 设置 | 默认 | 说明 |
|---|---|---|
| `WreckBails` | `3` | 确认废车所需的卡死弃车次数 |
| `WreckWindowSeconds` | `600` | 弃车计数窗口（秒），超过窗口重新计数 |
| `DriverLockSeconds` | `60` | 真人离开驾驶位后 bot 不碰方向盘的时长（秒） |
| `SpecialTankPatterns` | 10 项 | 玩家专用特殊/召唤坦克的可操作类型子串列表（不区分大小写） |
| `ReserveVehicles` | `1` | 留给真人的空闲装甲车数量 / 坦克部署上限扣除值（`0` = 关闭） |
| `ReserveMinHumans` | `2` | 步行抢车预留所需的最少真人数（1 个真人时沿用原版 AI 流程） |
| `PollSeconds` | `0.25` | 轮询与状态广播间隔（秒），默认 4 Hz |

## 聊天命令

```
!tankguards          查看当前废车数 / 生效中的座位锁 / 累计弃车 / 预留设置 / 空闲装甲车 / 真人数
!tankguards reset    立即清空所有废车标记与弃车计数（不动座位锁）
```

## 日志

- `[TankGuards] loaded: wreck after 3 bail(s)/600 s, driver lock 60 s, reserve=1 (humans>=2), 10 special pattern(s), poll 0.25 s`（启动）
- `[TG-LOCK] human left the driver seat of id=... - bots wait 60 s`
- `[TG-WRECK] id=... (type) marked a wreck after 3 bails in ... s at [x, z] - bots pass it by`
- `[TG-WRECK] cleared: id=... moved X m from its wreck mark`
- `[TG-STATS] wrecks=... cleared=... locks=... (set ...) bails=... reserve=... reserveArmour=... freeArmour=... humans=...`（每 60 秒）
- 基础 mod 侧：`[ADDONS] Tonga-TankGuards connected: ...`

## 注意

- 空闲装甲车统计无法排除基础 mod 私有的 `wedged()`（卡住 5 分钟过期）状态；废车标记本身会排除。实际影响很小。
- 座位锁、废车标记、弃车计数都在 `Level:Loaded` 重置，不跨局残留。

## 文件

```
plugin.json          插件清单（Name=Tonga-TankGuards, Version=0.1.0）
Server/init.lua      载具轮询、座位锁/废车/预留状态机、跨插件广播与命令
Shared/Config.lua    阈值与特殊坦克列表
```
