# dwm - dynamic window manager
# See LICENSE file for copyright and license details.

include config.mk

.PHONY: all clean clean-dwm clean-dmenu dist require-dmenu check-dwm check-dmenu \
	install install-dwm install-dmenu uninstall uninstall-dwm uninstall-dmenu \
	prepare setup setup-dwm setup-dmenu \
	fonts deps productivity update_deps ud \
	help \
	gm gitmerge

SRC = drw.c dwm.c util.c
OBJ = ${SRC:.c=.o}

# Only dwm installs a login session.
ifneq ($(filter setup setup-dwm install install-dwm,$(MAKECMDGOALS)),)
override HAS_DM := $(shell sh kit/display-manager.sh && echo yes || echo no)
endif
# Keep relative staging paths rooted here when invoking make -C dmenu.
ifneq ($(DESTDIR),)
ifeq ($(filter /%,$(DESTDIR)),)
override DESTDIR := $(CURDIR)/$(DESTDIR)
endif
endif
INSTALL_PATHS = DESTDIR="$(DESTDIR)" PREFIX="$(PREFIX)" MANPREFIX="$(MANPREFIX)"
SESSION_FILE = $(DESTDIR)/usr/share/xsessions/dwm.desktop
SESSION_LAUNCHER = $(DESTDIR)$(PREFIX)/bin/dwm-session
SESSION_EXEC = s|^Exec=.*|Exec=$(PREFIX)/bin/dwm-session|

ifeq ($(wildcard .dwm-inputs),)
.PHONY: dwm dmenu
all: dmenu dwm

# Plain make leaves MAKECMDGOALS empty. For combined builds, wait for
# the submodule before compiling either project, even with -j.
REQUESTED_GOALS := $(or $(MAKECMDGOALS),$(.DEFAULT_GOAL))
ifneq ($(filter all setup,$(REQUESTED_GOALS)),)
prepare: | require-dmenu
endif

require-dmenu:
ifneq ($(filter all dmenu setup setup-dmenu,$(REQUESTED_GOALS)),)
	@if test ! -f dmenu/Makefile && test ! -e dmenu/.git; then \
		test -e .git && test -f .gitmodules || { \
			echo 'Fetching dmenu requires a Git checkout. For dwm alone run make dwm or make setup-dwm.' >&2; \
			exit 1; \
		}; \
		git submodule update --init -- dmenu; \
	fi
endif
	@test -f dmenu/Makefile || { \
		echo 'Missing dmenu/Makefile. Run git submodule update --init -- dmenu in a Git checkout.' >&2; exit 1; \
	}

# With -n the submodule would enter build/ without running its prepare step.
dmenu: require-dmenu
	$(if $(findstring n,$(firstword -$(MAKEFLAGS))),echo )$(MAKE) -C dmenu all

dwm: prepare
	@test ! -d build || $(MAKE) -C build -f ../Makefile dwm

prepare:
	bash kit/build.sh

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

clean: clean-dwm $(if $(wildcard dmenu/Makefile),clean-dmenu)

clean-dwm:
	@if test -f build/.dwm-inputs && ! test -L build; then rm -rf build; fi
	rm -f dwm-${VERSION}.tar.gz

clean-dmenu: require-dmenu
	$(MAKE) -C dmenu clean

dist:
	tar --exclude='*.orig' --transform='s,^,dwm-${VERSION}/,' -czf dwm-${VERSION}.tar.gz \
		LICENSE Makefile README README.md config.def.h config.mk dwm.1 drw.h util.h ${SRC} \
		dwm.png transient.c dwm.desktop kit dotfiles patch

check-dwm:
	@test -x build/dwm && test -f build/dwm && test -f build/dwm.1 || \
		{ echo 'Missing dwm artifacts. Run make dwm first.' >&2; exit 1; }
ifeq ($(HAS_DM),yes)
	@test -f kit/dwm-session && test -f dwm.desktop || \
		{ echo 'Missing kit/dwm-session or dwm.desktop.' >&2; exit 1; }
endif

check-dmenu: require-dmenu
	@for file in dmenu dmenu_path dmenu_run stest dmenu.1 stest.1; do \
		test -f "dmenu/build/$$file" || \
			{ echo "Missing dmenu/build/$$file. Run make dmenu first." >&2; exit 1; }; \
	done
	@test -x dmenu/build/dmenu && test -x dmenu/build/stest || \
		{ echo 'Missing dmenu executables. Run make dmenu first.' >&2; exit 1; }

