# dwm - dynamic window manager
# See LICENSE file for copyright and license details.

include config.mk

.PHONY: all clean dist \
	install uninstall \
	prepare setup \
	fonts deps productivity update_deps ud \
	help \
	gm gitmerge

SRC = drw.c dwm.c util.c
OBJ = ${SRC:.c=.o}

all: dwm

.c.o:
	${CC} -c ${CFLAGS} $<

${OBJ}: config.h config.mk

config.h:
	cp config.def.h $@

dwm: ${OBJ}
	${CC} -o $@ ${OBJ} ${LDFLAGS}

clean:
	rm -f dwm ${OBJ} dwm-${VERSION}.tar.gz

dist: clean
	mkdir -p dwm-${VERSION}
	cp -R LICENSE Makefile README config.def.h config.mk\
		dwm.1 drw.h util.h ${SRC} dwm.png transient.c dwm-${VERSION}
	tar -cf dwm-${VERSION}.tar dwm-${VERSION}
	gzip dwm-${VERSION}.tar
	rm -rf dwm-${VERSION}

install: all
	mkdir -p ${DESTDIR}${PREFIX}/bin
	cp -f dwm ${DESTDIR}${PREFIX}/bin
	chmod 755 ${DESTDIR}${PREFIX}/bin/dwm
	mkdir -p ${DESTDIR}${MANPREFIX}/man1
	sed "s/VERSION/${VERSION}/g" < dwm.1 > ${DESTDIR}${MANPREFIX}/man1/dwm.1
	chmod 644 ${DESTDIR}${MANPREFIX}/man1/dwm.1

uninstall:
	rm -f ${DESTDIR}${PREFIX}/bin/dwm\
		${DESTDIR}${MANPREFIX}/man1/dwm.1

prepare:
	bash ./kit/build.sh

# Keep sudo from running when GNU Make previews this recipe with -n.
SETUP_INSTALL = sudo $(MAKE) install

setup:
	$(MAKE) prepare
	$(MAKE) clean
	$(SETUP_INSTALL)

help:
	@printf '%s\n' \
		'用法  make <目标> [变量=值]' \
		'' \
		'首次使用建议' \
		'  1. 首次安装先运行 make deps. 缺少 yay 时会跳过 AUR 包.' \
		'  2. 提交或备份需要保留的改动和文件, 再运行 make setup.' \
		'  3. 按需运行 make productivity 安装桌面应用.'
	@printf '\n%s\n' '依赖与桌面应用'
	@printf '  %-20s %s\n' \
		'deps' '安装编译工具、X11、桌面组件、音频和字体' \
		'fonts' '只安装字体' \
		'productivity' '安装常用桌面应用, 如截图工具、文件管理器和 WPS'
	@printf '\n%s\n' '项目配置'
	@printf '  %-20s %s\n' \
		'prepare' '清理工作区、应用补丁和链接配置. 会丢弃未暂存改动并删除未忽略的未跟踪文件' \
		'setup' '依次执行 prepare、clean 和 sudo make install'
	@printf '\n%s\n' 'dwm 自带目标'
	@printf '  %-20s %s\n' \
		'clean' '删除编译产物和源码压缩包' \
		'install' '编译并安装 dwm 和手册页' \
		'uninstall' '卸载 dwm 和手册页'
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
		xorg-server xorg-xinit dmenu ghostty \
		picom feh xorg-xsetroot xorg-xinput xorg-xrandr arandr \
		acpi bc iproute2 alsa-utils libpulse bluez bluez-utils brightnessctl libnotify dunst \
		network-manager-applet xfce4-power-manager \
		python-pip usbutils xclip slock \
		pipewire pipewire-audio pipewire-pulse pipewire-alsa wireplumber

productivity:
	@test -f /etc/arch-release || { printf '此目标仅支持 Arch Linux。\n' >&2; exit 1; }
	sudo pacman -S --needed thunar
	sudo pacman -S --needed flameshot
	sudo pacman -S --needed zotero
	sudo pacman -S --needed pandoc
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
gm gitmerge:
ifneq ($(MASTER_WT),)
	@git -C "$(MASTER_WT)" merge --no-ff -m "$(MERGE_MSG)" dev
	@git -C "$(MASTER_WT)" push
else
	@git switch master && git merge --no-ff -m "$(MERGE_MSG)" dev && git push && git switch dev
endif

