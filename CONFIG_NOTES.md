# zenix

zenix 是一套多主机 NixOS 配置，通过 Home Manager 管理用户环境。`flake.nix` 使用 NixOS `nixos-26.11` 和 Home Manager `release-26.11`，两者共用同一份 nixpkgs。已登记 `laptop`（默认 `x86_64-linux`）和它的用户 `sweet`，`desktop` 留待后续启用。

## 目录与文件

```text
zenix/
├── README.md
├── flake.nix                         # flake 输入和主机输出的入口
├── flake.lock                        # 固定 NixOS 和 Home Manager 输入版本
├── packages.nix                      # 普通应用的统一安装清单
├── hosts/                            # 主机专属配置
│   ├── index.nix                      # 登记主机名和对应入口
│   ├── laptop/
│   │   ├── default.nix                # 组装这台机器的硬件、系统 profile 和账号
│   │   ├── hardware-configuration.nix # 预留给目标机器的硬件配置
│   │   └── users.nix                  # 本机账号、权限和 Home Manager 绑定
│   └── desktop/                      # 预留主机，启用时再登记
├── profiles/                         # 系统侧的复用组合
│   ├── base.nix                       # 系统基线，选用系统包和缓存策略
│   ├── desktop.nix                    # 图形桌面组合，选用 Hyprland 系统模块
│   └── home-manager.nix               # Home Manager 与 NixOS 的集成
├── modules/                          # 可复用的 NixOS 模块
│   └── system/
│       ├── apps/                     # 系统应用与守护进程的配置，按需建立文件（luciole、astronvim 依赖）
│       ├── network/
│       │   └── proxy.nix              # 按主机选用的系统或 Nix daemon 代理
│       ├── nix/
│       │   └── binary-cache.nix       # 国内二进制缓存和签名信任策略
│       └── session/
│           └── hyprland.nix           # 安装 Hyprland 并注册系统图形会话
└── home/                             # Home Manager 侧的用户配置
    ├── apps/
    │   ├── fish/                     # Fish 启动脚本和补全
    │   ├── hyprland/                 # 入口、快捷键、Noctalia、用户偏好四个 Lua 模块
    │   ├── kitty/                    # Kitty 配置、主题和脚本
    │   ├── noctalia/                 # Noctalia 配置和壁纸切换脚本
    │   └── modules/                  # 用户应用的 Home Manager 模块（astronvim、fish、kitty、hyprland…）
    ├── profiles/
    │   └── common.nix                # 通用用户环境，选用用户包清单
    └── users/
        └── sweet.nix                 # sweet 的跨主机用户入口
```

## 应用怎么安装、怎么配置

所有普通软件包集中列在根目录的 `packages.nix`。同一个文件可包含 `system`、`user` 等分组，主机和用户各自选择需要的组。将来有多个用户时，也可以在这里增加 `developer` 等组，让不同的用户入口各自选用。

| 要做的事 | 写到哪里 |
| --- | --- |
| 全机安装普通 CLI，例如 `ripgrep` | 加入 `packages.nix` 的 `system` 组。系统基线将该组接到 `environment.systemPackages`。 |
| 给某个用户安装应用，例如 `btop` | 加入 `packages.nix` 的用户组。对应的 Home Manager 入口或 profile 将所选组接到 `home.packages`。 |
| 为已安装的用户应用管理配置 | 在 `home/apps/modules/<应用>.nix` 写配置，由用户入口或 profile 显式引用。应用只需要默认设置时，只维护清单即可。 |
| 启用系统服务，例如 Docker | 在 `modules/system/apps/<应用>.nix` 设置对应的 NixOS 服务选项，由主机或系统 profile 引用。服务模块负责其运行所需的软件包。 |

安装清单和应用配置分别引用。移除应用时，如果它还有单独的配置模块，也要移除相应引用。NixOS 和 Home Manager 的某些 `programs.*.enable` 选项会同时启用配置和安装软件包。使用这些选项时，为该包选定一个安装来源。如果对应模块支持关闭安装，可以让 `packages.nix` 负责包、模块负责配置。否则由模块安装，清单中省略该包。

NUR 通过 `flake.nix` 的 `nur` input 引入，并以 overlay 形式加入 `pkgs`。需要使用 NUR 中的包时，引用 `pkgs.nur.repos.<用户名>.<包名>`；先用 `nix eval .#nixosConfigurations.laptop.pkgs.nur.repos --apply 'x: builtins.attrNames x'` 查看可用仓库。

`elyoffice` 要求 Rust 1.98 或以上。`nixpkgs` 26.11 自带的 rustc 是 1.99.1，已经满足要求；`packages.nix` 仍通过 `rust-overlay` 的 `stable.latest` 为它覆盖 `rustPlatform`，并把同一套 `rust-bin` 工具链加入 `languages.rust` 供终端使用，当前版本 1.100.1，包含 `rust-src`、`clippy` 和 `rustfmt`。`rust-analyzer` 仍由 nixpkgs 单独提供。这样覆盖的好处是终端里的 `cargo`/`rustc` 与构建 `elyoffice` 时用的是同一套工具链，升级 nixpkgs 不会让两边版本漂移。

## 系统版本与升级

