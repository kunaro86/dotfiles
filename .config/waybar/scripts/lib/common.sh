#!/bin/bash

# ==============================================================================
# Command Center - 公共函数
# ===============================================================================

# 错误输出与桌面通知
report_error() {
    local error_msg="$1"
    echo "错误：$error_msg" >&2
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -u critical -a "Command Center" "指令异常" "$error_msg" || true
    fi
}

# Fuzzel 列表菜单；取消时返回空字符串
fuzzel_pick() {
    local prompt="$1"
    shift
    printf "%s\n" "$@" | fuzzel --dmenu \
        -p "$prompt" \
        --placeholder "命令可手动运行" \
        --placeholder-color 80808099 || true
}

# Fuzzel 单行输入框；取消时返回空字符串
fuzzel_input() {
    local prompt="$1"
    fuzzel --dmenu --lines 0 --prompt "$prompt" < /dev/null || true
}

# 在 Kitty 中运行交互式/需要查看输出的命令
# 参数：窗口标题、命令及其参数
open_terminal() {
    local title="$1"
    shift

    if ! command -v kitty >/dev/null 2>&1; then
        report_error "未找到 kitty，无法打开终端命令。"
        return 1
    fi

    kitty --title "$title" --hold -e "$@" >/dev/null 2>&1 &
}

# 脱离当前脚本，在后台启动 GUI/非交互命令
launch_background() {
    nohup "$@" >/dev/null 2>&1 </dev/null &
}
