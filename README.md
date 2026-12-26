<p align="center">
  <img src="screenshots/logo.png" width="96" height="96" alt="宝可梦典藏主题集 Logo" />
</p>

<h1 align="center">宝可梦典藏主题集 · Antigravity Theme Lugia</h1>

<p align="center">
  面向 <strong>Google Antigravity</strong> 客户端的商业级宝可梦主题插件 —— 涵盖 <strong>6 组深浅配对 · 12 套中文命名主题</strong>、<br/>
  <strong>《洛奇亚爆诞》全动态欢迎页（洛奇亚 + 三圣鸟）</strong>、<strong>聊天左侧走廊原生飞行洛奇亚</strong>，以及可选的 <strong>macOS 原生悬浮桌宠 HUD</strong>。
</p>

---

## ✨ 亮点预览

### 1. 《洛奇亚爆诞》全动态欢迎页（洛奇亚 + 急冻鸟 · 闪电鸟 · 火焰鸟）

零外部进程、100% 原生 Antigravity `wallpapers.home` 动态 SVG（约 `225–227 KiB`，远低于 `512 KiB` 上限）。四只神兽均在上方安全视野区动态翱翔，避开居中磨砂问候胶囊与侧栏裁剪，底部无缝融入深浅主题背景。

| 深色 · 洛奇亚 · 3D写实 | 浅色 · 洛奇亚 · 3D写实 |
| :---: | :---: |
| ![洛奇亚爆诞 动态欢迎页 深色](screenshots/home-lugia-birds-dark.png) | ![洛奇亚爆诞 动态欢迎页 浅色](screenshots/home-lugia-birds-light.png) |

<p align="center">
  <img src="screenshots/home-lugia-birds-motion.png" width="100%" alt="欢迎页真实时钟多帧飞行与侧栏安全区验收" />
</p>

---

### 2. 聊天界面左侧走廊 · 原生展翼飞翔洛奇亚（零鼠标干扰）

将 4 层骨骼 2D 洛奇亚（远翼 / 机身 / 闭眼贴片 / 近翼）内嵌进 `wallpapers.chat` 动态 SVG（仅 `51.9 KiB`），在左侧滚动圆点与 `chatColumn` 银翼轨道之间的空白走廊里持续 **60fps 真实扑扇双翼 + 自然眨眼 + S 形巡航翱翔**。因为本质是客户端原生底层壁纸图层，**绝不拦截鼠标点击、滚动或选字**，窄分栏下通过 `@media` 自动缩放/淡出避让正文。

| 深色 · 聊天页左侧原生飞行 | 浅色 · 聊天页左侧原生飞行 |
| :---: | :---: |
| ![聊天页原生飞行洛奇亚 深色](screenshots/chat-lugia-embedded-dark.png) | ![聊天页原生飞行洛奇亚 浅色](screenshots/chat-lugia-embedded-light.png) |

<p align="center">
  <img src="screenshots/chat-lugia-motion.png" width="100%" alt="聊天左侧走廊飞行多帧与窄分栏适配" />
</p>

---

### 3. 全系列 6 组（12 套）深浅配对主题画廊

| 主题名称（Dark / Light 同名配对） | 风格定位 | 特色元素 | 主题文件 |
| :--- | :--- | :--- | :--- |
| **洛奇亚 · 3D写实** | IMAX 深海银翼 / 平流层银白 | 动态三圣鸟+洛奇亚欢迎页、左侧走廊飞行洛奇亚、3D 镀铬银翼轨道 | `themes/pokemon-lugia-3d-{dark,light}.json` |
| **洛奇亚 · 绘卷** | 漩涡列岛手绘水彩 / 银海天穹 | 动态三圣鸟+洛奇亚欢迎页、左侧走廊飞行洛奇亚、银色之羽轨道 | `themes/pokemon-lugia-{dark,light}.json` |
| **甲贺忍蛙 · 3D写实** | 雨夜黑曜石 / 晨雾花岗岩 | 写实 PBR 挂水珠皮肤与四叶水手里剑、3D 水晶手里剑浮雕轨道 | `themes/pokemon-greninja-3d-{dark,light}.json` |
| **甲贺忍蛙 · 绘卷** | 月夜水影 / 晨雾忍道 | 官方设定手绘插画、四叶水手里剑动态旋转角徽轨道 | `themes/pokemon-greninja-{dark,light}.json` |
| **烈空坐 · 3D写实** | 臭氧平流层极光 / 高空云海 | 翡翠龙鳞 + 鎏金圆环 + 绯红龙角、翡翠金环龙徽浮雕轨道 | `themes/pokemon-rayquaza-3d-{dark,light}.json` |
| **宝可梦 · 典藏绘卷** | 常磐星夜黑金 / 华蓝晨光瓷白 | 皮卡丘 & 月亮伊布 / 伊布美术馆插画、经典精灵球星盘轨道 | `themes/pokemon-atelier-{dark,light}.json` |

