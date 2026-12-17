# Tonga-BotNames

**简体中文** | [English](README.en.md)

TONGA 独立插件：为 bot 提供**三档名字池**（原版 WW2 英文 / 中文 clean / 中文 NSFW）。

> **AI 辅助声明**：代码由 AI 编程助手辅助实现，设计与测试由作者负责。
可独立安装/卸载，不读写任何 Tonga-Bots 文件；不装它时基础 mod 保持原版名字生成器。

**依赖：** 带 `Server\Addons.lua` 钩子层的 `Tonga-Bots`（`Version 0.1.1-hooks` 及以上：原版 12-17 + 本仓库
`Tonga-Bots-AddonsHook` 覆盖补丁）。没有钩子层时插件会加载但不会生效。

---

## 功能

每个新创建的 bot 按权重抽取一个档位：

| 档位 | 来源 | 默认权重 |
|---|---|---|
| `english` | 基础 mod 自带的 WW2 英文名字生成器 | `0`（关闭） |
| `clean` | `data\bot_names_clean.txt`（当前 229 条中文整活向名字） | `1` |
| `nsfw` | `data\bot_names_nsfw.txt`（当前 103 条中文 NSFW 名字） | `0`（默认关闭） |

- 名单一行一个名字，可自由编辑；读取时跳过空行、表头（`===` / `游戏 Bot` / `整理` / `说明`）、`12. name` 编号和重复项。
- 抽到的档位没有可用名字（名单为空或全部超过 `BotNameMaxBytes`）时，自动尝试另一份名单；仍没有则回退基础 mod 的英文名（该槽位记为 `false`）。
- 三个权重全为 0 或勾选档位名单都不可用时，等价于全部使用原版英文名。

## 工作原理

- 插件启动时及之后每 5 秒通过 TONGA 跨插件 `Events` 总线广播一批 256 个槽位：
  `TongaBotsAddon:BotNamesBatch` = `{ names = { name | false, ... }, at = t }`。
- 基础 mod 收到后放入队列（积压少于 64 个槽位时才接受新一批），每创建一个 bot 弹出一个槽位。
- 槽位为 `false` 时该 bot 使用基础 mod 的原版英文生成器。
- 插件不修改任何 Tonga-Bots 文件；所有通信只传纯数据表。

## 安装

1. 确保 `plugins\Tonga-Bots` 已安装 `Tonga-Bots-AddonsHook`（`plugin.json` 的 `Version` 为 `0.1.1-hooks`，存在 `Server\Addons.lua`）。
2. 把本文件夹复制到 `plugins\Tonga-BotNames\`。
3. 在 `plugins\modlist.txt` 中加入 `Tonga-BotNames`（放在 `Tonga-Bots` 之后日志更整洁）。
4. 重启服务器 / 换图。

卸载：从 `modlist.txt` 删掉 `Tonga-BotNames` 并删除文件夹，即回到原版英文命名。

## 设置（`Shared\Config.lua`）

| 设置 | 默认 | 说明 |
|---|---|---|
| `BotNameWeightEnglish` | `0` | 原版 WW2 英文名权重（`0` = 关闭） |
| `BotNameWeightClean` | `1` | `data\bot_names_clean.txt` 权重 |
| `BotNameWeightNsfw` | `0` | ⚠️ `data\bot_names_nsfw.txt` 权重（默认关闭，**强烈建议继续保持关闭**）：调大后「成人向」整活名字会刷进全服公屏，管理员的举报邮件马上到。开之前先想好怎么跟服主解释；后果自负，概不负责。 |
| `BotNameMaxBytes` | `0` | 单个名字最大字节数，`0` = 不限。基础 mod 会再拼 `NamePrefix`（默认 `"[BOT] "` 6 字节），`CreatePlayer` 实测最长 36 字节，故默认前缀下名字本体建议不超过 30 字节 |

## 聊天命令

```
!botnames                              查看权重、两份名单条数、已抽取计数、已广播批次
!botnames set <english|clean|nsfw> 2   运行中改权重（仅内存；下一批 5 秒内生效，重启丢失；持久化请改 Config.lua）
```

> 改权重后，基础 mod 队列里已有的最多 256 个名字会先被消费完，新权重才会完全生效。

## 日志

- `[BotNames] loaded: clean=229 names, nsfw=103 names | weights english=0 clean=1 nsfw=0 | maxBytes=off`（启动）
- `[ADDONS] Tonga-BotNames connected: queued 256 name slot(s)`（基础 mod 收到第一批）
- 名单读取失败或两份名单都为空时打印 `[BotNames]` warning。

## 文件

```
plugin.json          插件清单（Name=Tonga-BotNames, Version=0.1.0）
Server/init.lua      名单读取、按权重抽名字、每 5 秒广播批次、!botnames 命令
Shared/Config.lua    权重与字节上限
data/bot_names_clean.txt
data/bot_names_nsfw.txt
```
