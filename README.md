# dwm

基于 X11 的动态窗口管理器, 包含多布局、窗口规则、状态栏和桌面启动脚本.

## 安装

### 安装依赖

在 Arch Linux 或 Manjaro 下先准备 `make`. 运行 `make help` 查看安装顺序, 然后执行:

```sh
make deps
```

该目标安装编译工具、X11、终端、桌面组件、字体和音频后端.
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
| X11 与启动 | xorg-server、xorg-xinit、ghostty |
| 合成、壁纸和通知 | picom、feh、libnotify、dunst |
| 状态栏与硬件控制 | xorg-xsetroot、acpi、bc、iproute2、alsa-utils、brightnessctl、xorg-xinput、xorg-xrandr |
| 图形化配置显示器布局 | arandr |
| 音量与蓝牙 | pipewire、pipewire-audio、pipewire-pulse、pipewire-alsa、wireplumber、libpulse、bluez、bluez-utils |
| 网络和电源管理 | network-manager-applet、xfce4-power-manager |
| 通用工具 | python-pip、usbutils、xclip |
| 锁屏 | slock |

`make deps` 只安装软件包, 不启用服务或安装 dwm 和 dmenu.

### 构建与安装

从 Git 克隆的工作区可以一起安装 dwm 和 dmenu. 使用 `make dist` 生成的源码包时, 请直接按[源码包安装说明](#从源码包安装-dwm)操作.

#### 从 Git 工作区安装

安装依赖后, 在仓库根目录以普通用户运行以下命令. 只有系统安装阶段需要 sudo.

```sh
make setup
```

`make`、`make dmenu`、`make setup` 和 `make setup-dmenu` 在 [dmenu 子模块](#dmenu) 尚未初始化时自动拉取 dwm 记录的提交. 首次拉取需要能访问子模块仓库. 已初始化时直接使用本地源码, 保留当前版本和本地修改.

`make setup` 在 dwm 和 dmenu 都编译成功后执行 [kit/configure.sh](kit/configure.sh) 配置 dwm 会话, 再调用 `sudo make install` 安装两者. 拉取、打补丁或编译失败时, 不进入配置和安装阶段.

`make setup` 和 `make setup-dwm` 保留现有应用配置及其软链接. 如需同时采用仓库的个人偏好, 运行 `make setup && make setup-confs`.

| 操作 | 两个项目 | 仅 dwm | 仅 dmenu |
| --- | --- | --- | --- |
| 编译 | `make` | `make dwm` | `make dmenu` |
| 一键部署 | `make setup` | `make setup-dwm` | `make setup-dmenu` |
| 安装已有构建产物 | `sudo make install` | `sudo make install-dwm` | `sudo make install-dmenu` |
| 卸载 | `sudo make uninstall` | `sudo make uninstall-dwm` | `sudo make uninstall-dmenu` |
| 清理构建产物 | `make clean` | `make clean-dwm` | `make clean-dmenu` |

- `make` 只编译, 不配置用户环境或安装程序. 只需编译 dwm 时运行 `make dwm`, 无需下载 dmenu.
- 以普通用户运行一键部署命令. `make setup-dwm` 编译 dwm、配置当前用户并安装 dwm, 无需 dmenu 子模块. `make setup-dmenu` 只编译和安装 dmenu, 不运行 dwm 的用户配置脚本.
- `make prepare` 在临时目录中复制 dwm 源码, 依次应用 `patch/`、`patch/after/`、`patch/custom/` 的补丁. 全部成功后才替换项目生成的 `build/`. dmenu 由子模块自己的 Makefile 编译到 `dmenu/build/`.
- 安装前请先编译. `make install` 在写入前检查两个项目的安装文件, 不自动重新编译. 更新源码、补丁或子模块后需重新编译安装.
- 默认安装前缀为 `/usr/local`. 两个项目共用根目录的 `PREFIX`、`MANPREFIX` 和 `DESTDIR`. 在仓库根目录运行 `make install DESTDIR=stage PREFIX=/usr` 可将两者暂存到 `stage/`, 不配置用户环境.
- 清理命令删除对应项目的构建产物和源码归档, 保留已安装的程序. 未初始化子模块时, `make clean` 跳过 dmenu.
- 卸载保留用户配置和备份. dwm 仅移除内容与本项目一致的会话文件及转发脚本.

旧版若已在仓库根目录应用补丁, 请先核对并保存自己的改动, 从未打补丁的源文件开始构建. 构建脚本不会还原 Git 工作区或清理未跟踪文件.

#### 从源码包安装 dwm

`make dist` 只打包 dwm, 不含 Git 元数据和 dmenu 子模块. 解压后进入源码目录, 使用独立目标编译和安装 dwm.

```sh
make dwm
sudo make install-dwm
```

以上两步保留现有用户配置. 在 Arch Linux 或 Manjaro 上, 如需同时配置登录会话, 可以改用 `make setup-dwm` 一步完成. 用户配置会链接到解压目录, 请保留该目录. 默认的 `make` 和 `make setup` 需要 dmenu 子模块. 如需使用 `Super + P`, 请另行安装支持匹配高亮的 [dmenu](https://github.com/Qeuroal/dmenu).

### 启动

两种入口都调用 [kit/start-dwm.sh](kit/start-dwm.sh). 移动仓库后需重新配置.

图形登录菜单调用 [dwm-session](kit/dwm-session), 默认安装在 `/usr/local/bin/dwm-session`. 它在登录时执行当前用户的 `$HOME/.dwm/start-dwm.sh`. 使用自动配置时, 每位用户都需以自己的账号运行一次 `make setup` 或 `make setup-dwm`. 直接使用 `startx` 时无需经过转发脚本.

系统安装不需要预先配置用户主目录. `PREFIX` 决定菜单里的启动路径, `DESTDIR` 仅用于暂存安装文件. 是否安装图形入口取决于构建主机的登录管理器配置.

若旧版登录时报错 `~/.dwm/start-dwm.sh: 没有那个文件或目录`, 在源码根目录以普通用户重新执行 `make setup-dwm`, 再注销并选择 dwm.

| 本机环境 | 登录菜单 | `~/.xinitrc` |
| --- | --- | --- |
| Arch, 已启用图形登录 | 增加 dwm | 配置 startx |
| Manjaro, 已启用图形登录 | 增加 dwm | 原样保留 |
| Arch 或 Manjaro, 未启用或未识别图形登录 | 不安装会话文件 | 配置 startx |

[kit/display-manager.sh](kit/display-manager.sh) 检查开机配置. 默认目标为 `graphical.target`, 且 `display-manager.service` 指向已启用的 LightDM、SDDM、LXDM 或 GDM 服务时, 还会检查对应程序是否可执行 (GDM 检查 X11 会话助手). 全部满足才安装 `/usr/share/xsessions/dwm.desktop`. 仅安装软件包或手动启动服务不会触发安装.

脚本不启用登录管理器, 不更改默认桌面. 禁用服务后再次安装会保留原有会话文件. 在本机 Manjaro 的 LightDM GTK 登录界面, 注销后点底部语言和辅助功能之间的会话图标, 选择 dwm 或 XFCE.

配置 startx 时, 若文件不存在则创建. 若唯一的 exec 命令是单独一行 `exec dwm`, 先备份再将该行替换为 `exec "$HOME/.dwm/start-dwm.sh"`. 保留其他桌面、软链接及复杂启动配置. 保留原配置时, 可从空闲 TTY 单独启动 dwm.

```sh
startx "$HOME/.dwm/start-dwm.sh"
```

直接启动时由启动脚本加载用户的 `~/.xprofile`. 图形登录时检查 LightDM 配置指定的会话脚本或其他受支持管理器的默认 Xsession 脚本. 若识别到直接加载 `~/.xprofile` 的命令, 则跳过这一步. 间接调用或条件分支可能导致误判.

随后加载仓库的 [dotfiles/.xprofile](dotfiles/.xprofile), 通过 `DWM_PROFILE_LOADED` 防止重复执行. 旧的 `~/.xprofile` 仅在它是指向本仓库该文件的软链接时移除.

## 配置

- [patch/custom/qrl_config_dwm.diff](patch/custom/qrl_config_dwm.diff): 字体、快捷键、布局及窗口规则.
- [kit/autostart_apps.list](kit/autostart_apps.list): `kit/autostart.sh` 启动的桌面程序.
  每行格式为 `启动环境@@程序@@参数`, 空字段保留分隔符.
  例如 `@@wechat@@`、`@@flameshot@@gui` 或 `env --default-signal=CHLD@@clash-verge@@`.
  前两个 `@@` 是分隔符, 后面的内容全部是参数. 启动环境和参数各自用空白分隔词项. 找不到程序时跳过该行, 保存后在下次执行该脚本时生效.
- [kit/profiles/status_config](kit/profiles/status_config): 状态栏显示项目.
- [kit/profiles/picom.conf](kit/profiles/picom.conf): 透明、阴影和圆角.
- [kit/profiles/dunst/dunstrc](kit/profiles/dunst/dunstrc): 通知样式.
- [kit/profiles/gtk-3.0/settings.ini](kit/profiles/gtk-3.0/settings.ini) 和 [GTK4 配置](kit/profiles/gtk-4.0/settings.ini): GTK 字体.

dwm 使用编译期配置. 修改生成的 `build/config.h` 后需重新编译. 需要长期保留的定制应写入自定义补丁.

配置脚本建立以下链接. 设置了 `XDG_CONFIG_HOME` 时用它代替 `~/.config`.

- 每次建立链接前检查配置源. 来源缺失时脚本报错退出, 对应目标保持原样, 已完成的链接保留.
- 已有文件和目录移至同级的 `原名.bak.YYYYMMDD-HHMMSS`, 使用本地时间. 同秒重名时追加 `.1`、`.2` 等序号.
- 正确的软链接保持原样. 指向其他位置或已失效的软链接直接替换, 不备份, 原链接指向的文件保持不变.
- 恢复时先确认并移开对应软链接, 再将备份改回原名.

`make setup` 和 `make setup-dwm` 建立以下会话链接.

| 入口 | 项目内目标 |
| --- | --- |
| `~/.dwm/start-dwm.sh` | `kit/start-dwm.sh` |
| `~/.dwm/autostart.sh` | `kit/autostart.sh` |
| `~/.dwm/kit` | `kit/` |
| `~/.dwm/status_config` | `kit/profiles/status_config` |
| `~/.dwm/xprofile` | `dotfiles/.xprofile` |

dwm 先在 `$XDG_DATA_HOME/dwm/` 查找自启动脚本. 变量为空或未设置时, 首选目录为 `~/.local/share/dwm/`.
只有首选目录不存在或不是目录时, 才使用 `~/.dwm/`. 空目录也会阻止回退.
dwm 等待可执行的 `autostart_blocking.sh` 结束后, 再在后台启动同一目录下可执行的 `autostart.sh`.
若首选目录存在但缺少可执行的 `autostart.sh`, 会话配置脚本会提示, 并保留该目录的内容.

以普通用户运行 `make setup-confs` 可单独建立以下个人配置链接. 此命令无需 dmenu 或 sudo, 不编译、安装程序或修改系统级 X11 配置.
这些偏好在 XFCE 等其他桌面也可能生效. `mimeapps.list` 包含文本、浏览器、PDF 等应用关联. 通过软链接编辑会修改仓库中的文件.

| 入口 | 项目内目标 |
| --- | --- |
| `~/.config/dunst` | `kit/profiles/dunst/` |
| `~/.config/gtk-3.0` | `kit/profiles/gtk-3.0/` |
| `~/.config/gtk-4.0` | `kit/profiles/gtk-4.0/` |
| `~/.config/flameshot/flameshot.ini` | `kit/profiles/flameshot/flameshot.ini` |
| `~/.config/mimeapps.list` | [kit/profiles/mimeapps.list](kit/profiles/mimeapps.list) |

在 dwm 终端中, 推荐用 `gio open './file name.yaml'` 按默认应用打开文件, 与 Thunar 双击使用相同的 GIO 关联.
`xdg-open` 的通用模式可能直接运行 Neovim 而不新建终端. 通过 `mimeopen` 启动时, 若未设置 `TERMINAL` 且缺少 `xterm`, 文件可能无法打开.

个人配置将 C 源文件和 GIO 识别为 `application/x-zerosize` 的零字节文件交给 Neovim.
空 Markdown、PDF 或图片也可能按此规则打开. 写入内容后按实际类型选择程序, 例如 Markdown 优先使用 Typora.

将壁纸放到 `~/.dwm/pictures/`, 也可以将该目录链接到已有的图片目录.
仓库的自启动脚本在登录时随机换图, 之后每 10 分钟更换一次.
每个 dwm 进程通过 `DWM_PID` 启动独立的换图任务, dwm 退出后对应任务自动结束.

从旧版升级时, 运行 `make setup` 并重新登录 dwm. 未收到 `DWM_PID` 时仅换图一次.

显示器布局脚本和亮度脚本中的输出接口、背光设备名需按硬件调整, 可用 `xrandr` 和 `brightnessctl --list` 查询.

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

## Git 子模块

在 dwm 的 Git 工作区根目录执行以下命令. 它们只管理源码版本, 不编译或安装程序.

| 命令 | 作用 | 联网 |
| --- | --- | --- |
| `make sub-status` | 查看各子模块的锁定版本、当前版本和本地修改 | 否 |
| `make sub-update` | 初始化子模块并同步到各自父仓库暂存区记录的提交 | 按需 |
| `make sub-upgrade` | 按升级前各级 `.gitmodules` 指定的分支升级子模块 | 是 |

状态输出中的 `-` 表示尚未初始化, `+` 表示当前版本与锁定版本不同. 后两个命令均可首次初始化子模块. 切换前会检查所有已检出的子模块. 如果有已暂存、未暂存或未跟踪的文件改动, 整个操作会停止.

### 维护者升级子模块

每个子模块的升级分支由其父仓库的 `.gitmodules` 中对应的 `branch` 指定. 例如 dmenu 跟踪 `dev`, 其他子模块可以跟踪 `main` 或 `release`.
未指定分支时使用 `origin` 的默认分支. 指定的分支不存在时, 升级会报错并停止.

1. 运行 `make sub-upgrade`. 命令只初始化缺失的子模块, 等所有目标分支获取成功后再切换版本. 获取失败时已有模块保留原版本, 新初始化的模块保留锁定版本.
2. 运行 `make sub-status` 对比版本, 分别编译和验证需要更新的模块.
3. 验证通过后在对应父仓库暂存并提交新引用. 例如更新 dmenu 时, 在 dwm 根目录运行 `git add dmenu`.

暂存前可运行 `make sub-update` 恢复原锁定版本. 暂存新引用后, 该命令会使用新的暂存版本. 如果已安装试用版本, 回退源码后还需重新编译安装.

三个命令都会递归处理嵌套子模块. 升级只读取切换前的配置. 如果父模块的新版本将子模块的分支从 `main` 改为 `release`, 本次仍使用 `main`.
检查父模块的新配置后, 再运行一次 `make sub-upgrade` 即可按 `release` 升级.

## dmenu

[dmenu](https://github.com/Qeuroal/dmenu) 独立维护. 子模块 `dmenu/` 和单独克隆的 `../dmenu/` 是两个工作区.
dwm 通过子模块固定源码版本, 从根目录调用其 Makefile. 只构建、安装或卸载 dwm 时无需初始化子模块.

更新 dwm 后, 可以先同步所有子模块, 再单独部署 dmenu.

```sh
make sub-update
make setup-dmenu
```

`Super + P` 从 PATH 调用 `dmenu_run`. [dwm 配置](patch/custom/qrl_config_dwm.diff) 传入当前显示器、字体和配色. 选中项使用红底、黑字和黄色匹配字符. 直接运行 `dmenu_run` 使用 dmenu 自身的默认值.

使用带模糊匹配和高亮补丁的版本. 仅支持上游参数的 dmenu 无法识别 `-nhb`、`-nhf`、`-shb` 和 `-shf`.

## 窗口管理与边框

### 窗口管理例外

[自定义补丁](patch/custom/qrl_config_dwm.diff) 中的 `unmanagedrules` 按顺序匹配, 同一行的条件需全部满足.
以下窗口由应用自行管理, 不参与平铺和标签切换, dwm 不添加边框, 也不能用 dwm 快捷键移动或关闭它们.

| 应用 | 匹配条件 |
| --- | --- |
| 所有应用 | 类型为 `POPUP_MENU` 或 `DROPDOWN_MENU` |
| 所有应用 | 非模态 `UTILITY` 窗口, 同时带有 `_KDE_NET_WM_WINDOW_TYPE_OVERRIDE` 类型, 且父窗口是受管理的模态窗口 |
| WPS 文字 | 类名、实例名和标题均为 `wps`, 类型为 `NORMAL`, 带有 `ABOVE` 状态且明确拒绝键盘输入 |
| WPS Office | 类名和实例名均为 `wpsoffice`, 类型为 `SPLASH` |

以下规则设置了 `input_geometry`. 若未命中更早的规则, 仅当窗口通过 `WM_HINTS` 明确拒绝输入时才跳过管理.
允许输入或未声明输入偏好的窗口由 dwm 作为浮动窗口管理, 沿用应用请求的位置和大小, 可随标签切换.

| 应用 | 匹配条件 |
| --- | --- |
| 腾讯会议 | 类名为 `wemeetapp` |
| WPS 文字、表格 | 类名和实例名均为 `wps` 或均为 `et`, 且带有 `SKIP_TASKBAR` 状态 |
| WPS 演示 | 类名和实例名均为 `wpp`, 且带有 `_KDE_NET_WM_WINDOW_TYPE_OVERRIDE` 类型 |
| Zotero | 类名为 `Zotero`, 实例名为 `Alert`, 类型为 `NORMAL` |
| 微信 | 类名和实例名均为 `wechat`, 类型为 `UTILITY` |

应用自行设置 X11 `override_redirect` 的窗口也会跳过常规管理.

如果窗口无法正常关闭, 运行 `xkill` 后点击目标窗口. 这可能会终止整个应用, 导致未保存的数据丢失.

### 受 dwm 管理但不画边框的窗口

| 窗口或布局 | 无边框条件 |
| --- | --- |
| Flameshot 贴图 | 接管时窗口标题为 `flameshot-pin` |
| 全屏窗口 | 处于全屏状态 |
| 平铺布局 | 当前显示器的可见窗口中只有一个参与平铺, 该窗口隐藏边框 |
| 单片布局 (monocle) | 所有参与平铺的窗口隐藏边框 |

浮动窗口不适用最后两条布局规则. 系统托盘图标由托盘单独管理, 边框宽度也为零.

## 系统托盘

dwm 使用 XEmbed 托盘. 仅支持 StatusNotifierItem (SNI) 的应用无法直接显示托盘图标.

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
`kit/autostart.sh` 找到 `fcitx5` 命令时会执行 `fcitx5 -d` 请求后台启动. 无需在 `~/.xinitrc` 中重复启动.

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

运行 `make productivity` 批量安装下列软件. 仅在 `/etc/os-release` 中 `ID=arch` 时安装 Zotero 和 Pandoc. Manjaro 跳过这两项, 继续安装其他软件. 缺少 `yay` 时会提示并跳过表中的 AUR 软件包.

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