| 甲贺忍蛙 · 3D写实（深） | 甲贺忍蛙 · 3D写实（浅） |
| :---: | :---: |
| ![甲贺忍蛙 3D 深色](screenshots/home-greninja-3d-dark.png) | ![甲贺忍蛙 3D 浅色](screenshots/home-greninja-3d-light.png) |

| 烈空坐 · 3D写实（深） | 烈空坐 · 3D写实（浅） |
| :---: | :---: |
| ![烈空坐 3D 深色](screenshots/home-rayquaza-3d-dark.png) | ![烈空坐 3D 浅色](screenshots/home-rayquaza-3d-light.png) |

| 宝可梦 · 典藏绘卷（深） | 宝可梦 · 典藏绘卷（浅） |
| :---: | :---: |
| ![宝可梦典藏绘卷 深色](screenshots/home-atelier-dark.png) | ![宝可梦典藏绘卷 浅色](screenshots/home-atelier-light.png) |

---

### 4. 可选扩展：macOS 原生透明悬浮桌宠（`pet/LugiaPet.app`）

仓库同时附带一套可选的 macOS 原生 SwiftUI + AppKit 无边框悬浮桌宠 HUD（支持 **洛奇亚 ↔ 甲贺忍蛙** 一键切宠、60fps 骨骼扇翼/围巾飘动、自然眨眼、AGY 窗口内自由巡航及 `hooks.json` 状态联动）。

> **说明**：如果你只需要零干扰的内置主题动态洛奇亚，无需启动 `LugiaPet.app`；想体验桌面悬浮互动时再手动启动即可。

<p align="center">
  <img src="screenshots/dual-pet-v2-showcase.png" width="100%" alt="可选 macOS 悬浮双宠 HUD 预览" />
</p>

---

## 📦 快速安装

将仓库克隆到 Antigravity 的全局插件目录：

```bash
git clone https://github.com/Willian-Wu/antigravity-theme-lugia.git ~/.gemini/config/plugins/pokemon-atelier
```

启用主题：
1. 打开 Antigravity 客户端，进入 **Customizations / Plugins** 中的 **宝可梦典藏主题集**（或在对话中点击 `customization://pokemon-atelier`）。
2. 在 **Themes** 卡片中点击任意一套中文主题旁的 **Apply**（推荐 **`洛奇亚 · 3D写实`** 或 **`洛奇亚 · 绘卷`**）。
3. 也可随时在 **Settings > Appearance > Preset** 中自由切换全部 12 套预设或切回 `Default`，并在 **Dark / Light** 与 **Strong Contrast** 模式间对照体验。

### 可选：构建 / 启停 macOS 悬浮桌宠

```bash
cd ~/.gemini/config/plugins/pokemon-atelier/pet
./build.sh            # 本地 arm64 编译并 ad-hoc 签名
./start-lugia-pet.sh  # 启动悬浮桌宠（仅在 Antigravity 前台显示，默认关闭气泡文字）
./stop-lugia-pet.sh   # 优雅退出
./switch-pet.sh       # 命令行一键切换 洛奇亚 / 甲贺忍蛙
```

---

## 🧪 Antigravity 主题能力覆盖清单

- [x] **JSONC 注释与深浅色同名配对**（`label` + `mode: "dark" | "light"`）
- [x] **完整 18 个色彩 Token**：5 个不透明核心 `seeds` + 13 个扩展 `seeds`（含半透明 `homeGlow` / `border*` / `cardBorder*` 与 **Strong Contrast** `*Strong` 覆盖色）
- [x] **完整 18 个 Prism 语法高亮 Token**：全部主题正文、主按钮、语义色及 18 项代码高亮色均通过 **WCAG 2.1 AA（≥ 4.82:1）** 精确对比度校验
- [x] **三层壁纸槽位全开**：`wallpapers.home`（动态 SVG / 1920×1080 WebP）+ `wallpapers.chat`（原生动态飞行洛奇亚 SVG / 低频景深 WebP）+ `wallpapers.chatColumn`（无根 `viewBox` 百分比锚定、宽窄分栏零畸变动态 SVG 轨道）
- [x] **安全与无障碍合规**：全部 SVG `<= 512 KiB`、合法 UTF-8 XML、零 `<script>`、零 DTD、零外链，完整适配 `@media (prefers-reduced-motion: reduce)`

---

## 📁 目录结构

```text
pokemon-atelier/
├── plugin.json               # 插件清单（displayName: 宝可梦典藏主题集）
├── hooks.json                # Antigravity 生命周期钩子（供可选悬浮桌宠联动）
├── hooks/
│   └── lugia-pet-hook.mjs    # 轻量钩子脚本
├── themes/                   # 6 组配对 · 12 套中文命名 JSONC 主题
├── assets/                   # logo.svg、动态首页/聊天/轨道 SVG、1920×1080 WebP 壁纸
├── screenshots/              # 预览截图（全部为无隐私合成展示图）
└── pet/                      # 可选 macOS 原生悬浮桌宠（源码、脚本、精灵与骨骼）
```
