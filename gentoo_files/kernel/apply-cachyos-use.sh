#!/bin/bash
# 自前の最小 config に、sys-kernel/cachyos-sources の ebuild (src_prepare) が
# USE フラグに応じて行う scripts/config の書き換えを当てる。
#
# 対応する USE: bore llvm-lto-thin-dist rust hz-ticks-1000 per-gov preempt-full
#               o3 bbr3 mnative
# 外したもの:   tickrate-full (NO_HZ_FULL), autofdo, propeller
#
# 使い方:
#   cp /usr/src/linux-<前のバージョン>/.config /usr/src/linux-<新しいバージョン>/.config
#   apply-cachyos-use.sh /usr/src/linux-<新しいバージョン>
#   cd /usr/src/linux-<新しいバージョン> && make LLVM=/usr/lib/llvm/23/bin/ olddefconfig
#
# per-gov と THP の行は、ベースの config で依存先が無効なため olddefconfig で落ちる。
set -euo pipefail

cd "${1:-.}"
S=scripts/config

$S -e CACHY
$S -e SCHED_BORE
$S -d CFI -e CFI_PERMISSIVE
$S -d LTO_NONE -d LTO_CLANG_FULL -d LTO_CLANG_THIN -e LTO_CLANG_THIN_DIST
$S --set-str DRM_PANIC_SCREEN qr_code -e DRM_PANIC_SCREEN_QR_CODE \
  --set-str DRM_PANIC_SCREEN_QR_CODE_URL "https://panic.archlinux.org/panic_report#" \
  --set-val DRM_PANIC_SCREEN_QR_VERSION 40
$S -d HZ_300 -e HZ_1000 --set-val HZ 1000
$S -d CPU_FREQ_DEFAULT_GOV_SCHEDUTIL -e CPU_FREQ_DEFAULT_GOV_PERFORMANCE
$S -e PREEMPT_DYNAMIC -e PREEMPT -d PREEMPT_LAZY
$S -d CC_OPTIMIZE_FOR_PERFORMANCE -e CC_OPTIMIZE_FOR_PERFORMANCE_O3
$S -m TCP_CONG_CUBIC -d DEFAULT_CUBIC -m TCP_CONG_BBR -d DEFAULT_BBR \
  -e TCP_CONG_BBR3 -e DEFAULT_BBR3 --set-str DEFAULT_TCP_CONG bbr3 \
  -m NET_SCH_FQ_CODEL -e NET_SCH_FQ -d DEFAULT_FQ_CODEL -e DEFAULT_FQ
$S -d TRANSPARENT_HUGEPAGE_MADVISE -e TRANSPARENT_HUGEPAGE_ALWAYS
$S -d GENERIC_CPU -d MZEN4 -e X86_NATIVE_CPU
$S --set-str DEFAULT_HOSTNAME gentoo
$S --set-val CONSOLE_LOGLEVEL_DEFAULT 7