当前分支是 NixOS `nixos-26.11` / Home Manager `release-26.11`（`flake.lock` 里 nixpkgs 为 `c8885d2`）。从 26.05 升级时只改 `flake.nix` 的两个输入，其余 input 不动：`nixpkgs-unstable` 本来就是独立分支，`nix-cachyos-kernel` 用自己 pin 的 nixpkgs，`nur`、`rust-overlay`、`magpie` 通过 `inputs.nixpkgs.follows` 自动跟随新 nixpkgs。

`system.stateVersion`（`hosts/laptop/default.nix`）与 `home.stateVersion`（`home/users/sweet.nix`）保持 `26.05` 不变。它们标记的是这套配置最初生成的版本，升级系统时不该跟着改，只有全新安装才设成当时的版本。

26.11 带来的几处变化：

- Nix 2.35：`profiles/base.nix` 打开 `nix.buildLogRetention = "30d"`，`systemd-tmpfiles-clean` 每天清理 `/nix/var/log/nix/drvs` 里超过 30 天的构建日志。`null` 表示永久保留。
- OpenSSH 默认生成后量子混合主机密钥 `/etc/ssh/ssh_host_mldsa44_ed25519_key`。旧客户端或依赖 SSH 的自动化若握手失败，用 `services.openssh.settings.HostKeyAlgorithms` 显式限定经典算法，而不是关掉后量子密钥。
- Hyprland 0.55.4 升到 0.57.2：0.57 起实时调度改由 rtkit 提供，`programs.hyprland` 会自动启用 `security.rtkit`，不再生成带 `cap_sys_nice` 的 wrapper。Lua 配置写法不变，但升级后要跑一次 `hyprctl configerrors` 确认没有新告警。
- `boot.loader.systemd-boot` 的引导项文件改名为 `nixos-<content-hash>.conf` 并在下次安装引导时自动迁移。仓库自写的 UKI 仍固定在 `EFI/Linux/nixos.efi`，CachyOS Limine 的链式启动路径不受影响。

升级流程固定为：改输入 → `nix flake lock` → 求值 → `nix build` → `nixos-rebuild test` → 验证 → `switch`。`test` 不动默认引导项，出问题可以直接重启回旧代。回滚用 `sudo nixos-rebuild switch --rollback`，或把 `flake.lock` 退回旧提交后重建。

CachyOS 内核在升级中是最容易出问题的一环：如果 `nix-cachyos-kernel` 在新 nixpkgs 下构建失败，先注释 `hosts/laptop/default.nix` 里的 `boot.kernelPackages`，用 26.11 默认内核完成系统升级，再单独排查内核。NUR 的 `elyoffice` 同理，可以先临时删掉 `packages.nix` 的 `nur` 组。

## Luciole（文件管理器）

Luciole 是 Noctalia 项目的原生 Wayland 文件管理器（C++23 + OpenGL ES，不依赖 Qt/GTK），通过上游 flake 安装：

```nix
luciole.url = "git+https://github.com/noctalia-dev/luciole?ref=cachix&shallow=1";
```

用 `cachix` 分支而不是 `main`：该分支始终指向 CI 已经构建并推到 `noctalia.cachix.org` 的最新提交。写成 `git+https` 是因为 `github:` 简写要调 GitHub REST API，被限流时 `nix flake lock` 会直接失败（`nix-cachyos-kernel` 当初也是同样原因改的）。**不要**给这个 input 加 `inputs.nixpkgs.follows`：上游的缓存键绑定在它自己 pin 的 nixpkgs 上，改了就无法命中，会退化成源码编译（meson + C++，还要顺带编一份 gdk-pixbuf）。

`modules/system/apps/luciole.nix`（由 `profiles/desktop.nix` 引入）负责接线：

```nix
imports = [ luciole.nixosModules.default ];
programs.luciole.enable = true;          # 上游模块默认指向 flake 自己的产物
services.gvfs.enable = true;             # 回收站、sftp/smb/WebDAV
xdg.portal.extraPortals = [ luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
                            pkgs.xdg-desktop-portal-gtk ];
xdg.portal.config.hyprland = {
  default = [ "hyprland" "gtk" ];
  "org.freedesktop.impl.portal.FileChooser" = [ "luciole" "gtk" ];
};
xdg.mime.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";
```

portal 配置写的是 `hyprland-portals.conf`（对应 `XDG_CURRENT_DESKTOP=Hyprland`），只把 FileChooser 换成 Luciole，其余接口仍是 hyprland → gtk 的顺序，不会因为引入文件选择器而丢掉录屏。

预览依赖不用写进 `packages.nix`：Luciole 的 wrapper 已经把 `ffmpeg`、`ffmpegthumbnailer`、`poppler-utils`、`_7zz`、`bat`、`bubblewrap`、`xdg-terminal-exec` 追加到它自己的 `PATH`，并设置了 `GIO_EXTRA_MODULES` 与 `XDG_DATA_DIRS`。

`Super+E` 绑定 `luciole`（`home/apps/hyprland/binds.lua`）。之前试过 Bennu，但上游 0.6.1 的 nix 打包在 cargo vendor 阶段失败、Cachix 也没有对应产物，已整体移除。

升级与配置：

```bash
nix flake update luciole
zr switch
```

