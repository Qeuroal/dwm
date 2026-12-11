# dwm

基于 X11 的动态窗口管理器, 包含多布局、窗口规则、状态栏和桌面启动脚本.

## 安装

### 安装依赖

在 Arch Linux 下先准备 `make`. 运行 `make help` 查看安装顺序, 然后执行:

```sh
make deps
```

该目标安装编译工具、X11、终端、菜单、桌面组件、字体和音频后端.
`make deps` 和 `make fonts` 通过 `yay` 从 AUR 安装霞鹜文楷. 缺少 `yay` 时会提示并跳过该字体, 继续安装官方仓库的软件包.

`make fonts` 和 `make deps` 都会安装 `noto-fonts-emoji`.

只安装字体:

```sh
make fonts
```

主要依赖:

| 用途 | 软件包 |
| --- | --- |
| 编译 | gcc、make、patch、git、libx11、libxft、libxinerama、libxrender |
| X11 与启动 | xorg-server、xorg-xinit、dmenu、ghostty |
| 合成、壁纸和通知 | picom、feh、libnotify、dunst |
| 状态栏与硬件控制 | xorg-xsetroot、acpi、bc、iproute2、alsa-utils、brightnessctl、xorg-xinput、xorg-xrandr |
| 图形化配置显示器布局 | arandr |
| 音量与蓝牙 | pipewire、pipewire-audio、pipewire-pulse、pipewire-alsa、wireplumber、libpulse、bluez、bluez-utils |
| 网络和电源管理 | network-manager-applet、xfce4-power-manager |
| 通用工具 | python-pip、usbutils、xclip |
| 锁屏 | slock |

`make deps` 只安装软件包, 不启用服务或安装 dwm.

### 应用补丁并编译

**先保存工作区改动及需要保留的未跟踪文件.**
`make prepare` 会执行 `git restore .` 和 `git clean -fd`.

```sh
make setup
```

`make setup` 依次执行 `make prepare`、`make clean` 和 `sudo make install`.

`make prepare` 按 `patch/`、`patch/after/`、`patch/custom/` 的顺序应用补丁, 并建立桌面配置链接.
安装路径在 [config.mk](config.mk) 中设置, 默认是 `/usr/local`.

### 启动

`make prepare` 会在 `~/.xinitrc` 缺少 `exec dwm` 时自动追加启动行. 手动配置 X11 会话时, 将窗口管理器启动行设为以下命令.

```sh
exec dwm
```

然后通过 `startx` 启动 X11 会话. 连接指定 X11 显示时, 设置 `DISPLAY`.

## 配置

- [patch/custom/qrl_config_dwm.diff](patch/custom/qrl_config_dwm.diff): 字体、快捷键、布局及窗口规则.
- [kit/autostart_apps.list](kit/autostart_apps.list): 随 `startx` 启动的桌面程序. 每行格式为 `启动环境@@程序@@参数`, 空字段保留分隔符. 例如 `@@wechat@@`、`@@flameshot@@gui` 或 `env --default-signal=CHLD@@clash-verge@@`. 前两个 `@@` 是分隔符, 后面的内容全部是参数. 启动环境和参数各自用空白分隔词项. 找不到程序时跳过该行, 保存后在下次 `startx` 时生效.
- [kit/profiles/status_config](kit/profiles/status_config): 状态栏显示项目.
- [kit/profiles/picom.conf](kit/profiles/picom.conf): 透明、阴影和圆角.
- [kit/profiles/dunst/dunstrc](kit/profiles/dunst/dunstrc): 通知样式.
- [kit/profiles/gtk-3.0/settings.ini](kit/profiles/gtk-3.0/settings.ini) 和 [GTK4 配置](kit/profiles/gtk-4.0/settings.ini): GTK 字体.

dwm 使用编译期配置. 修改生成的 `config.h` 后需重新编译. 需要长期保留的定制应写入自定义补丁.

构建脚本建立以下链接:

| 入口 | 项目内目标 |
| --- | --- |
| `~/.dwm/autostart.sh` | `kit/autostart.sh` |
| `~/.dwm/kit` | `kit/` |
| `~/.dwm/status_config` | `kit/profiles/status_config` |
| `~/.config/dunst` | `kit/profiles/dunst/` |
| `~/.config/gtk-3.0` | `kit/profiles/gtk-3.0/` |
| `~/.config/gtk-4.0` | `kit/profiles/gtk-4.0/` |
| `~/.config/flameshot/flameshot.ini` | `kit/profiles/flameshot/flameshot.ini` (已有普通文件先备份为 `flameshot.ini.bak`) |
| `~/.xprofile` | `dotfiles/.xprofile` (文件存在时) |

将壁纸放到 `~/.dwm/pictures/`. 显示器布局脚本和亮度脚本中的输出接口、背光设备名需按硬件调整, 可用 `xrandr` 和 `brightnessctl --list` 查询.

登录时根据 `xrandr --query` 中已连接的输出数量选择屏幕布局, 包含内置屏幕. 已连接但尚未启用的输出也会计入:

| 已连接屏幕数 | 布局脚本 |
| --- | --- |
| 1 | `~/.screenlayout/single.sh` |
| 2 | `~/.screenlayout/dual.sh` |
| 3 | `~/.screenlayout/triple.sh` |

布局脚本需自行保存到上述路径. 脚本不存在、检测失败或数量超出 1–3 时, 会报告错误并保留当前布局.
插拔屏幕后可手动重新检测. 此处不启动后台热插拔监测程序:

