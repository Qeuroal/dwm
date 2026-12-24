# dwm - dynamic window manager
# See LICENSE file for copyright and license details.

include config.mk

.PHONY: all clean dist \
	install uninstall \
	prepare setup \
	prepare-dmenu dmenu \
	fonts deps productivity update_deps ud \
	help \
	gm gitmerge

SRC = drw.c dwm.c util.c
OBJ = ${SRC:.c=.o}

# Check the boot configuration only for setup and install.
ifneq ($(filter setup install,$(MAKECMDGOALS)),)
override HAS_DM := $(shell sh kit/display-manager.sh && echo yes || echo no)
endif
SESSION_FILE = $(DESTDIR)/usr/share/xsessions/dwm.desktop
SESSION_LAUNCHER = $(DESTDIR)$(PREFIX)/bin/dwm-session
SESSION_EXEC = s|^Exec=.*|Exec=$(PREFIX)/bin/dwm-session|

ifeq ($(wildcard .dwm-inputs),)
.PHONY: dwm
DMENU_VERSION = $(shell sed -n 's/^VERSION = //p' dmenu/config.mk)
all: dwm dmenu

dwm: prepare
	@test ! -d build || $(MAKE) -C build -f ../Makefile dwm

dmenu: prepare-dmenu
	@$(MAKE) -C build-dmenu all

prepare:
	bash kit/build.sh

prepare-dmenu:
	bash kit/build-dmenu.sh

else
# The submake reads the patched config.mk in build/.
.c.o:
	${CC} -c ${CFLAGS} $<

${OBJ}: config.h config.mk drw.h util.h
dwm.o: vanitygaps.c

config.h: config.def.h
	cp config.def.h $@

dwm: ${OBJ}
	${CC} -o $@ ${OBJ} ${LDFLAGS}
endif

clean:
	@if test -f build/.dwm-inputs && ! test -L build; then rm -rf build; fi
	@if test -f build-dmenu/.dmenu-inputs && ! test -L build-dmenu; then rm -rf build-dmenu; fi
	rm -f dwm-${VERSION}.tar.gz

dist:
	tar --exclude='*.orig' --transform='s,^,dwm-${VERSION}/,' -czf dwm-${VERSION}.tar.gz \
		LICENSE Makefile README README.md config.def.h config.mk dwm.1 drw.h util.h ${SRC} \
		dwm.png transient.c dwm.desktop dmenu kit dotfiles patch

install:
	@test -x build/dwm || { echo 'Run make first.' >&2; exit 1; }
	@test -x build-dmenu/dmenu || { echo 'Run make dmenu first.' >&2; exit 1; }
	install -Dm755 build/dwm "${DESTDIR}${PREFIX}/bin/dwm"
	install -Dm644 build/dwm.1 "${DESTDIR}${MANPREFIX}/man1/dwm.1"
	sed -i "s/VERSION/${VERSION}/g" "${DESTDIR}${MANPREFIX}/man1/dwm.1"
	install -Dm755 build-dmenu/dmenu "${DESTDIR}${PREFIX}/bin/dmenu"
	install -Dm755 build-dmenu/dmenu_path "${DESTDIR}${PREFIX}/bin/dmenu_path"
	install -Dm755 build-dmenu/dmenu_run "${DESTDIR}${PREFIX}/bin/dmenu_run"
	install -Dm755 build-dmenu/stest "${DESTDIR}${PREFIX}/bin/stest"
	install -Dm644 build-dmenu/dmenu.1 "${DESTDIR}${MANPREFIX}/man1/dmenu.1"
	install -Dm644 build-dmenu/stest.1 "${DESTDIR}${MANPREFIX}/man1/stest.1"
	sed -i "s/VERSION/${DMENU_VERSION}/g" \
		"${DESTDIR}${MANPREFIX}/man1/dmenu.1" "${DESTDIR}${MANPREFIX}/man1/stest.1"
ifeq ($(HAS_DM),yes)
	install -Dm755 kit/dwm-session "$(SESSION_LAUNCHER)"
	install -Dm644 dwm.desktop "$(SESSION_FILE)"
	sed -i '$(SESSION_EXEC)' "$(SESSION_FILE)"
endif

uninstall:
	rm -f "${DESTDIR}${PREFIX}/bin/dwm" "${DESTDIR}${MANPREFIX}/man1/dwm.1"
	rm -f "${DESTDIR}${PREFIX}/bin/dmenu" "${DESTDIR}${PREFIX}/bin/dmenu_path" \
		"${DESTDIR}${PREFIX}/bin/dmenu_run" "${DESTDIR}${PREFIX}/bin/stest" \
		"${DESTDIR}${MANPREFIX}/man1/dmenu.1" "${DESTDIR}${MANPREFIX}/man1/stest.1"
	@if sed '$(SESSION_EXEC)' dwm.desktop | cmp -s - "$(SESSION_FILE)"; then \
		rm -f "$(SESSION_FILE)"; \
	fi
	@if cmp -s kit/dwm-session "$(SESSION_LAUNCHER)"; then rm -f "$(SESSION_LAUNCHER)"; fi