配置在 `~/.config/luciole/config.toml`（声明式基础）与 `settings.toml`（应用内改动，优先级更高）。文件选择器出问题时看 `journalctl --user -b -u xdg-desktop-portal.service`。

## Umbriel（Wayland 合成器，仅安装）

Umbriel 是 Noctalia 项目的独立 Wayland 合成器（可执行文件 `umbriel` 与启动器 `start-umbriel`）。目前以官方 flake 的 `cachix` 分支引入，并通过 overlay 暴露为 `pkgs.umbriel`，由 `packages.nix` 的 `user` 组安装：

```nix
umbriel.url = "git+https://github.com/noctalia-dev/umbriel?ref=cachix&shallow=1";
```

与 `luciole`、`noctalia` 一样不加 `inputs.nixpkgs.follows`，以命中 `noctalia.cachix.org` 的预构建产物；`modules/system/nix/binary-cache.nix` 已包含该缓存与公钥。

仍然是**只装包**：没有导入 `umbriel.nixosModules.default`，也没有启用 `programs.umbriel`，因此不配置 `xdg-desktop-portal-umbriel`，不生成 `~/.config/umbriel/` 或 `share/umbriel/effects` 链接。SDDM 会话列表里会显示 Umbriel：`modules/system/session/qylock.nix` 用 `services.displayManager.sessionPackages = [ pkgs.umbriel ];` 仅注册包内的 `share/wayland-sessions/umbriel.desktop`。后续若改用模块，注意 `programs.umbriel.enable` 会同时安装包、注册会话和 portal，先把 `packages.nix` 中的 `umbriel` 和这条 `sessionPackages` 去掉，避免重复。

Noctalia 的主题集成是 `~/.config/noctalia/templates/umbriel`，输出 `~/.config/umbriel/noctalia.toml`；启用前需要已有 `~/.config/umbriel/config.toml` 并包含 `[include.optional]`。

升级：

```bash
nix flake update umbriel
zr switch
```

## Hyprland

`laptop` 已引入 `profiles/desktop.nix`，由 `modules/system/session/hyprland.nix` 安装 Hyprland 并集成图形会话。`hosts/laptop/users.nix` 为本机的 `sweet` 加载 `home/apps/modules/hyprland.nix`，由 Home Manager 将 `home/apps/hyprland/` 的四个 Lua 文件链接到 `~/.config/hypr/`。主入口 `hyprland.lua` 只加载 `binds.lua`、`userprefs.lua` 和 `noctalia_rules.lua`。Kitty、Foot 和浏览器启动所用的 `xdg-settings`、`gtk-launch` 由 `packages.nix` 的用户组安装。

应用新配置后，用 `sweet` 在虚拟机的本地 TTY 登录，从控制台运行 `start-hyprland`，由 Noctalia 提供面板和启动器。常用绑定（完整列表见 `home/apps/hyprland/binds.lua`）：

- `Super+Return` 打开 Kitty，`Super+E` 打开 Luciole 文件管理器。
- `Super+B` 启动已设置的默认浏览器，不指定网址。
- `Super+S` 打开控制中心，`Super+V` 打开剪贴板面板，`Ctrl+Return` 打开启动器。
- `Super+方向键` 切换窗口焦点，`Super+Shift+方向键` 移动窗口。
- `Super+Q` 关闭当前窗口，`Super+L` 锁定，`Ctrl+Delete` 退出 Hyprland。

如果虚拟机上已有同名的手写 Lua 文件，先备份并按需合并到仓库，再由 Home Manager 管理这些路径。若虚拟机无法启动 Hyprland，先查看启动报错并检查虚拟显卡及其 3D 加速支持。

会话启动时 `userprefs.lua` 用 `magpie tray` 拉起 magpie，只常驻菜单栏，不弹出主窗口；同时关闭了 magpie 自身的 `magpie autostart on`（它会写入 `~/.config/autostart/magpie.desktop`），避免登录时启动两次。需要主窗口时点托盘图标或运行 `magpie`，只想开快捷面板用 `magpie panel`。

## Qylock

`Super+L` 通过 `qylock-lock` 打开 Quickshell 锁屏，默认使用上游 `R1999_1`（Reverse: 1999 - I）主题。`hypridle` 负责空闲与挂起前的锁定，Noctalia 自带的锁屏、息屏和挂起前锁定已关闭。`profiles/desktop.nix` 安装主题并部署 `qylock` PAM 服务，解锁使用当前会话用户的系统密码。

`laptop` 启用 SDDM 的 Wayland 登录界面，主题同样是 `R1999_1`。开机后由 SDDM 显示 qylock 登录界面，选择 Hyprland 会话并用账号密码登录；同时提供 `Hyprland` 和 `Hyprland (UWSM)` 两个入口，`programs.hyprland.withUWSM = true` 已启用，二者都应能正常进入桌面。若登录界面异常，可按 `Ctrl+Alt+F2` 进入 TTY，运行 `sudo systemctl stop sddm` 后从控制台执行 `start-hyprland`。

## 启动与登录性能

2026-12-09 这次开机的实测时间线（`systemd-analyze`、`journalctl -b`、`/tmp/sddm-*`）：

