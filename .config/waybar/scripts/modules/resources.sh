#!/bin/bash

# ==============================================================================
# Command Center - 资源监控
# ===============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

if [[ "${1:-}" == "--available" ]]; then
    [[ -x /opt/pulse/pulse ]] || {
        command -v kitty >/dev/null 2>&1 && {
            command -v htop >/dev/null 2>&1 ||
            command -v btop >/dev/null 2>&1 ||
            { command -v watch >/dev/null 2>&1 && command -v free >/dev/null 2>&1; }
        }
    }
    exit $?
fi

RES_OPTIONS=()
RES_HTOP=""
RES_BTOP=""
RES_FREE=""
RES_PULSE=""

if command -v kitty >/dev/null 2>&1 && command -v htop >/dev/null 2>&1; then
    RES_HTOP="htop"
    RES_OPTIONS+=("$RES_HTOP")
fi
if command -v kitty >/dev/null 2>&1 && command -v btop >/dev/null 2>&1; then
    RES_BTOP="btop"
    RES_OPTIONS+=("$RES_BTOP")
fi
if command -v kitty >/dev/null 2>&1 && command -v watch >/dev/null 2>&1 && command -v free >/dev/null 2>&1; then
    RES_FREE="free -h (watch 实时)"
    RES_OPTIONS+=("$RES_FREE")
fi
if [[ -x /opt/pulse/pulse ]]; then
    RES_PULSE="pulse 性能监控"
    RES_OPTIONS+=("$RES_PULSE")
fi

if [[ ${#RES_OPTIONS[@]} -eq 0 ]]; then
    report_error "未检测到可用的资源监控工具。"
    exit 1
fi

SELECTED=$(fuzzel_pick "资源监控 > " "${RES_OPTIONS[@]}")
[[ -z "$SELECTED" ]] && exit 0

case "$SELECTED" in
    "$RES_HTOP")
        open_terminal "htop" htop
        ;;
    "$RES_BTOP")
        open_terminal "btop" btop
        ;;
    "$RES_FREE")
        open_terminal "free -h 实时监控" bash -c 'watch -n 1 free -h'
        ;;
    "$RES_PULSE")
        launch_background /opt/pulse/pulse
        ;;
    *)
        report_error "未知的资源监控选项：$SELECTED"
        exit 1
        ;;
esac
