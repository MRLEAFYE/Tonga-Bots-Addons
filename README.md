# Tonga-Bots-Addons

**简体中文** | [English](README.en.md)

《战地 V》(Battlefield V) TONGA 服务器的 **原版 Tonga-Bots 附加功能包**：
在**不被大面积魔改**的原版 Tonga-Bots（基线：2026-12-17 快照）上，加一层极薄的钩子补丁，再挂上两个彼此独立的插件。

- 本仓库**不包含**完整的 Tonga-Bots，也**不包含**早期 `Tonga-Bots-custom` 的玩法改动（飞机俯冲/神风、坦克弹药脱战、lane 权重等）。
- 已包含：**钩子覆盖补丁** + **Tonga-BotNames**（三档名字池）+ **Tonga-TankGuards**（载具保护四项）。
- 两个插件通过 TONGA 的跨插件 `Events` 总线与基础 mod 通信；不装任何插件时，基础 mod 就是原版行为。

> **AI 辅助声明**：本项目的代码由 AI 编程助手辅助实现，设计与测试由作者负责。

---

## 仓库目录

| 路径 | 说明 | 安装到 |
|---|---|---|
| `Tonga-Bots-AddonsHook/` | 给**原版 Tonga-Bots 12-17** 加钩子的覆盖补丁（4 个代码文件 + `plugin.json` + 说明） | 覆盖进 `plugins\Tonga-Bots\` |
| `Tonga-BotNames/` | 独立插件：三档 bot 名字池 | `plugins\Tonga-BotNames\` |
| `Tonga-TankGuards/` | 独立插件：废车/驾驶位锁/特殊坦克/预留车辆 | `plugins\Tonga-TankGuards\` |
| `dist/` | 上述三个目录对应的打包 zip，方便直接下载分发 | — |

`dist/` 内文件：

- `dist/Tonga-Bots-AddonsHook-0.1.1-hooks.zip`
- `dist/Tonga-BotNames.zip`
- `dist/Tonga-TankGuards.zip`

---

## 运行要求

- 原版 **Tonga-Bots 2026-12-17 快照**（`Tonga-Bots-main (1).zip`，72 个 Lua）。
- 原版本体必须已经套用 `Tonga-Bots-AddonsHook`（本仓库内）。套用后 `plugins\Tonga-Bots\plugin.json` 的
  `Version` 为 `0.1.1-hooks`，并存在 `Server\Addons.lua`。
- 没有套用钩子层时：两个插件仍会加载，但**不会生效**（原版 Tonga-Bots 不消费也不广播扩展事件）。

> ⚠️ 钩子补丁里的 `BotNames.lua`、`Movement/Driving.lua`、`TankDeploys.lua` 是基于 **原版 12-17** 的完整文件。
> 如果 Tonga-Bots 是更旧版本或已被其它人改过，请先备份并升级到原版 12-17 再套用；不要把它套到其它定制分支上。

---

## 安装步骤

1. 备份 `plugins\Tonga-Bots\`（整个文件夹）。
2. 确认它是原版 12-17 快照。
3. 把 `Tonga-Bots-AddonsHook\Server\` 和 `Tonga-Bots-AddonsHook\plugin.json` 拖进 `plugins\Tonga-Bots\`，
   提示同名文件时选择**替换/覆盖**。
   - 完成标志：`plugins\Tonga-Bots\Server\Addons.lua` 存在，`plugin.json` 版本是 `0.1.1-hooks`。
4. 把 `Tonga-BotNames\`、`Tonga-TankGuards\` 两个文件夹放进 `plugins\`。
5. 编辑 `plugins\modlist.txt`，加入：
   ```
   Tonga-Bots
   Tonga-BotNames
   Tonga-TankGuards
   ```
   （顺序：基础在前后皆可；插件写在 `Tonga-Bots` 之后日志顺序更整齐。每行一个文件夹名。）
6. 重启服务器 / 进入地图加载。

### 快速自检

生效时日志会出现（TONGA 日志在 `%APPDATA%\TONGA\logs\` 或服务器日志）：

```
[BotNames] loaded: clean=229 names, nsfw=103 names | weights english=0 clean=1 nsfw=0 | maxBytes=off
[TankGuards] loaded: wreck after 3 bail(s)/600 s, driver lock 60 s, reserve=1 (humans>=2), 10 special pattern(s), poll 0.25 s
[ADDONS] Tonga-BotNames connected: queued 256 name slot(s)
[ADDONS] Tonga-TankGuards connected: 0 wreck(s), 0 driver lock(s), 10 special pattern(s), reserve=1, reserved=false
```

- 若看到 `[ADDONS] Events:Dispatch unavailable ...`，说明该 TONGA 版本的跨插件事件总线不可用，两个附加功能会失效，但原版基础 mod 仍正常运行；请把日志反馈。
- 若完全没有 `[ADDONS] ... connected`，检查基础 mod 是否套了钩子补丁（`Server\Addons.lua`、`plugin.json` 版本）以及插件是否在 `modlist.txt` 里。

---

## 钩子补丁：Tonga-Bots-AddonsHook

只改 4 处，**不包含任何玩法改动**；其余 68 个原版 Lua 一字未动（总 72 原版 + 1 新增 = 73 Lua）。

| 文件 | 改动 |
|---|---|
| `Server/Addons.lua`（新增） | 跨插件总线桥接：名字批次队列 `NextBotName()`；坦克保护状态读取 `IsWreck / IsDriverLocked / IsSpecialTank / ArmourReserved / ReserveVehicles`；弃车上报 `VehicleBailed()`。无插件时返回安全默认值。 |
| `Server/BotNames.lua` | 原版 WW2 生成器保持不变，`Generate()` 末尾接 `Addons.NextBotName() or 英文名`。 |
| `Server/Movement/Driving.lua` | 选车/占座/登船/步行/瘫船候选过滤加入保护判断；卡死弃车时上报 `VehicleBailed`；驾驶座无人时若处于真人离开锁定期，则等待重试而不是弃车。 |
| `Server/TankDeploys.lua` | 原版 `NO_BOT` 名单之上叠加插件 `SpecialTankPatterns`；有真人时两队 bot 坦克合计上限改为 `6 - ReserveVehicles`。 |
| `plugin.json` | `Name` 固定为 `Tonga-Bots`，`Version` 改为 `0.1.1-hooks`。 |

### 卸载 / 回滚

用安装前备份的 `plugins\Tonga-Bots` 覆盖回去即可。插件文件夹和 `modlist.txt` 里对应行可一并删除；
仅删插件而不回滚钩子也安全（钩子无插件时等同原版行为）。

---

## 插件 1：Tonga-BotNames（三档名字池）

### 功能

每个新创建的 bot 按权重抽一档名字：

| 档位 | 来源 | 默认权重 |
|---|---|---|
| `english` | 原版 Tonga-Bots 自带 WW2 英文名生成器 | `0`（关闭） |
| `clean` | `data\bot_names_clean.txt`（当前 229 条，中文整活向） | `1` |
| `nsfw` | `data\bot_names_nsfw.txt`（当前 103 条，中文 NSFW） | `0`（默认关闭） |

- 名单一行一个，可自由编辑；解析会跳过空行、表头说明、`12. name` 编号和重复项。
- 如果抽到的档位名单为空 / 名字都超过字节上限，会自动尝试另一份名单；都不行则回退原版 WW2 名字（该槽位记为 `false`）。
- 权重全为 0 时等同全部用原版英文名。

### 工作机制（简述）

- 插件启动后、每 5 秒向跨插件总线广播一批 256 个名字槽位：`TongaBotsAddon:BotNamesBatch`。
- 基础 mod 收到后放入队列（积压少于 64 时才接新批次），每建一个 bot 弹出一个；`false` 槽位 = 该 bot 用原版生成器。
- 插件不读取也不修改任何 Tonga-Bots 文件。

### 配置：`Tonga-BotNames\Shared\Config.lua`

| 设置 | 默认 | 说明 |
|---|---|---|
| `BotNameWeightEnglish` | `0` | 原版 WW2 英文名字的权重（0 = 关闭） |
| `BotNameWeightClean` | `1` | `data\bot_names_clean.txt` 权重 |
| `BotNameWeightNsfw` | `0` | `data\bot_names_nsfw.txt` 权重（默认关闭，请继续保持关闭——调大后举报邮件会比你击杀数涨得还快，后果自负） |
| `BotNameMaxBytes` | `0` | 单名最大字节数，0 = 不限；注意基础 mod 会再加 `NamePrefix`（默认 `"[BOT] "` 6 字节），`CreatePlayer` 实测 36 字节上限 |

### 聊天命令

```
!botnames                              查看当前权重 / 名单数量 / 已抽取计数 / 已广播批次数
!botnames set <english|clean|nsfw> 2   运行中修改权重（仅内存，下一批 5 秒内生效；重启丢失，持久化请改 Config.lua）
```

> 修改权重后，**已经在基础 mod 队列里的 256 个名字仍会先被消费**，新一批到齐后才会完全按新权重出名字。

### 日志

- `[BotNames] loaded: ...`（启动时：名单条数、权重、字节上限）
- `[ADDONS] Tonga-BotNames connected: queued N name slot(s)`（基础 mod 收到第一批）
- 名单读取失败 / 两份名单都为空时会有 `[BotNames]` warning。

---

## 插件 2：Tonga-TankGuards（载具保护四项）

### 功能

1. **卡死弃车 3 次判废车**
   - 基础 mod 在 bot 因卡死弃车时上报 `TongaBotsAddon:VehicleBailed`（正常的登陆艇靠岸下船不算）。
   - 同一载具在 `WreckWindowSeconds`（默认 600 秒）内被弃 `WreckBails`（默认 3）次 → 标记为废车，本局 bot 在所有选车/占座/登船/步行池中跳过它。
   - 如果该载具之后移动了超过 5 m（从标记点算），标记自动解除且弃车计数清零。
2. **真人驾驶位保护（60 秒）**
   - 插件以 4 Hz 遍历 `ServerVehicleEntity`，监视 0 号座位（驾驶位）是否有真人（`onlineId ~= 0`）。
   - 真人下车后 `DriverLockSeconds`（默认 60 秒）内：步行 bot 不上这辆车，已坐在车上的 bot 需要接管驾驶位时**等待 2 秒重试、不弃车**。
   - 真人重新坐上驾驶位或车辆离开世界时锁解除。
3. **特殊 / 召唤坦克玩家专用**
   - `SpecialTankPatterns` 里的子串（不区分大小写，匹配可操作载具类型名）：
     `StugIV, ChurchillGC, ChurchillGunCarrier, Archer, Sturmtiger, GrilleH, Hummel, Bishop, ChurchillCrocodile, Sherman_Calliope`。
   - 在**原版自身 `NO_BOT` 名单之上**额外过滤：bot 既不会部署进这些车，也不会步行去抢；留给玩家购买/召唤。
   - 社区地图的新特殊坦克可直接在 `Config.lua` 的列表里加名字。
4. **真人车辆预留**
   - 步行/抢车：当服务器真人 ≥ `ReserveMinHumans`（默认 2）且 `ReserveVehicles`（默认 1）> 0 时，若场上空闲装甲车（装甲类型含 tank / armoredcar，乘员 0 且未被判废车）数量 ≤ `ReserveVehicles`，bot 不抢空装甲车。
   - 坦克部署：当服务器有任意真人时，两队 bot 坦克合计上限 = `max(0, 6 - ReserveVehicles)`（默认 5，原版是每队 3 共 6）。飞机不需要此设置：原版本身会为真人保留每队 1 个飞行员位。
   - 设为 `ReserveVehicles = 0` 可完全关闭预留功能。

### 配置：`Tonga-TankGuards\Shared\Config.lua`

| 设置 | 默认 | 说明 |
|---|---|---|
| `WreckBails` | `3` | 多少次卡死弃车确认一辆废车 |
| `WreckWindowSeconds` | `600` | 弃车计数窗口（秒），超过窗口重新计数 |
| `DriverLockSeconds` | `60` | 真人离开驾驶位后 bot 不碰方向盘的时长（秒） |
| `SpecialTankPatterns` | 10 项 | 玩家专用特殊/召唤坦克的可操作类型子串列表（大小写不敏感） |
| `ReserveVehicles` | `1` | 为真人预留的空闲装甲车数量 / 坦克部署扣除的上限（0 = 关闭） |
| `ReserveMinHumans` | `2` | 步行抢车预留所需的最少真人数（1 个真人时沿用原版 AI 流程） |
| `PollSeconds` | `0.25` | 轮询 ServerVehicleEntity 与广播状态的间隔（秒），默认 4 Hz |

### 聊天命令

```
!tankguards          查看当前废车数 / 有效座位锁 / 累计弃车 / 预留设置 / 空闲装甲车数 / 真人数
!tankguards reset    立即清空所有废车标记与弃车计数（不动座位锁）
```

### 日志

- `[TankGuards] loaded: wreck after 3 bail(s)/600 s, driver lock 60 s, reserve=1 (humans>=2), 10 special pattern(s), poll 0.25 s`
- `[TG-LOCK] human left the driver seat of id=... - bots wait 60 s`
- `[TG-WRECK] id=... (type) marked a wreck after 3 bails in ... s at [x, z] - bots pass it by`
- `[TG-WRECK] cleared: id=... moved X m from its wreck mark`
- `[TG-STATS] wrecks=... cleared=... locks=... (set ...) bails=... reserve=... reserveArmour=... freeArmour=... humans=...`（每 60 秒）
- 基础 mod 侧：`[ADDONS] Tonga-TankGuards connected: ...`

### 注意

- 空闲装甲车统计**无法排除**基础 mod 内部私有的 `wedged()`（卡住 5 分钟过期）状态；废车标记本身是排除的。实际影响很小。
- 座位锁与废车标记都按 `Level:Loaded` 重置；换图/换局不残留。
- 插件只监听/调用跨插件事件，不读写 Tonga-Bots 的文件。

---

## 跨插件通信协议（供二次开发）

基础 mod 与插件之间所有数据都是**纯 Lua 表**（只含字符串/数字/布尔/表），不传函数：

| 事件名 | 方向 | 载荷 | 说明 |
|---|---|---|---|
| `TongaBotsAddon:BotNamesBatch` | 插件 → 基础 | `{ names = { name\|false, ... }, at = t }` | 每 5 秒一批 256 槽；基础积压 ≥64 时丢弃新批 |
| `TongaBotsAddon:TankGuards:State` | 插件 → 基础 | `{ wrecked={[id]=true}, driverLocked={[id]=true}, specialPatterns={...}, reserveVehicles=N, reserveArmour=bool, at=t }` | 每 `PollSeconds` 广播一次，基础缓存最新快照 |
| `TongaBotsAddon:VehicleBailed` | 基础 → 插件 | `{ id, type, x, y, z }` | 卡死弃车时上报 |

- 依赖 TONGA 的 VU 风格 `Events:Dispatch(name, payload)` 与 `Events:Subscribe(name, fn)`。
- 任何一方出错都只影响附加功能：基础 mod 有 `pcall` 保护并打印 `[ADDONS] Events:Dispatch unavailable ...`；插件侧也有 `pcall` 限频告警。

---

## 开发 / 调试

- 修改插件后，复制对应文件夹到 `plugins\`（保留其他两个），重启服务器/换图。
- 调试日志关键行可直接 `Select-String` / `grep`：`[BotNames]`、`[TankGuards]`、`[TG-`、`[ADDONS]`。
## 许可证

- **原创部分**（两个插件、`Server/Addons.lua` 桥接、文档、`dist/` 打包）采用 [MIT](LICENSE)：可自由使用、修改、再分发，需保留版权与许可声明。
- **上游衍生文件**（`Tonga-Bots-AddonsHook/` 里的 `BotNames.lua`、`Movement/Driving.lua`、`TankDeploys.lua` 是基于原版 Tonga-Bots 12-17 的完整文件修改版）**不受 MIT 覆盖**，按 MARNE / TONGA 上游条款使用。完整边界与上游链接见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
- 本仓库为非官方社区作品，不含游戏资产，与 EA / DICE / MARNE / TONGA 无关联、无背书。
- 每个 zip 都自带 `LICENSE` 与 `THIRD_PARTY_NOTICES.md`；`dist/*.zip` 与对应文件夹内容一致（可直接发给朋友解压使用）。

---

## 鸣谢

- 感谢原作者辛苦做出 Tonga-Bots 这个 mod——没有它，就没有这一切。
- 感谢各位网友贡献的神人 ID，让每局战斗都充满欢声笑语。
- 感谢被我打死过这么多次的 BOT——你们倒下的身影，是本插件所有改进的动力。
- 感谢陪我 slave coding 这么多天的 AI——需求改了又改，你一句怨言都没有。