| 阶段 | 时间 | 间隔 |
| --- | --- | --- |
| 内核 / PID 1 | 15:12:50 | — |
| `display-manager`（SDDM） | 15:13:32 | +42s |
| 第一个 greeter socket | 15:13:53 | +21s |
| 第二个 greeter socket | 15:13:53 | 同一秒重启 |
| 人工登录 | 15:14:19 | +26s |
| `start-hyprland` | 15:14:37 | +18s |
| Hyprland 进程 | 15:14:43 | +6s |
| `hyprland.start` 钩子 | 15:15:03 | +20s |

首次双密码提示的根因不是 UWSM：第一个 greeter 的 `sddm-helper-start-wayland` 在冷启动 Weston/Mesa 时超过 15 秒的 socket 等待上限，日志为 `Wayland socket watcher timed out`，SDDM 于是重启 greeter；第二个 greeter 命中已预热的页缓存，正常接受登录。登录后的 `Greeter stopped. SDDM::Auth::HelperExitStatus(255)` 是 SDDM 在会话启动后向 greeter 发送 SIGTERM 的正常退出。

这次做了以下中等力度调整：

- `modules/system/apps/astronvim.nix` 只保留系统级解析器依赖；安装服务移到 `home/apps/modules/astronvim.nix`，由 `sweet` 的 Home Manager 单元在登录后 30 秒运行。SDDM 的 `sddm` 用户不再执行 `git clone` 和 `nvim --headless +Lazy! sync`。旧残留只报告不删除：`/var/lib/sddm/.local/share/nvim` 286M、`/var/lib/sddm/.local/state/nvim` 2.2M、`/var/lib/sddm/.local/state/astronvim` 0。
- `modules/system/session/qylock.nix` 覆盖 SDDM 包，把 `waylandsocketwatcher.cpp` 的 15 秒等待改成 30 秒，覆盖 HDD 上 Weston 冷启动的抖动。仍然保留 Wayland greeter 和 `R1999_1` 视频背景。
- `home/apps/hyprland/userprefs.lua` 设置 `AQ_DRM_DEVICES=/dev/dri/card1`，让 Aquamarine 只使用 i915，不再探测 nouveau 的 `card0`，也不再尝试失败的 Wayland backend。
- `hosts/laptop/default.nix` 启用 50% zram（zstd），把 systemd-boot 等待从 3 秒缩短到 1 秒，给 `/` 和 `/home` 增加 `noatime` 与 `compress=zstd:1`，并关闭 `mandb` 的运行时索引生成。压缩只影响新写入的数据，不做全盘重写。

这些改动需要一次 `nixos-rebuild boot`（或 `switch`）后重启生效。回滚用 `sudo nixos-rebuild switch --rollback`，或回退对应提交；挂载参数回滚后也要重启。诊断数据保存在 `~/Documents/zenix-boot-baseline-2026-12-09.txt`，下一次开机用同一组命令对比 `systemd-analyze`、`Wayland socket watcher timed out`、`sddm-helper ... crashed` 和 Hyprland 日志里的 `card0`/`Wayland backend cannot start`。

### 第二次密码提示与注销后无鼠标指针（2026-12-17 排查）

上一节的补丁修的是 greeter 本身 15 秒超时；这次在 `journalctl -b` 里看到另一条路径会让 SDDM 重新出现并要求再次输入密码：

1. 第一次登录后 `uwsm` 启动 `wayland-wm@hyprland.desktop.service`，同时启动 `wayland-session-waitenv.service` 等 `WAYLAND_DISPLAY`、`HYPRLAND_INSTANCE_SIGNATURE` 写入 systemd 激活环境。
2. UWSM 这两个单元的 `TimeoutStartSec=30`；冷启动时 Hyprland 在这台 HDD 机器上发布变量超过 30 秒，systemd 以 `start operation timed out` 杀掉会话。
3. SDDM 的 `sddm-helper` 随之退出，greeter 重启，用户看到第二次登录界面。Dec 9 的 boot -6/-5/-3、Dec 15 的 boot -1 都有这个记录（其中 Dec 9 时 `astronvim-install` 仍在 sddm 用户下反复跑 `Lazy! sync`，加重了磁盘竞争；该问题已由 `c48219f` 移到 Home Manager）。

修复：

- 新增 `modules/system/session/display-env.nix`，经 `profiles/desktop.nix` 引入，设置 `UWSM_WAIT_VARNAMES_TIMEOUT = "120"`。UWSM 读取这个变量后会给 `wayland-wm@.service` 和 `wayland-session-waitenv.service` 写 `50_timeout.conf`，把两个 30 秒超时一起放宽到 120 秒。
- 同一模块里写 `XCURSOR_THEME = "Bibata-Modern-Ice"`、`XCURSOR_SIZE = "24"`，让 greeter 以 `sddm` 用户也能拿到光标主题（`/etc/pam/environment` 只提供 `XCURSOR_PATH`，`sweet` 的 Home Manager 和 Hyprland `hl.env` 变量进不到 greeter）。
- 实测即使 greeter 通过 `wl_pointer.set_cursor` 设置了 Bibata 光标，Weston 的 kiosk-shell 在 DRM 后端上也不显示指针（qylock issue #95 的已知问题）。因此 `qylock.nix` 把 `services.displayManager.sddm.wayland.compositor` 从默认的 `weston` 改为 `kwin`（NixOS SDDM 模块自动加入 `kdePackages.kwin` 和 `layer-shell-qt`，并设置 `GreeterEnvironment=QT_WAYLAND_SHELL_INTEGRATION=layer-shell`）。同时把 `waylandsocketwatcher.cpp` 的等待从 30 秒改为 60 秒，给 HDD 冷启动的 KWin 留余量。
- `modules/system/session/qylock.nix` 用 `services.displayManager.sessionPackages = [ pkgs.umbriel ];` 把 `umbriel.desktop` 注册进 SDDM 的 `SessionDir`，否则 SDDM 的会话列表只有 `Hyprland` 和 `Hyprland (UWSM)`。

