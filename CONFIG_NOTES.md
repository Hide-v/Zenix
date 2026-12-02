# zenix

zenix 是一套多主机 NixOS 配置，通过 Home Manager 管理用户环境。`flake.nix` 使用 NixOS `nixos-26.05` 和 Home Manager `release-26.05`，两者共用同一份 nixpkgs。已登记 `laptop`（默认 `x86_64-linux`）和它的用户 `sweet`，`desktop` 留待后续启用。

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
│       ├── apps/                     # 系统应用与守护进程的配置，按需建立文件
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
    │   └── modules/                  # 用户应用的 Home Manager 模块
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

`elyoffice` 要求 Rust 1.98 或以上，而 `nixpkgs` 26.05 自带的是 Rust 1.95.0。`packages.nix` 通过 `rust-overlay` 的 `stable.latest` 为 `elyoffice` 覆盖 `rustPlatform`，并把同一套 `rust-bin` 工具链加入 `languages.rust`，供终端使用；当前版本为 1.100.1，包含 `rust-src`、`clippy` 和 `rustfmt`。`rust-analyzer` 仍由 nixpkgs 单独提供。

## Hyprland

`laptop` 已引入 `profiles/desktop.nix`，由 `modules/system/session/hyprland.nix` 安装 Hyprland 并集成图形会话。`hosts/laptop/users.nix` 为本机的 `sweet` 加载 `home/apps/modules/hyprland.nix`，由 Home Manager 将 `home/apps/hyprland/` 的四个 Lua 文件链接到 `~/.config/hypr/`。主入口 `hyprland.lua` 只加载 `binds.lua`、`userprefs.lua` 和 `noctalia_rules.lua`。Kitty、Foot 和浏览器启动所用的 `xdg-settings`、`gtk-launch` 由 `packages.nix` 的用户组安装。

应用新配置后，用 `sweet` 在虚拟机的本地 TTY 登录，从控制台运行 `start-hyprland`。当前没有登录管理器、面板或应用启动器，启动后没有任务栏是正常的：

- `Super+方向键` 切换窗口焦点。
- `Super+Return` 打开 Kitty。
- `Super+B` 启动已设置的默认浏览器，不指定网址。
- `Super+Q` 打开 Foot，`Super+C` 关闭当前窗口，`Super+Shift+M` 退出 Hyprland。

如果虚拟机上已有同名的手写 Lua 文件，先备份并按需合并到仓库，再由 Home Manager 管理这些路径。若虚拟机无法启动 Hyprland，先查看启动报错并检查虚拟显卡及其 3D 加速支持。

## Qylock

`Super+L` 通过 `qylock-lock` 打开 Quickshell 锁屏，默认使用上游 `R1999_1`（Reverse: 1999 - I）主题。`hypridle` 负责空闲与挂起前的锁定，Noctalia 自带的锁屏、息屏和挂起前锁定已关闭。`profiles/desktop.nix` 安装主题并部署 `qylock` PAM 服务，解锁使用当前会话用户的系统密码。

`laptop` 启用 SDDM 的 Wayland 登录界面，主题同样是 `R1999_1`。开机后由 SDDM 显示 qylock 登录界面，选择 Hyprland 会话并用账号密码登录；同时提供 `Hyprland` 和 `Hyprland (UWSM)` 两个入口，`programs.hyprland.withUWSM = true` 已启用，二者都应能正常进入桌面。若登录界面异常，可按 `Ctrl+Alt+F2` 进入 TTY，运行 `sudo systemctl stop sddm` 后从控制台执行 `start-hyprland`。

## Honk

`laptop` 通过 systemd 运行 daeuniverse 的 `honk-core`。和宿主机一样，`wan_interface: auto` 会选默认路由的网卡，在这台虚拟机上是 `enp1s0`，只接管虚拟机自身的流量。Honk 需要 Linux 6.12 或以上及内核 BTF。

先在虚拟机的 zenix 仓库根目录安装 Honk：

```bash
sudo nixos-rebuild switch --flake .#laptop
honk-core --version
```

