# Tonga-Bots-Addons

《战地 V》TONGA 服务器的 **原版 Tonga-Bots 附加功能包**：两个独立插件 + 一层极薄的钩子覆盖补丁。
不包含完整的 Tonga-Bots，也不包含任何旧 custom 玩法改动。

## 目录

| 文件夹 | 作用 | 安装位置 |
|---|---|---|
| `Tonga-Bots-AddonsHook/` | 给**原版 Tonga-Bots 12-17** 加钩子的覆盖补丁（4 个代码文件 + `plugin.json`） | 覆盖进 `plugins\Tonga-Bots\` |
| `Tonga-BotNames/` | 独立插件：三档 bot 名字池（WW2 英文 / 中文 clean / 中文 NSFW） | 复制到 `plugins\Tonga-BotNames\` |
| `Tonga-TankGuards/` | 独立插件：3 次弃车判废车、人类驾驶位 60 s 锁、特殊/召唤坦克玩家专用、人类在场预留车辆 | 复制到 `plugins\Tonga-TankGuards\` |

## 安装

1. 确保 `plugins\Tonga-Bots` 是 **原版 12-17**（`Tonga-Bots-main (1).zip` 快照）；先备份它。
2. 把 `Tonga-Bots-AddonsHook\Server` 和 `Tonga-Bots-AddonsHook\plugin.json` 拖进 `plugins\Tonga-Bots\`，覆盖同名文件。
   完成后 `plugins\Tonga-Bots\plugin.json` 的 `Version` 应为 `0.1.1-hooks`，且存在 `Server\Addons.lua`。
3. 把 `Tonga-BotNames`、`Tonga-TankGuards` 两个文件夹放到 `plugins\`。
4. `plugins\modlist.txt`：
   ```
   Tonga-Bots
   Tonga-BotNames
   Tonga-TankGuards
   ```
5. 重启服务器/进图。

## 功能与设置

### Tonga-BotNames
- 每建一个新 bot 按权重抽一档：`BotNameWeightEnglish`（默认 0，用原版 WW2 名）、`BotNameWeightClean`（1）、`BotNameWeightNsfw`（1）。
- 名单：`Tonga-BotNames\data\bot_names_clean.txt`、`bot_names_nsfw.txt`（一行一个，可自行编辑）。
- `BotNameMaxBytes` 限制单名最大字节数（0 = 不限）。
- 聊天：`!botnames` 查看；`!botnames set <english|clean|nsfw> <权重>` 立即生效（未写盘，永久修改请改 `Shared\Config.lua`）。

### Tonga-TankGuards
- 3 次卡死弃车（10 分钟内）判废车，本局 bot 不再去抢；车移动 > 5 m 自动解除。
- 真人离开驾驶位（0 号座）后 60 s 内 bot 不去碰方向盘、乘客不弃车。
- `SpecialTankPatterns` 匹配的召唤/特殊坦克只留给玩家。
- 真人 ≥2 人时，步行 bot 不抢空着的装甲车（保留 `ReserveVehicles` 辆）；有真人时两队 bot 坦克合计上限 `6 - ReserveVehicles`（默认 5）。飞机由原版每队保留 1 个飞行员位。
- 聊天：`!tankguards` 查看状态；`!tankguards reset` 清废车标记。

### Tonga-Bots-AddonsHook
- 只改原版 4 处：新增 `Server\Addons.lua`，`Server\BotNames.lua`、`Server\Movement\Driving.lua`、`Server\TankDeploys.lua` 接入 `Addons.*` 钩子。
- 基于 **原版 12-17** 的完整覆盖文件；Tonga-Bots 以后更新需重新套用。
- 不需要任何附加功能时，用备份恢复 `plugins\Tonga-Bots` 即可卸载。

## 验证

开一局后看 TONGA 日志：
- `[BotNames] loaded: clean=229 names, nsfw=103 names | weights english=0 ...`
- `[TankGuards] loaded: wreck after 3 bail(s)/600 s, driver lock 60 s, ...`
- `[ADDONS] Tonga-BotNames connected: queued ...`
- `[ADDONS] Tonga-TankGuards connected: ...`

若出现 `[ADDONS] Events:Dispatch unavailable ...`，说明插件间事件总线在该版本不可用，两个附加插件的功能不会生效（基础 Tonga-Bots 仍正常运行）。

## 压缩包

`dist/` 内附三个已打包 zip（也可直接使用上面的文件夹内容）：

- `dist/Tonga-Bots-AddonsHook-0.1.1-hooks.zip`
- `dist/Tonga-BotNames.zip`
- `dist/Tonga-TankGuards.zip`