另外注意当前运行的内核/initrd 仍是 2026-12-09 的旧代（`/proc/cmdline` 指向 system-42），仓库里的挂载参数、zram、SDDM 超时补丁和 astronvim 迁移是后来才 `switch` 进 userland 的，需重启一次让它们全部生效。


## Git 凭据（GCM + pass + GPG）

链路与 `~/Documents/docs/Git_docs/GCM-pass-GPG存储Git密钥.md` 一致，差异是这里全部声明式管理：GCM 从 GitHub 取得 token，用 GPG 公钥加密后写入 `~/.password-store/`；解密时由 gpg-agent 提供已缓存的口令，不弹 pinentry。

| 组成 | 位置 |
| --- | --- |
| `git` | `packages.nix` 的 `system` 组，`programs.git.package = null` 避免重复安装 |
| `gnupg` | `home/apps/modules/gpg.nix` 的 `programs.gpg.enable` |
| `pass`、`git-credential-manager`、`pinentry-qt` | `packages.nix` 的 `user` 组 |
| Git 配置 | `programs.git.settings` 生成 `~/.config/git/config`：`credential.helper = manager`、`credential.credentialStore = gpg`、`credential.https://github.com.provider = github` |
| gpg-agent | `services.gpg-agent`：`allow-preset-passphrase`，`default-cache-ttl`/`max-cache-ttl` 均为 31536000 |
| 口令预填 | `home/apps/fish/zenix.fish`，交互式 Shell 启动时遍历所有 `grp` 记录依次 `gpg-preset-passphrase --preset` |

和原文档相比有两点不同：

- 不硬编码 Keygrip。Fish 从 `gpg --with-colons --with-keygrip -K` 读取 `grp` 行，主密钥和加密子密钥都会预填，换机器或重建密钥后无需改配置。
- 不使用 `/usr/lib/gnupg/gpg-preset-passphrase`。NixOS 上该命令由 `gnupg` 安装到 profile 的 `bin`，直接用命令名。

本机当前密钥为 `Hide-v <vcmingri19@outlook.com>`：主密钥 `B1942A8B488A8538`，加密子密钥 `FD08B366087A9184`，`~/.password-store/.gpg-id` 对应主密钥指纹。

口令文件是本地机密，不进仓库，需要手动创建：

```fish
mkdir -p ~/.config/gpg
install -m 600 /dev/null ~/.config/gpg/passphrase
read -rs -P 'GPG Passphrase: ' pw; printf '%s' $pw > ~/.config/gpg/passphrase; set -e pw
stat -c '%a %n' ~/.config/gpg/passphrase   # 期望 600
tr -cd '\n' < ~/.config/gpg/passphrase | wc -c   # 期望 0
```

必须用 `printf '%s'`，多一个换行缓存里就是错误口令，解密会报“损坏的密码”。

验证：

```fish
# 新开一个交互式 Fish，应已自动预填
fish -i -c 'gpg-connect-agent "KEYINFO --list" /bye'   # 对应 Keygrip 行出现 1
printf x | gpg -e -r sweet -o /tmp/t.gpg
gpg --batch --pinentry-mode loopback --passphrase-file ~/.config/gpg/passphrase -d /tmp/t.gpg  # 期望 x
gpg --batch --pinentry-mode error -d /tmp/t.gpg   # 只靠缓存也应成功
pass show git/https/github.com/Hide-v
rm -f /tmp/t.gpg
```

排错要点：`pass show` 一直为空说明 `credentialStore` 不是 `gpg`；报告缺少 pinentry 说明缓存未命中，先确认口令文件和 Keygrip；agent 状态异常时执行 `gpgconf --kill gpg-agent && gpgconf --launch gpg-agent`。切换 `credentialStore` 后端不会迁移旧凭据，需要重新认证一次。

首次认证对已有 HTTPS remote 执行一次 `git push`，或 clone 一个私有仓库，走完 GCM 的 GitHub OAuth 后凭据落在 `~/.password-store/git/https/github.com/Hide-v`。预填只在交互式 Fish 中执行，桌面启动的图形程序不经过 Fish，仍可能弹 pinentry，靠 agent 的长 TTL 在首次解锁后复用。

## Honk

`laptop` 通过 systemd 运行 daeuniverse 的 `honk-core`。和宿主机一样，`wan_interface: auto` 会选默认路由的网卡，在这台虚拟机上是 `enp1s0`，只接管虚拟机自身的流量。Honk 需要 Linux 6.12 或以上及内核 BTF。

