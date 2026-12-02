#!/bin/bash

# ==============================================================================
# Command Center - 网络监控
# ===============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

if [[ "${1:-}" == "--available" ]]; then
    command -v ping >/dev/null 2>&1 && command -v kitty >/dev/null 2>&1
    exit $?
fi

if ! command -v ping >/dev/null 2>&1; then
    report_error "未找到 ping，请先安装。"
    exit 1
fi

open_terminal "网络监控 - ping baidu.com" bash -c 'ping baidu.com'