从宿主机通过 SSH 传输 `/etc/honk/config.dae`、`config.d/` 和当前使用的两份 Geo 数据。归档含订阅凭据，SSH 会在虚拟机的 `sweet` 家目录生成权限为 `0600` 的临时文件，并打印其路径：

```bash
tar -C / -cf - etc/honk/config.dae etc/honk/config.d \
  var/lib/honk/geoip.dat var/lib/honk/geosite.dat |
  ssh sweet@192.168.122.3 'set -l archive (mktemp "$HOME/honk-migration.XXXXXX.tar"); and cat >"$archive"; and printf "%s\n" "$archive"'
```

在虚拟机控制台先运行 `bash`，再执行下面的命令。把第一行改成上一步打印的路径。虚拟机上的 doona 使用 `127.0.0.1:9090`，通过 SSH 隧道访问。

```bash
honk_archive=/home/sweet/honk-migration.XXXXXX.tar
honk_stage=$(mktemp -d)
tar -xf "$honk_archive" -C "$honk_stage" &&
  sed -i 's/0\.0\.0\.0:9090/127.0.0.1:9090/' "$honk_stage/etc/honk/config.d/api.dae" &&
  sudo install -d -m 0700 /etc/honk /etc/honk/config.d /var/lib/honk &&
  sudo install -m 0600 "$honk_stage/etc/honk/config.dae" /etc/honk/config.dae &&
  sudo install -m 0600 "$honk_stage/etc/honk/config.d/"*.dae /etc/honk/config.d/ &&
  sudo install -m 0644 "$honk_stage/var/lib/honk/"{geoip,geosite}.dat /var/lib/honk/ &&
  rm -r -- "$honk_stage" "$honk_archive"
```

文件安装成功后，启动服务并查看日志。安装好配置后，`honk-core` 也会随虚拟机开机启动。

```bash
sudo systemctl start honk-core
sudo systemctl status honk-core --no-pager
sudo journalctl -u honk-core -b -n 50 --no-pager
```

在宿主机运行 `ssh -N -L 127.0.0.1:19090:127.0.0.1:9090 sweet@192.168.122.3`，然后在宿主机浏览器打开 `http://127.0.0.1:19090/ui/`。首次访问时创建管理员密码，再在面板里查看订阅和节点是否已加载。当前有一条订阅走 `direct`，另一条走 `Proxy`。虚拟机首次启动时，走 `direct` 的订阅需要先下载到可用节点，供 `Proxy` 组拉取另一条订阅。[Honk 首次订阅启动指南](https://github.com/daeuniverse/honk/blob/v0.1.0-beta.7/doc/en/reference/subscription.md#first-start-when-the-subscription-url-is-blocked)

Honk 用 `--store db` 在首次启动时将 `.dae` 配置导入 `/var/lib/honk/state/honk.db`，此后使用数据库中的活跃修订。上面的迁移以宿主机磁盘上的配置为准。如果要迁移宿主机在 doona 里保存的最新修订，先在宿主机用 `sudo honk-core --store db config export --out <新文件路径>` 导出。将导出的文件和两份 Geo 数据传到虚拟机，以导出文件作为唯一的 `/etc/honk/config.dae`，首次启动前把其中的 `0.0.0.0:9090` 改为 `127.0.0.1:9090`。导出文件也含订阅凭据。[Honk 数据库模式文档](https://github.com/daeuniverse/honk/blob/v0.1.0-beta.7/doc/en/reference/api.md#configuration-db---store-db)

等实际代理连通性验证通过后，再取消注释 `packages.nix` 中的 `google-chrome` 并重建。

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

`packages.nix` 安装 Noctalia，Hyprland 在会话开始时启动它。Home Manager 将 [Noctalia 配置和壁纸脚本](home/apps/noctalia/) 部署到 `~/.config/noctalia/`。图形界面保存的设置位于 `~/.local/state/noctalia/settings.toml`，优先级高于仓库配置。如果旧设置覆盖了迁入的配置，可先备份该文件，再运行 `noctalia msg config-reload`。壁纸脚本使用 `~/Pictures/Wallpapers/Light` 和 `~/Pictures/Wallpapers/Dark` 中的本地图片。插件由 Noctalia 从配置所列的上游来源安装。