# Keep sudo from running when GNU Make previews this recipe with -n.
SETUP_INSTALL = $(if $(DESTDIR),,sudo )$(MAKE) install

setup: all
	bash kit/configure.sh $(HAS_DM)
	$(SETUP_INSTALL)

help:
	@printf '%s\n' \
		'用法  make <目标> [变量=值]' \
		'' \
		'首次使用建议' \
		'  1. 首次安装先运行 make deps. 缺少 yay 时会跳过 AUR 包.' \
		'  2. 运行 make setup 编译、配置并安装.' \
		'  3. 按需运行 make productivity 安装桌面应用.'
	@printf '\n%s\n' '依赖与桌面应用'
	@printf '  %-20s %s\n' \
		'deps' '安装编译工具、X11、桌面组件、音频和字体' \
		'fonts' '只安装字体' \
		'productivity' '安装常用桌面应用, 如截图工具、文件管理器和 WPS'
	@printf '\n%s\n' '项目配置'
	@printf '  %-20s %s\n' \
		'prepare' '在 build/ 中准备源码并应用补丁' \
		'prepare-dmenu' '在 build-dmenu/ 中准备 dmenu 源码并应用补丁' \
		'dmenu' '编译 build-dmenu/ 中的 dmenu' \
		'setup' '编译成功后配置用户环境, 再执行 sudo make install'
	@printf '\n%s\n' 'dwm 自带目标'
	@printf '  %-20s %s\n' \
		'clean' '删除编译产物和源码压缩包' \
		'install' '安装已编译的 dwm、dmenu、手册页和适用的登录入口' \
		'uninstall' '卸载 dwm、dmenu、手册页和本项目的登录入口'
	@printf '\n%s\n' '维护'
	@printf '  %-20s %s\n' \
		'update_deps (ud)' '更新已安装的 Clash Verge 服务' \
		'gitmerge (gm)' '将 dev 合并到 master 并推送, 可用 GITMERGE_INFO 补充合并说明'
	@printf '\n%s\n' '帮助'
	@printf '  %-20s %s\n' 'help' '显示此帮助'

fonts:
	@test -f /etc/arch-release || { printf 'make fonts/deps supports Arch Linux only\n' >&2; exit 1; }
	sudo pacman -S --needed ttf-jetbrains-mono-nerd noto-fonts-emoji
	@if command -v yay >/dev/null 2>&1; then \
		yay -S --needed ttf-lxgw-wenkai; \
	else \
		printf '未安装 yay，跳过 AUR 字体 ttf-lxgw-wenkai。\n' >&2; \
	fi

deps: fonts
	sudo pacman -S --needed \
		gcc make patch git libx11 libxft libxinerama libxrender \
		xorg-server xorg-xinit ghostty \
		picom feh xorg-xsetroot xorg-xinput xorg-xrandr arandr \
		acpi bc iproute2 alsa-utils libpulse bluez bluez-utils brightnessctl libnotify dunst \
		network-manager-applet xfce4-power-manager \
		python-pip usbutils xclip slock \
		pipewire pipewire-audio pipewire-pulse pipewire-alsa wireplumber

productivity:
	@test -f /etc/arch-release || { printf '此目标需要 Arch Linux 或 Manjaro.\n' >&2; exit 1; }
	sudo pacman -S --needed thunar
	sudo pacman -S --needed flameshot
	@set -e; . /etc/os-release; if [ "$$ID" = arch ]; then \
		sudo pacman -S --needed zotero; \
		sudo pacman -S --needed pandoc; \
	fi
	sudo pacman -S --needed rsync
	sudo pacman -S --needed openssh
	sudo pacman -S --needed netcat
	sudo pacman -S --needed wget
	@set -e; if command -v yay >/dev/null 2>&1; then \
		yay -S --needed clash-verge-rev-bin; \
		yay -S --needed mailmaster-bin; \
		yay -S --needed wps-office-cn wps-office-mui-zh-cn; \
	else \
		printf '未安装 yay，跳过 AUR 桌面应用。\n' >&2; \
	fi

update_deps:
	@if command -v clash-verge-service-install >/dev/null 2>&1; then \
		printf '更新 Clash Verge 服务...\n'; \
		sudo clash-verge-service-install; \
	else \
		printf '未安装 Clash Verge 服务安装器，跳过。\n'; \
	fi

ud: update_deps

GITMERGE_INFO ?=
MERGE_MSG = merge dev$(if $(GITMERGE_INFO), ($(GITMERGE_INFO)))
MASTER_WT = $(shell git worktree list --porcelain | awk '/^worktree / {p=substr($$0,10)} /^branch refs\/heads\/master$$/ {print p; exit}')
ifneq ($(filter gm gitmerge,$(MAKECMDGOALS)),)
gm gitmerge:
ifneq ($(MASTER_WT),)
	@git -C "$(MASTER_WT)" pull --ff-only
	@git -C "$(MASTER_WT)" merge --no-ff -m "$(MERGE_MSG)" dev
	@git -C "$(MASTER_WT)" push
else
	@git switch master && \
		git pull --ff-only && \
		git merge --no-ff -m "$(MERGE_MSG)" dev && \
		git push && \
		git switch dev
endif
endif