先在虚拟机的 zenix 仓库根目录安装 Honk：

```bash
sudo nixos-rebuild switch --flake .#laptop
honk-core --version
```

从宿主机通过 SSH 传输 `/etc/honk/config.dae` 和 `config.d/`。归档含订阅凭据，SSH 会在虚拟机的 `sweet` 家目录生成权限为 `0600` 的临时文件，并打印其路径：

```bash
tar -C / -cf - etc/honk/config.dae etc/honk/config.d |
  ssh sweet@192.168.122.3 'set -l archive (mktemp "$HOME/honk-migration.XXXXXX.tar"); and cat >"$archive"; and printf "%s\n" "$archive"'
```

在虚拟机控制台先运行 `bash`，再执行下面的命令。把第一行改成上一步打印的路径。虚拟机上的 doona 使用 `127.0.0.1:9090`，通过 SSH 隧道访问。

```bash
honk_archive=/home/sweet/honk-migration.XXXXXX.tar
honk_stage=$(mktemp -d)
tar -xf "$honk_archive" -C "$honk_stage" &&
  sed -i 's/0\.0\.0\.0:9090/127.0.0.1:9090/' "$honk_stage/etc/honk/config.d/api.dae" &&
  install -d -m 0750 /etc/honk /etc/honk/config.d /var/lib/honk &&
  install -m 0640 "$honk_stage/etc/honk/config.dae" /etc/honk/config.dae &&
  install -m 0640 "$honk_stage/etc/honk/config.d/"*.dae /etc/honk/config.d/ &&
  rm -r -- "$honk_stage" "$honk_archive"
```

`/etc/honk`、`/etc/honk/config.d`、`/var/lib/honk` 由 `modules/system/network/honk.nix` 建成 `sweet:users` 的 `0750`：目录属主是 `sweet`，所以增删文件、替换 `.dat`、恢复快照都不用再 `sudo`，而 group 与 other 没有写位。honk 会校验配置库路径，目录或 `honk.db*` 只要对 group 可写就会直接拒绝启动并报 `configuration database path is unsafe`，所以这些目录不能写成 `0770`，服务也必须保持 `UMask = 0077`。`state/` 固定为 `root:root 0700`，`honk.db*` 是 `0600 root:root`；其余文件由 `z` 规则修正为 `0640 sweet:users`，可直接读取和编辑。代价是 `.dae` 与 `honk.db` 中的订阅凭据对 `users` 组可读；这台机器只有 `sweet` 一个普通账号且已在 `wheel` 组，实际权限面没有扩大。用 `sudo install` 装进去的文件，执行一次 `sudo systemd-tmpfiles --create` 就能把属主和模式修回预期值。

文件安装成功后，启动服务并查看日志。安装好配置后，`honk-core` 也会随虚拟机开机启动。

```bash
sudo systemctl start honk-core
sudo systemctl status honk-core --no-pager
sudo journalctl -u honk-core -b -n 50 --no-pager
```

