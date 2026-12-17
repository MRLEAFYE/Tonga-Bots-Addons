# 第三方声明 / Third-Party Notices

**简体中文** | [English](#english)

本仓库混合了「本仓库原创内容」与「基于上游 Tonga-Bots 的修改文件」。根目录 `LICENSE`（MIT）**只覆盖原创部分**；
下游衍生文件的权利仍归各自权利人，按其上游条款使用。

---

## 1. MIT 覆盖范围（本仓库原创）

以下目录/文件为本仓库原创，适用根目录 MIT 许可证：

- `Tonga-BotNames/`（插件全部代码、配置、名单、文档）
- `Tonga-TankGuards/`（插件全部代码、配置、文档）
- `Tonga-Bots-AddonsHook/Server/Addons.lua`（跨插件桥接，新建文件）
- `Tonga-Bots-AddonsHook/README.md`、`README.en.md`、`plugin.json` 中为本项目所做的说明与版本改动
- 仓库说明文档与 `dist/` 打包脚本产物

## 2. 上游衍生文件（不适用 MIT）

`Tonga-Bots-AddonsHook/` 中以下 3 个文件是**基于上游 Tonga-Bots 2026-12-17 快照完整文件的修改版**
（本仓库只加入极薄的扩展钩子，其余内容来自上游）：

| 文件 | 上游来源 |
|---|---|
| `Server/BotNames.lua` | Tonga-Bots 原版同名文件 |
| `Server/Movement/Driving.lua` | Tonga-Bots 原版同名文件 |
| `Server/TankDeploys.lua` | Tonga-Bots 原版同名文件 |

- 上游项目：Tonga-Bots（用于 Battlefield V 的 TONGA 服务器 bot 插件）
- 上游归属与条款：MARNE / TONGA 项目。上游仓库声明「除非另有说明，所有内容遵循 MARNE & TONGA 各自 wiki 中规定的授权条款」：
  - <https://github.com/silkker/marne>（MARNE/TONGA 托管仓库，含 License 段落）
  - <https://marne.io/terms>（网站与社区服务使用条款）
  - <https://marne.io/wiki>（项目 wiki）
- 本次使用的上游快照（`Tonga-Bots-main (1).zip`，2026-12-17）**未附带独立 LICENSE 文件**；因此这些衍生文件在此按上游条款提供，**本仓库的 MIT 不对其授予任何权利**。
- 使用这些文件时，请自行确认并遵守上游当前的授权条款；如需再分发修改版，建议直接向上游权利人确认。

## 3. 商标与游戏资产

Battlefield、Battlefield V 及相关标识归 Electronic Arts / DICE 所有；MARNE、TONGA 归各自权利人所有。
本仓库为社区非官方作品，**未**包含任何游戏资产，也未获得上述权利人的背书或授权。

## 4. 内容与隐私

- `Tonga-BotNames/data/` 的名字池为社区整活文本，可自由编辑；`nsfw` 档默认关闭（`BotNameWeightNsfw = 0`）。
- 仓库内不含个人身份信息、联系方式、本地绝对路径、令牌或凭据。提交作者使用 GitHub 的 `users.noreply` 隐私邮箱。

---

<a id="english"></a>

## English

This repository mixes original work with files modified from upstream Tonga-Bots.
The root `LICENSE` (MIT) covers **only the original parts**; derived files remain under their upstream terms.

### 1. Covered by MIT (original work)

- `Tonga-BotNames/` (all plugin code, config, name lists, docs)
- `Tonga-TankGuards/` (all plugin code, config, docs)
- `Tonga-Bots-AddonsHook/Server/Addons.lua` (new cross-plugin bridge file)
- Documentation written for this project and the `dist/` packaging

### 2. Upstream-derived files (NOT covered by MIT)

The following 3 files in `Tonga-Bots-AddonsHook/` are **modified full-file copies of the vanilla Tonga-Bots
2026-12-17 snapshot**; only thin extension hooks were added by this project:

| File | Upstream source |
|---|---|
| `Server/BotNames.lua` | vanilla Tonga-Bots file of the same name |
| `Server/Movement/Driving.lua` | vanilla Tonga-Bots file of the same name |
| `Server/TankDeploys.lua` | vanilla Tonga-Bots file of the same name |

Upstream project: Tonga-Bots, a bot plugin for Battlefield V TONGA servers. Ownership and terms follow the
MARNE / TONGA projects, which state that content is subject to their licensing terms in the respective wikis
(<https://github.com/silkker/marne>, <https://marne.io/terms>, <https://marne.io/wiki>). The upstream snapshot used
here (`Tonga-Bots-main (1).zip`, 2026-12-17) shipped **without a separate LICENSE file**, so these derived files are
provided under the upstream terms and are **not** granted any rights by this repository's MIT license. Please verify
and comply with the current upstream terms before redistributing modified copies.

### 3. Trademarks and game assets

Battlefield and Battlefield V are trademarks of Electronic Arts / DICE. MARNE and TONGA belong to their respective
owners. This is an unofficial community project; it contains no game assets and is not endorsed by those owners.

### 4. Content and privacy

- `Tonga-BotNames/data/` name lists are community joke text and freely editable; the `nsfw` tier is off by default
  (`BotNameWeightNsfw = 0`).
- No personal identity information, contact details, local absolute paths, tokens or credentials are included.
  Commit authors use GitHub's `users.noreply` privacy email.
