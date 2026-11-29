# AGENTS.md

## 项目概述

zenix 是一套以 NixOS Flake、Home Manager、Hyprland ≥ 0.55（Lua）和 Noctalia Shell 为基础的极简桌面配置，优先支持纯键盘工作流。Kitty 是主要终端。Noctalia 的窗口规则和 IPC 绑定已纳入仓库，动态面板依赖单独安装并运行的 Shell。[README.md](README.md) · [CONFIG_NOTES.md](CONFIG_NOTES.md)

## 核心架构与文件职责

### Hyprland Lua

四个模块位于 `home/apps/hyprland/`。`home/apps/modules/hyprland.nix` 通过 Home Manager 将它们部署到 `~/.config/hypr/`。

| 文件 | 职责 |
| --- | --- |
| `hyprland.lua` | 会话配置入口，只包含 `require()` 调用，加载 `userprefs`、`binds` 和 `noctalia_rules`。 |
| `binds.lua` | 定义窗口焦点、移动、布局、工作区、应用启动和 Noctalia IPC 快捷键。 |
| `noctalia_rules.lua` | 定义 Noctalia 专属的窗口和图层规则，例如浮动尺寸、动画和模糊。Noctalia 的按键仍写在 `binds.lua`。 |
| `userprefs.lua` | 定义显示器、布局、外观、输入、动画、通用窗口规则、会话环境变量及通用启动回调。 |

### NixOS 与 Home Manager

| 路径 | 职责 |
| --- | --- |
| `flake.nix`、`flake.lock` | 声明并锁定输入，生成 `nixosConfigurations`。 |
| `hosts/index.nix` | 登记主机输出名及其模块入口。 |
| `hosts/<host>/default.nix` | 组装主机模块和系统 profile，配置引导加载器、网络及主机专属服务。 |
| `hosts/<host>/hardware-configuration.nix` | 记录目标机生成的文件系统和硬件配置。 |
| `hosts/<host>/users.nix` | 声明本机账号、权限及 Home Manager 模块的导入。 |
| `profiles/base.nix`、`profiles/desktop.nix`、`profiles/home-manager.nix` | 分别组装系统基线、图形会话和 NixOS 内嵌的 Home Manager。 |
| `modules/system/` | 存放可复用的系统模块。`session/hyprland.nix` 启用系统级 Hyprland。 |
| `home/users/`、`home/profiles/`、`home/apps/` | 分别存放用户入口、可复用的用户配置和应用配置模块。 |
| `packages.nix`、`pkgs/` | 分别维护普通软件包清单和仓库自定义包。 |

系统配置通过各主机的 `default.nix` 和导入模块组织。添加主机时更新 `hosts/index.nix`，部署目标以登记的 Flake 输出名为准。主机状态和部署细节写入 [CONFIG_NOTES.md](CONFIG_NOTES.md)。

## 开发规范

- **使用 Lua API**。严禁新增或生成旧式 `hyprland.conf` 语法。使用当前锁定版本支持的 `hl.bind()`、`hl.config()`、`hl.monitor()`、`hl.window_rule()` 和 `hl.layer_rule()` 等 API。配置改动按上表放入对应模块，入口保留为 `require()` 列表。
- **优先键盘操作**。新增导航和窗口操作优先使用 `SUPER`（`Mod`）搭配 `H/J/K/L` 等易触达按键。先检查现有绑定和 Noctalia 操作的冲突，例如 `SUPER+L` 已用于锁屏。保留现有按键行为，除非任务要求调整。
- **用 Lua 启动命令**。快捷键启动程序使用 `hl.bind(..., hl.dsp.exec_cmd(...))`。会话启动任务使用 `hl.on("hyprland.start", ...)` 配合 `hl.exec_cmd()`，避免配置重载时重复启动进程。
- **按 NixOS 的方式解析路径**。Lua 中优先引用已声明安装、且在图形会话 `PATH` 中可用的命令名。需要绝对路径的配置由 Nix 通过 `lib.getExe` 或 `lib.getExe'` 生成。禁止硬编码 `/usr/bin`、`/usr/local/bin` 或带哈希的 `/nix/store` 路径。检查执行依赖、参数引号和图形会话环境。
- **按职责声明软件包**。普通软件包加到 `packages.nix` 的 `system` 或 `user` 组。系统服务及其运行依赖通过对应 NixOS 模块管理。每个包使用一个安装来源。运行时密钥、代理订阅和状态数据库保存在目标机的本地路径。
- **验证改动**。以实际 Nix 和 Lua 文件为准核对快捷键和模块导入。将新增的配置文件加入 Git 跟踪后再求值。涉及引导或网络时，从目标机本地控制台先运行 `nixos-rebuild test`。Git 提交信息使用英文。

## 常用命令

从仓库根目录运行构建相关命令。将 `HOST` 换成 `hosts/index.nix` 中的主机输出名。

| 命令 | 用途 |
| --- | --- |
| `nix flake show` | 列出 Flake 输出。 |
| `nix eval --raw .#nixosConfigurations.HOST.config.system.build.toplevel.drvPath` | 检查目标系统配置能否求值。 |
| `sudo nixos-rebuild build --flake .#HOST` | 构建系统配置。 |
| `sudo nixos-rebuild test --flake .#HOST` | 临时激活配置，保留原有的默认引导项。 |
| `sudo nixos-rebuild switch --flake .#HOST` | 激活系统和 Home Manager 配置，并更新默认引导项。 |
| `sudo nixos-rebuild switch --rollback` | 回滚到上一代系统配置。 |
| `start-hyprland` | 从本地 TTY 以桌面用户启动 Hyprland。 |
| `hyprctl reload` | 在运行中的 Hyprland 会话内重新加载已部署的 Lua 配置。 |
| `hyprctl configerrors`、`hyprctl rollinglog` | 查看配置错误和 Hyprland 日志。 |
| `hyprctl binds`、`hyprctl monitors all` | 检查生效的快捷键及显示输出。 |
| `journalctl --user -b` | 查看本次启动的用户会话日志。 |
| `sudo journalctl -u honk-core -b -n 50 --no-pager` | 查看 Honk 系统服务的近期日志。 |
