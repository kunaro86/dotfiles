#!/bin/bash

# ==============================================================================
# Command Center - 下载文件
# ===============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

if [[ "${1:-}" == "--available" ]]; then
    command -v fluxdown >/dev/null 2>&1
    exit $?
fi

if ! command -v fluxdown >/dev/null 2>&1; then
    report_error "未找到 fluxdown，请先安装。"
    exit 1
fi

URL=$(fuzzel_input "输入下载地址 > ")
[[ -z "$URL" ]] && exit 0

DOWNLOAD_DIR="$HOME/Downloads"
mkdir -p "$DOWNLOAD_DIR"

# 使用子 Shell 携带参数，避免父脚本退出影响下载任务。
nohup bash -c '
    url="$1"
    dir="$2"
    if fluxdown add --local --dir "$dir" "$url"; then
        fname=$(basename "${url%%\?*}")
        if command -v notify-send >/dev/null 2>&1; then
            notify-send -a "Fluxdown" "✔️ 下载完成" "${fname}\n文件已保存至 ${dir}"
        fi
    else
        if command -v notify-send >/dev/null 2>&1; then
            notify-send -a "Fluxdown" -u critical "下载失败" "请检查网络连接或 URL 拼写"
        fi
    fi
' _ "$URL" "$DOWNLOAD_DIR" >/dev/null 2>&1 </dev/null &
