#!/bin/bash

# ==============================================================================
# Command Center - 编排层
# ===============================================================================
# 这里只负责：基础依赖检测、主菜单构建、调用对应子脚本。
# 每个主条目的具体菜单和命令放在 modules/ 下，公共函数放在 lib/common.sh。

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
MODULE_DIR="$SCRIPT_DIR/modules"

# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

# 主菜单依赖
if ! command -v fuzzel >/dev/null 2>&1; then
    report_error "未找到 fuzzel，请先安装。"
    exit 1
fi

# 声明主菜单选项
OPT_DOWNLOAD=""
OPT_NETWORK=""
OPT_RESOURCE=""
OPT_MARK_SHOT=""
OPTIONS_ARR=()

# 子模块可用性检测：子脚本以 --available 返回 0/非 0。
module_available() {
    local module="$1"
    [[ -f "$module" ]] && bash "$module" --available >/dev/null 2>&1
}

# 1. 下载文件
if module_available "$MODULE_DIR/download.sh"; then
    OPT_DOWNLOAD="下载文件 (fluxdown)"
    OPTIONS_ARR+=("$OPT_DOWNLOAD")
fi

# 2. 网络监控
if module_available "$MODULE_DIR/network.sh"; then
    OPT_NETWORK="网络监控"
    OPTIONS_ARR+=("$OPT_NETWORK")
fi

# 3. 资源监控
if module_available "$MODULE_DIR/resources.sh"; then
    OPT_RESOURCE="资源监控"
    OPTIONS_ARR+=("$OPT_RESOURCE")
fi

# 4. Mark Shot
if module_available "$MODULE_DIR/mark-shot.sh"; then
    OPT_MARK_SHOT="Mark Shot"
    OPTIONS_ARR+=("$OPT_MARK_SHOT")
fi

if [[ ${#OPTIONS_ARR[@]} -eq 0 ]]; then
    report_error "未探测到任何可用的维护指令。"
    exit 1
fi

SELECTED=$(fuzzel_pick "脚本指令 > " "${OPTIONS_ARR[@]}")
[[ -z "$SELECTED" ]] && exit 0

case "$SELECTED" in
    "$OPT_DOWNLOAD")
        bash "$MODULE_DIR/download.sh"
        ;;
    "$OPT_NETWORK")
        bash "$MODULE_DIR/network.sh"
        ;;
    "$OPT_RESOURCE")
        bash "$MODULE_DIR/resources.sh"
        ;;
    "$OPT_MARK_SHOT")
        bash "$MODULE_DIR/mark-shot.sh"
        ;;
    *)
        report_error "未知的选项：$SELECTED"
        exit 1
        ;;
esac
