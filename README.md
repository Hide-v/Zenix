# zenix

zenix 是一套基于 NixOS 和 Hyprland 的极简桌面环境配置。

## 系统架构

| 组件 | 用途 |
| --- | --- |
| NixOS | 通过 Flake 管理系统、主机和服务，通过 `flake.lock` 固定依赖版本。 |
| Home Manager | 随 NixOS 重建应用用户软件和配置。 |
| Hyprland ≥ 0.55 | 使用 Lua 配置的 Wayland 合成器，提供滚动平铺布局。 |
| Noctalia Shell | 通过窗口规则和 IPC 快捷键接入动态状态栏、启动器和控制中心。 |
| Kitty | 键盘工作流中的默认终端。 |

## 项目结构

```text
zenix/
├── flake.nix             # Flake 入口
├── flake.lock            # 依赖版本锁
├── packages.nix          # 系统和用户软件清单
├── hosts/
│   └── index.nix         # 主机入口登记表
├── profiles/             # 基础系统、桌面和 Home Manager 组合
├── modules/system/       # 可复用的 NixOS 模块
├── home/
│   ├── apps/             # 应用配置及 Hyprland Lua 模块
│   ├── profiles/         # 共享用户配置
│   └── users/            # 用户配置入口
├── pkgs/                 # 自定义软件包
└── CONFIG_NOTES.md       # 主机状态、部署记录和详细配置笔记
```

## 特性亮点

- **纯键盘工作流**。`Super+Enter` 打开 Kitty，`Super+方向键` 切换窗口焦点，`Super+数字键` 切换工作区。
- **模块化 Lua**。Hyprland 的主入口分别加载快捷键、桌面偏好和 Noctalia 规则。[Lua 配置](home/apps/hyprland/)
- **Noctalia 动态面板**。运行 Noctalia Shell 后，可通过 `Ctrl+Enter` 打开应用启动器、`Super+S` 切换控制中心、`Super+V` 打开剪贴板面板。

## 快速开始

在已启用 Flakes 的 NixOS 上，将 `REPOSITORY_URL` 替换为仓库的 Git 地址或本地路径。

```bash
git clone REPOSITORY_URL zenix
cd zenix
nix flake show
```

将下文的 `HOST` 替换为 `nixosConfigurations` 下的目标主机名。首次部署前，在 `hosts/HOST/` 放入目标机生成的 `hardware-configuration.nix`，并核对引导加载器、网络和用户配置。将新建的配置文件加入 Git 跟踪，再从本地控制台检查并应用配置。[主机登记表](hosts/index.nix) · [配置笔记](CONFIG_NOTES.md)

```bash
sudo nixos-rebuild dry-build --flake .#HOST
sudo nixos-rebuild switch --flake .#HOST
```

应用后，以普通用户登录本地 TTY，运行 `start-hyprland` 进入桌面。

## 更新 Flake

运行 `nix flake update` 更新全部输入，或用 `nix flake update INPUT` 仅更新指定输入。检查 `flake.lock` 的差异后，重新构建并应用。

```bash
nix flake update
git diff -- flake.lock
sudo nixos-rebuild switch --flake .#HOST
```

## 配置说明

| 路径 | 用途 |
| --- | --- |
| `hosts/HOST/default.nix` | 组合系统模块，并设置引导加载器、网络和主机服务。 |
| `hosts/HOST/hardware-configuration.nix` | 使用目标机生成的硬件配置，包含文件系统挂载和内核模块。 |
| `hosts/HOST/users.nix` | 定义本机账号、权限和 Home Manager 配置的引用。 |
| `home/users/` | 组织用户级应用、Shell 和编辑器配置。 |
| `packages.nix` | 按系统与用户分组维护普通软件包。 |

### 添加主机或用户

- **主机**。在 `hosts/` 新建主机目录和 `default.nix`，导入硬件与所需模块，再在 `hosts/index.nix` 登记主机名。
- **用户**。在 `home/users/` 新建用户模块，在目标主机的 `users.nix` 声明 NixOS 账号，并通过 `home-manager.users.<用户名>.imports` 导入模块。

## 常用命令

| 命令 | 用途 |
| --- | --- |
| `nix flake lock` | 为新增的 Flake 输入生成锁定记录。 |
| `sudo nixos-rebuild dry-build --flake .#HOST` | 预览需要构建或下载的内容。 |
| `sudo nixos-rebuild build --flake .#HOST` | 构建系统配置，结果位于 `result`。 |
| `sudo nixos-rebuild test --flake .#HOST` | 临时激活配置，保留原有的默认引导项。 |
| `sudo nixos-rebuild switch --flake .#HOST` | 激活配置并设为默认引导项。 |
| `sudo nixos-rebuild switch --rollback` | 回滚到上一代配置。 |

## 故障排除

- **找不到主机输出**。用 `nix flake show` 核对名称，并检查新增的 Nix 文件是否已加入 Git 跟踪。
- **配置求值失败**。在重建命令末尾加 `--show-trace` 查看出错选项和模块来源。
- **首次部署或桌面启动异常**。查看硬件、网络和服务排查记录。[配置笔记](CONFIG_NOTES.md)

## 参考资料

- [NixOS 手册](https://nixos.org/manual/nixos/stable/)
- [Home Manager 手册](https://nix-community.github.io/home-manager/)
- [Nix Flakes 参考](https://nix.dev/manual/nix/latest/command-ref/new-cli/nix3-flake.html)