```sh
sh ~/.dwm/kit/tools/apply-screen-layout.sh
```

picom 配置使用 `rules` 语法, 需要支持该语法的 picom.
圆角仅应用于有边框、受管理、非全屏的普通窗口. 单窗口或单片布局去掉边框时没有圆角.
通知由 dunst 显示, libnotify 仅提供发送工具.

## 字体和输入法

| 字体 | 安装方式或用途 |
| --- | --- |
| JetBrainsMonoNL Nerd Font | 带图标的等宽编程字体 |
| Noto Color Emoji | 彩色表情字体 (含国旗) |
| LXGW WenKai Mono | 等宽中文楷体 |
| Noto Sans SC | 自行安装同名字体, 或调整 dwm、dunst 中的字体配置 |
| Microsoft YaHei | GTK 配置指定的字体. 自行准备该字体, 或替换为已安装的字体 |

安装后刷新缓存并确认名称匹配:

```sh
fc-cache -f
fc-match 'JetbrainsMonoNL Nerd Font'
fc-match 'LXGW WenKai Mono'
fc-match 'Noto Sans SC'
fc-match 'Microsoft YaHei'
```

输入法可使用 `fcitx5`、`fcitx5-rime`、`fcitx5-gtk`、`fcitx5-qt` 和 `fcitx5-configtool`, 按需安装.
[dotfiles/.xprofile](dotfiles/.xprofile) 设置输入法环境变量. Rime 词库和方案单独配置.
fcitx5 由 `kit/autostart.sh` 启动, 已运行时跳过. 无需在 `~/.xinitrc` 中重复启动.

## 音频和蓝牙

`make deps` 安装 PipeWire 音频组件. WirePlumber 管理设备和路由, `pipewire-pulse` 提供 PulseAudio 兼容接口. 音量键和状态栏通过 `pactl` 控制默认输出, 支持扬声器和蓝牙耳机.

从原生 PulseAudio 迁移时, 先移除 `pulseaudio-bluetooth`、`pulseaudio-jack` (若已安装),
安装 `pipewire-pulse` 时确认替换 `pulseaudio`. 保留 `libpulse`, 它是 `pactl` 和应用需要的客户端库.

迁移后禁止原生 PulseAudio 再次启动:

```sh
systemctl --user mask --now pulseaudio.socket pulseaudio.service
```

如果已有 `~/.config/wireplumber/wireplumber.conf.d/51-pulseaudio-bluetooth.conf`,
先备份并移走它. 该旧配置会禁用蓝牙和 ALSA 设备, 与统一音频方案冲突.

启用用户服务:

```sh
systemctl --user enable --now pipewire.socket pipewire-pulse.socket wireplumber.service
systemctl --user restart wireplumber
```

使用蓝牙时还需启用系统服务:

```sh
sudo systemctl enable --now bluetooth.service
```

查看输出设备、音量和静音状态:

```sh
pactl list short sinks
pactl get-default-sink
pactl get-sink-volume @DEFAULT_SINK@
pactl get-sink-mute @DEFAULT_SINK@
```

## 可选工具

- `xorg-xprop`、`xorg-xev`: 查询窗口属性和按键事件.
- `screenkey`: 显示按键, 供 `kit/tools/sck-tog.sh` 使用.

`mailsync` 是邮件同步脚本调用的外部命令. 使用该功能时需另行提供, 不使用时可关闭相应自启动项.

### 桌面应用

运行 `make productivity` 批量安装下列软件. 缺少 `yay` 时会提示并跳过表中的 AUR 软件包.

按需选择软件包. 官方仓库使用 `sudo pacman -S --needed 包名`, AUR 使用 `yay -S --needed 包名`.

| 用途 | 软件包 | 来源 |
| --- | --- | --- |
| 文件管理 | `thunar` | 官方仓库 |
| 截图 | `flameshot` | 官方仓库 |
| 文献管理 | `zotero` | 官方仓库 |
| 文档格式转换 | `pandoc` | 官方仓库 |
| 文件同步 | `rsync` | 官方仓库 |
| SSH 远程登录 | `openssh` | 官方仓库 |
| 网络连接工具 `nc` | `netcat` | 官方仓库 |
| 文件下载 | `wget` | 官方仓库 |
| 代理客户端 | `clash-verge-rev-bin` | AUR |
| 网易邮箱大师 | `mailmaster-bin` | AUR |
| WPS Office 中文版 | `wps-office-cn`、`wps-office-mui-zh-cn` | AUR |

应用自定义补丁并重启 dwm 后, 按 `Super+Ctrl+Shift+S` 启动 Flameshot 框选截图. 选区内按 `Ctrl+C` 复制, 按 `Ctrl+S` 保存.

Clash Verge 安装后, 可运行 `make update_deps` 或 `make ud` 更新其服务. 该命令调用 Clash Verge 的服务安装器, 需要 sudo 权限, 代理可能短暂中断. 缺少服务安装器时会自动跳过.

### NVIDIA 显卡驱动

使用 Arch 默认 `linux` 内核, 且显卡支持 NVIDIA 开源内核模块时, 可安装 `nvidia-open`、`nvidia-utils` 和 `nvidia-settings`.
需要运行 32 位程序时, 启用 `multilib` 仓库并安装 `lib32-nvidia-utils`.
其他内核或显卡型号的驱动选择见 [ArchWiki NVIDIA](https://wiki.archlinux.org/title/NVIDIA).