在宿主机运行 `ssh -N -L 127.0.0.1:19090:127.0.0.1:9090 sweet@192.168.122.3`，然后在宿主机浏览器打开 `http://127.0.0.1:19090/ui/`。首次访问时创建管理员密码，再在面板里查看订阅和节点是否已加载。当前有一条订阅走 `direct`，另一条走 `Proxy`。虚拟机首次启动时，走 `direct` 的订阅需要先下载到可用节点，供 `Proxy` 组拉取另一条订阅。[Honk 首次订阅启动指南](https://github.com/daeuniverse/honk/blob/v0.1.0-beta.7/doc/en/reference/subscription.md#first-start-when-the-subscription-url-is-blocked)

Honk 用 `--store db` 在首次启动时将 `.dae` 配置导入 `/var/lib/honk/state/honk.db`，此后使用数据库中的活跃修订。上面的迁移以宿主机磁盘上的配置为准。如果要迁移宿主机在 doona 里保存的最新修订，先在宿主机用 `sudo honk-core --store db config export --out <新文件路径>` 导出。将导出的文件传到虚拟机，以导出文件作为唯一的 `/etc/honk/config.dae`，首次启动前把其中的 `0.0.0.0:9090` 改为 `127.0.0.1:9090`。导出文件也含订阅凭据。`assets.geodata` 同样属于数据库中的活跃修订，后续调整走 doona 面板写入。[Honk 数据库模式文档](https://github.com/daeuniverse/honk/blob/v0.1.0-beta.7/doc/en/reference/api.md#configuration-db---store-db)

第一次启动后，直接修改 `/etc/honk/config.dae` 或 `config.d/` 不会改变数据库中已经生效的修订。需要恢复 `~/Temp/honk` 这份快照时，先停止服务，再安装配置；如果要连同 `state/` 里的数据库一起恢复，必须把 `honk.db`、`honk.db-wal`、`honk.db-shm` 一起复制到 `/var/lib/honk/state/`，并在停止服务后操作，避免复制到活动 SQLite 数据库。

```bash
sudo systemctl stop honk-core
install -d -m 0750 /etc/honk /etc/honk/config.d
install -d -m 0700 /var/lib/honk/state
install -m 0640 ~/Temp/honk/config.dae /etc/honk/config.dae
install -m 0640 ~/Temp/honk/config.d/*.dae /etc/honk/config.d/
# 仅在明确要恢复数据库时执行：
# sudo install -m 0600 ~/Temp/honk/state/honk.db* /var/lib/honk/state/
sudo systemctl start honk-core
```

当前快照的 `config.d/api.dae` 中 `native_api.listen` 是 `0.0.0.0:9090`。虚拟机只应通过 SSH 隧道访问 doona 时，将它改成 `127.0.0.1:9090`；如果配置已经导入数据库，要在 doona 面板里修改并重启，单纯改文件不会生效。

### Geo 数据

`geoip.dat` 和 `geosite.dat` 不由 Nix 提供，也不在迁移范围内：上游发行包只含 `honk-core` 二进制和许可证，`pkgs/honk-core.nix` 也只安装这些内容。两份数据由 honk 的 `assets.geodata` 子系统下载和维护。

当前快照在 `assets.geodata` 中显式使用 `gh-proxy.com` 镜像获取 MetaCubeX 的 `geosite.dat` 和 `geoip.dat`，并把 `assets.geodata.route` 设为 `direct`。服务单元的 `DAE_LOCATION_ASSET=/var/lib/honk` 让 asset 查找覆盖 `StateDirectory`；若日志仍报告 `required geo asset not found`，先确认下载结果实际落在哪个目录，再调整这个变量。手工拷贝 `.dat` 到 asset 目录不是受支持的方式：honk 不会因为文件存在就导入它，只在缺少 asset 时退化为让 `geoip:`、`geosite:` matcher 不可用。

需要自动更新或换镜像时，在 doona 面板的配置编辑器里修改 `assets.geodata`，例如启用自动更新、设置更新间隔，或把下载走可出网的代理组。保存前由面板调用 `/api/v1/config/validate` 校验，保存后重启服务；`assets.geodata` 的改动只在重启时生效。随后在面板的 Geodata 页面点击更新，或先 `POST /api/v1/auth/login` 取得令牌再 `POST /api/v1/geodata/update`；用 `GET /api/v1/geodata` 查看两个源的时间戳。若镜像没有可用的 `.sha256sum`，把 `geodata.verify_checksum` 设为 `false`。

等实际代理连通性验证通过后，再取消注释 `packages.nix` 中的 `google-chrome` 并重建。

## 内核

`laptop` 使用 [nix-cachyos-kernel](https://github.com/xddxdd/nix-cachyos-kernel) 提供的 CachyOS 补丁内核。`flake.nix` 用 `git+https://github.com/xddxdd/nix-cachyos-kernel?ref=release&shallow=1` 引入 `release` 分支，避开 `github:` 简写对 GitHub REST API 的依赖（该 API 被限流时无法求值），并引入 `nix-cachyos-kernel.overlays.pinned`。`pinned` 固定使用该 input 自带的 nixpkgs，与它 Hydra 产出的缓存二进制一一对应；换成 `overlays.default` 会改用本仓库的 nixpkgs，容易缓存未命中并触发源码编译。不要给这个 input 设置 `inputs.nixpkgs.follows`，否则补丁和内核版本可能对不上。

内核版本在 `hosts/laptop/default.nix` 指定：

```nix
boot.kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;
```

可选变体都在 `pkgs.cachyosKernels` 下：`linuxPackages-cachyos-latest`（稳定版 + CachyOS 默认调优）、`linuxPackages-cachyos-lts`（长期支持）、`linuxPackages-cachyos-bore`（BORE 调度器）。回退到 nixpkgs 官方内核就删掉这一行，`boot.kernelPackages` 会回落到 `pkgs.linuxPackages`。

内核体积大，必须走二进制缓存。`modules/system/nix/binary-cache.nix` 已经加入 `https://cache.lantian.pub/lantian` 和对应公钥 `lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=`。这份配置只在切换到新代之后才写进 `/etc/nix/nix.conf`，所以第一次启用内核时要在当前命令里直接带上缓存，否则会在本机编译内核：

```bash
sudo nixos-rebuild switch --flake .#laptop \
  --option extra-substituters https://cache.lantian.pub/lantian \
  --option extra-trusted-public-keys "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
```

之后升级内核只需更新输入再重建：

```bash
nix flake update nix-cachyos-kernel
zr switch
```

`hosts/laptop/default.nix` 的 `systemd-boot.extraInstallCommands` 会用当前代的 `kernel` 和 `initrd` 重新生成 `EFI/Linux/nixos.efi`，换内核后这条路径会自动指向新镜像；`configurationLimit = 5` 内的旧代仍可在引导菜单里回滚。`modules/system/network/honk.nix` 的 `boot.kernelModules`（`nfnetlink_queue`、`nft_queue`）由新内核提供，若某代内核没有编入这些模块，`modprobe` 会在开机日志报错但不阻塞启动。

## 主机入口与共享配置

`flake.nix` 从 `hosts/index.nix` 取得主机入口，并为已登记的主机统一引入 `profiles/base.nix`。国内镜像由 `modules/system/nix/binary-cache.nix` 管理，所有已登记主机共享，特殊主机可在自己的入口调整。代理由 `modules/system/network/proxy.nix` 单独管理，按主机启用。

`hosts/laptop/users.nix` 将本机账号 `sweet` 绑定到 `home/users/sweet.nix`。Home Manager 从 NixOS 账号读取用户名和家目录，复用系统包集。台式机启用后可引用同一份用户配置。`packages.nix` 的 `system` 组为所有主机安装 Vim、Git 和 OpenSSH 客户端。需要从宿主机 SSH 登录虚拟机时，在该虚拟机的主机模块中启用 `services.openssh`，并为登录账号配置公钥。`user` 组按需添加个人应用。

目标机硬件配置补齐前，可以单独检查 Home Manager 配置的求值。

```bash
nix eval --raw .#nixosConfigurations.laptop.config.home-manager.users.sweet.home.activationPackage.drvPath
```

`laptop` 已迁入虚拟机的 GRUB、静态 IPv4 和 SSH 服务设置。它的系统主机名为 `nixos`，Flake 输出为 `.#laptop`。`hosts/laptop/users.nix` 为 `sweet` 保留 Fish、`networkmanager` 和 `wheel`。NixOS 默认保留已有账号密码。`system.stateVersion` 沿用这台虚拟机原有的 `26.05`。

首次部署前，在虚拟机的 zenix 根目录复制本机的硬件配置。若仓库使用 Git，确保新增的配置文件已加入 Git 跟踪。

```bash
cp /etc/nixos/hardware-configuration.nix hosts/laptop/hardware-configuration.nix
```

虚拟机通常可以使用 DHCP。在虚拟机控制台运行 `ip -br link`、`ip -4 -br addr` 和 `ip -4 route`，依次确认虚拟网卡、IPv4 地址和默认路由。没有 DHCP 租约时，检查虚拟网卡是否已连接，以及虚拟网络的 NAT 或桥接后端是否提供 DHCP。使用 NetworkManager 的虚拟机可用 `nmcli device status` 检查网卡的管理状态。已有 IPv4 和默认路由时，可以用 `getent ahostsv4 cache.nixos.org` 检查 DNS。首次构建通常需要联网获取 flake 输入和软件包，先在当前系统或宿主机的虚拟网络恢复连接，再应用 zenix。

如果虚拟网络要求手工分配 IPv4，把静态地址配在主机模块。用 `laptop` 输出测试时，位置是 `hosts/laptop/default.nix`。网卡名、未占用的 IP、前缀长度、网关和 DNS 从实际虚拟网络获取。NetworkManager 管理网卡时将地址写入它的连接配置。使用 NixOS `networking.interfaces` 管理时，为对应接口设置 `useDHCP = false` 和 `ipv4.addresses`，并按需设置 `networking.defaultGateway` 和 `networking.nameservers`。同一网卡由一种方式管理。

从虚拟机控制台试用新配置。`test` 激活新配置并保留原有的开机默认项。

```bash
sudo nixos-rebuild test --flake .#laptop
```

在另一个控制台用 `sweet` 重新登录，确认 `id -nG` 中有 `wheel`，用 `sudo -k` 和 `sudo -v` 验证 sudo 密码，再用 `ip -4 -br addr`、`ip -4 route` 和 `getent ahostsv4 cache.nixos.org` 检查网络。检查通过后，在 zenix 根目录运行 `sudo nixos-rebuild switch --flake .#laptop`。

## README 部署示例对照

README 中的 `HOST` 在现有虚拟机上填 `laptop`，对应 [主机登记表](hosts/index.nix) 的键。虚拟机内执行 `hostname` 显示的名称是 `nixos`。`desktop` 待在登记表中添加入口后使用。

```bash
sudo nixos-rebuild dry-build --flake .#laptop
sudo nixos-rebuild switch --flake .#laptop
```

Noctalia 走官方 flake，而不是 nixpkgs 里的版本：

```nix
noctalia.url = "git+https://github.com/noctalia-dev/noctalia?ref=cachix&shallow=1";
```

`flake.nix` 用 overlay 把它覆盖成 `pkgs.noctalia`，`packages.nix` 的用户组照旧引用这个名字，所以安装清单只有一处。用 `cachix` 分支的原因和 Luciole 一样：该分支始终指向 CI 已经推到 `noctalia.cachix.org` 的最新提交，`main` 可能带一个还没缓存的 commit，会退化成源码编译。也不要给这个 input 加 `inputs.nixpkgs.follows`，改了就命中不了缓存。

保持最新就是更新这个输入再重建，当前锁的是 5.7.0：

```bash
nix flake update noctalia
zr switch
```

Hyprland 在会话开始时启动 Noctalia。Home Manager 将 [Noctalia 配置和壁纸脚本](home/apps/noctalia/) 部署到 `~/.config/noctalia/`。图形界面保存的设置位于 `~/.local/state/noctalia/settings.toml`，优先级高于仓库配置。如果旧设置覆盖了迁入的配置，可先备份该文件，再运行 `noctalia msg config-reload`。壁纸脚本使用 `~/Pictures/Wallpapers/Light` 和 `~/Pictures/Wallpapers/Dark` 中的本地图片。插件由 Noctalia 从配置所列的上游来源安装。