# Both checks must finish before either installer starts, even with make -j.
install: check-dmenu check-dwm
	$(MAKE) install-dwm install-dmenu

install-dmenu: check-dmenu
	$(MAKE) -C dmenu install $(INSTALL_PATHS)

install-dwm: check-dwm
	install -Dm755 build/dwm "${DESTDIR}${PREFIX}/bin/dwm"
	install -Dm644 build/dwm.1 "${DESTDIR}${MANPREFIX}/man1/dwm.1"
	sed -i "s/VERSION/${VERSION}/g" "${DESTDIR}${MANPREFIX}/man1/dwm.1"
ifeq ($(HAS_DM),yes)
	install -Dm755 kit/dwm-session "$(SESSION_LAUNCHER)"
	install -Dm644 dwm.desktop "$(SESSION_FILE)"
	sed -i '$(SESSION_EXEC)' "$(SESSION_FILE)"
endif

uninstall: uninstall-dmenu
	$(MAKE) uninstall-dwm

uninstall-dmenu: require-dmenu
	$(MAKE) -C dmenu uninstall $(INSTALL_PATHS)

uninstall-dwm:
	rm -f "${DESTDIR}${PREFIX}/bin/dwm" "${DESTDIR}${MANPREFIX}/man1/dwm.1"
	@if sed '$(SESSION_EXEC)' dwm.desktop | cmp -s - "$(SESSION_FILE)"; then \
		rm -f "$(SESSION_FILE)"; \
	fi
	@if cmp -s kit/dwm-session "$(SESSION_LAUNCHER)"; then rm -f "$(SESSION_LAUNCHER)"; fi

# Map each setup target to its matching installer. Keep $(MAKE) indirect
# so a dry run never executes sudo.
SETUP_INSTALL = $(if $(DESTDIR),,sudo )$(MAKE) $(subst setup,install,$@) $(INSTALL_PATHS)

setup: all
setup-dwm: dwm
setup setup-dwm:
	bash kit/configure.sh $(HAS_DM)
	$(SETUP_INSTALL)

setup-dmenu: dmenu
	$(SETUP_INSTALL)

help:
	@printf '%s\n' \
		'用法  make <目标> [变量=值]' \
		'' \
		'首次使用建议' \
		'  1. 首次安装先运行 make deps. 缺少 yay 时会跳过 AUR 包.' \
		'  2. 运行 make setup, 自动拉取缺失的 dmenu 子模块并部署两个项目.' \
		'  3. 按需运行 make productivity 安装桌面应用.'
	@printf '\n%s\n' '依赖与桌面应用'
	@printf '  %-20s %s\n' \
		'deps' '安装编译工具、X11、桌面组件、音频和字体' \
		'fonts' '只安装字体' \
		'productivity' '安装常用桌面应用, 如截图工具、文件管理器和 WPS'
	@printf '\n%s\n' '构建与配置'
	@printf '  %-20s %s\n' \
		'all (默认)' '编译 dwm 和 dmenu, 缺少 dmenu 时自动拉取固定版本' \
		'dwm' '仅编译 dwm, 无需 dmenu 子模块' \
		'dmenu' '仅编译 dmenu, 缺失时自动拉取固定版本' \
		'prepare' '在 build/ 中准备 dwm 源码并应用补丁' \
		'setup' '两者编译成功后配置用户环境, 再安装两者' \
		'setup-dwm' '仅编译 dwm、配置用户环境并安装 dwm' \
		'setup-dmenu' '仅部署 dmenu, 缺失时自动拉取固定版本' \
		'clean' '清理 dwm 和已初始化的 dmenu 的构建产物' \
		'clean-dwm' '仅清理 dwm 的构建产物和源码归档' \
		'clean-dmenu' '仅清理 dmenu 的构建产物和源码归档'
	@printf '\n%s\n' '安装与卸载'
	@printf '  %-20s %s\n' \
		'install' '检查并安装已编译的 dwm 和 dmenu' \
		'install-dwm' '仅安装 dwm、手册页和适用的登录入口' \
		'install-dmenu' '仅安装 dmenu、配套程序和手册页' \
		'uninstall' '卸载 dwm 和 dmenu' \
		'uninstall-dwm' '仅卸载 dwm、手册页和本项目的登录入口' \
		'uninstall-dmenu' '仅卸载 dmenu、配套程序和手册页'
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

