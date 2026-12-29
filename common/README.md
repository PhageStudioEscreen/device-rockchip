# Rockchip Linux SDK

Rockchip Linux SDK for the Rockchip SOC boards
  - wiki <http://opensource.rock-chips.com/wiki_Main_Page>.

## Quick Start

1. Check supported targets:
```shell
   ~ $ make help
```
2. Choose SDK's defconfig:
```shell
   ~ $ make rockchip_defconfig
```
3. Change SDK's configs:
```shell
   ~ $ make menuconfig
   ~ $ make savedefconfig
```
4. Run "make" to build the images, logs saved at "output/log/"
5. Flash the generated "output/firmware/update.img" to your device
6. Boot your device and enjoy it

## EScreen RK3506：系统盘和用户盘

两块板共用 `buildroot/configs/rockchip_rk3506_pgs_defconfig`。在 SDK 根目录执行：

```sh
./build.sh lunch        # 4：1.91 eMMC；5：2.29 SD
./build.sh rootfs       # 系统、应用、开发和诊断工具
./build.sh extra-parts  # 单独生成出厂 userdata.img
```

也可以直接选择 `./build.sh pgs_escreen_191_buildroot_emmc_defconfig` 或
`./build.sh pgs_escreen_229_buildroot_sdmmc_defconfig`。板级配置保留各自的设备树、
启动介质和分区表，不启用 Luckfox 配置工具。改包使用 `./build.sh bconfig`；
SDK 的 `menuconfig`、`savedefconfig` 管理板级选项。如果复用旧版同名 Buildroot
输出目录，先备份并移走旧目录后再完整构建，避免未重编的工具和旧文件残留。

### 选择出厂预装应用

编辑同级工程 `../escreen/preinstall.json`：应用 ID 对应 `true` 表示预装，
`false` 表示不预装，桌面 `menu` 必须启用。先初始化 EScreen 的 Git 子模块；
之后直接运行 `./build.sh` 或 `./build.sh rootfs` 即可同步当前工作区并增量编译。
预装的是系统盘内的应用包；用户导入的主题、存档和离线安装收件箱与此清单无关。

### 在出厂镜像里添加文件

`RK_EXTRA_PARTITION_1_SRC="escreen"` 选择
`device/rockchip/.chips/rk3506/userdata/escreen/`。把要给用户的文件放到其中的
`public/` 下，保持相对路径，然后运行 `./build.sh extra-parts`。例如：

```sh
public=device/rockchip/.chips/rk3506/userdata/escreen/public
mkdir -p "$public/apps/keyboard/themes/my-theme"
# 把完整主题复制到上面这个目录，确保 config.json 在该目录的第一层。
test -s "$public/apps/keyboard/themes/my-theme/config.json" && ./build.sh extra-parts
```

只放普通文件和目录，不使用软链接。顶层的 `layout.fs` 是 SDK 打包脚本，不是用户文件。
镜像在 `rockdev/userdata.img`，大小根据预装内容自动确定；首次挂载时由 SDK
扩展到剩余分区空间。**仅用于新机初始化。更新系统或新增资源不要重刷用户盘**；
已用设备应备份后只更新系统，日常通过共享复制。不要将用户文件放进 rootfs 的
`/userdata` 挂载点，挂载后看不到这些文件。

### Windows 文件共享

新系统首次使用，在设备本地或 USB ADB 交互终端运行 `smbpasswd -a escreen`，
按提示单独设置共享密码。此账户不能登录系统。Windows 的 USB 网卡需与设备
在同一网段，例如使用 `10.80.83.101/24`，不配置网关。在资源管理器映射
`\\10.80.83.100\public`，使用账户 `escreen`。共享仅绑定回环与 USB 网卡，
不允许匿名访问、不跟随软链接。旧版的根目录共享和预置账户不再使用。

| Windows 共享内的相对路径 | 用途 |
| --- | --- |
| `apps/keyboard/themes/<主题名>/config.json` | 主题及配套资源，重新进入键盘应用选择 |
| `apps/nes/roms/` | NES 应用导入的 .nes 文件 |
| `packages/` | 设置的离线安装收件箱，放 .pgsapp 和配套 .pgslib；不会自动安装 |
| `documents/`、`downloads/` | 文档、下载和临时交换 |
| `media/pictures/`、`media/music/`、`media/videos/` | 图片、音乐、视频 |

共享对应 `/userdata/public`。应用偏好、存档、系统设置、缓存、备份仍在
`/userdata/pgs`，蓝牙和 Samba 的私有数据在 `/userdata/lib`。它们和交换文件
都不在共享中。出厂资源仍随应用放在系统盘，新增资源不会覆盖应用包。

启动时 `S06escreen-data` 只在真实的、可写的 userdata 分区上补齐目录。它将上表
三个导入目录分别绑定到 `/userdata/themes`、`/userdata/nes`、`/userdata/pgs/inbox`，
不复制文件。若某个旧入口已有文件，则保留旧目录并跳过该项映射；先备份，
手动将其内容合并到对应的新目录，确认旧入口已空后重启。新目录在首次刷入
新系统时会自动建立；已使用的用户盘不会自动补拷出厂文件。
