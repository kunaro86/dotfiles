#!/bin/bash

# ==============================================================================
# Command Center - Mark Shot
# ===============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../lib/common.sh
source "$SCRIPT_DIR/../lib/common.sh"

if [[ "${1:-}" == "--available" ]]; then
    command -v mark-shot >/dev/null 2>&1
    exit $?
fi

if ! command -v mark-shot >/dev/null 2>&1; then
    report_error "未找到 mark-shot，请先安装。"
    exit 1
fi

launch_mark_shot() {
    launch_background mark-shot "$@"
}

# ------------------------------------------------------------------------------
# 一级菜单
# ------------------------------------------------------------------------------
MS_CAPTURE="截图与标注"
MS_RECORD="录屏控制"
MS_TOOLS="辅助工具"
MS_MENU_OPTIONS=("$MS_CAPTURE" "$MS_RECORD" "$MS_TOOLS")

CATEGORY_SELECTED=$(fuzzel_pick "Mark Shot > " "${MS_MENU_OPTIONS[@]}")
[[ -z "$CATEGORY_SELECTED" ]] && exit 0

case "$CATEGORY_SELECTED" in
    "$MS_CAPTURE")
        MS_CAPTURE_REGION="区域截图（进入编辑器）"
        MS_CAPTURE_QUICK="快速区域截图（松开即完成）"
        MS_CAPTURE_WINDOW="活动窗口截图"
        MS_CAPTURE_MONITOR="当前显示器截图"
        MS_CAPTURE_ALL="全部显示器截图"
        MS_CAPTURE_FULLSCREEN="全屏标注"
        MS_CAPTURE_SCROLL="滚动长截图"
        MS_CAPTURE_OCR="框选识别文字（OCR）"

        OPTIONS=(
            "$MS_CAPTURE_REGION"
            "$MS_CAPTURE_QUICK"
            "$MS_CAPTURE_WINDOW"
            "$MS_CAPTURE_MONITOR"
            "$MS_CAPTURE_ALL"
            "$MS_CAPTURE_FULLSCREEN"
            "$MS_CAPTURE_SCROLL"
            "$MS_CAPTURE_OCR"
        )
        SELECTED=$(fuzzel_pick "Mark Shot > 截图与标注 > " "${OPTIONS[@]}")
        [[ -z "$SELECTED" ]] && exit 0

        case "$SELECTED" in
            "$MS_CAPTURE_REGION")
                launch_mark_shot
                ;;
            "$MS_CAPTURE_QUICK")
                launch_mark_shot -r
                ;;
            "$MS_CAPTURE_WINDOW")
                # niri 要求活动窗口截图的完成动作包含复制。
                launch_mark_shot -w -t c
                ;;
            "$MS_CAPTURE_MONITOR")
                launch_mark_shot -m -f
                ;;
            "$MS_CAPTURE_ALL")
                launch_mark_shot --all-outputs -f
                ;;
            "$MS_CAPTURE_FULLSCREEN")
                launch_mark_shot --fullscreen
                ;;
            "$MS_CAPTURE_SCROLL")
                launch_mark_shot --scroll
                ;;
            "$MS_CAPTURE_OCR")
                launch_mark_shot --ocr
                ;;
            *)
                report_error "未知的 Mark Shot 截图选项：$SELECTED"
                exit 1
                ;;
        esac
        ;;

    "$MS_RECORD")
        MS_RECORD_OPEN="打开录制控制窗口"
        MS_RECORD_SELECT="选择区域并录制"
        MS_RECORD_STATUS=""
        MS_RECORD_PAUSE="暂停录制"
        MS_RECORD_RESUME="恢复录制"
        MS_RECORD_STOP="停止录制"
        OPTIONS=("$MS_RECORD_OPEN" "$MS_RECORD_SELECT" "$MS_RECORD_PAUSE" "$MS_RECORD_RESUME" "$MS_RECORD_STOP")
        if command -v kitty >/dev/null 2>&1; then
            MS_RECORD_STATUS="查询录制状态"
            OPTIONS+=("$MS_RECORD_STATUS")
        fi
        SELECTED=$(fuzzel_pick "Mark Shot > 录屏控制 > " "${OPTIONS[@]}")
        [[ -z "$SELECTED" ]] && exit 0

        case "$SELECTED" in
            "$MS_RECORD_OPEN")
                launch_mark_shot --record
                ;;
            "$MS_RECORD_SELECT")
                launch_mark_shot --record-select
                ;;
            "$MS_RECORD_STATUS")
                open_terminal "Mark Shot - 录制状态" mark-shot --recording-status
                ;;
            "$MS_RECORD_PAUSE")
                launch_mark_shot --pause-recording
                ;;
            "$MS_RECORD_RESUME")
                launch_mark_shot --resume-recording
                ;;
            "$MS_RECORD_STOP")
                launch_mark_shot --stop-recording
                ;;
            *)
                report_error "未知的 Mark Shot 录屏选项：$SELECTED"
                exit 1
                ;;
        esac
        ;;

    "$MS_TOOLS")
        MS_TOOLS_HISTORY="截图历史"
        MS_TOOLS_PIN_CLIPBOARD="贴出剪贴板内容"
        MS_TOOLS_PIN_IMAGE="贴出图片文件"
        MS_TOOLS_SCAN="扫描屏幕二维码/条形码"
        MS_TOOLS_SETTINGS="打开 Mark Shot 设置"
        MS_TOOLS_DISPLAYS=""
        OPTIONS=(
            "$MS_TOOLS_HISTORY"
            "$MS_TOOLS_PIN_CLIPBOARD"
            "$MS_TOOLS_PIN_IMAGE"
            "$MS_TOOLS_SCAN"
            "$MS_TOOLS_SETTINGS"
        )
        if command -v kitty >/dev/null 2>&1; then
            MS_TOOLS_DISPLAYS="列出显示器信息"
            OPTIONS+=("$MS_TOOLS_DISPLAYS")
        fi
        SELECTED=$(fuzzel_pick "Mark Shot > 辅助工具 > " "${OPTIONS[@]}")
        [[ -z "$SELECTED" ]] && exit 0

        case "$SELECTED" in
            "$MS_TOOLS_HISTORY")
                launch_mark_shot --history
                ;;
            "$MS_TOOLS_PIN_CLIPBOARD")
                launch_mark_shot --pin-clipboard
                ;;
            "$MS_TOOLS_PIN_IMAGE")
                FILE_PATH=$(fuzzel_input "输入图片文件路径 > ")
                [[ -z "$FILE_PATH" ]] && exit 0
                FILE_PATH="${FILE_PATH/#\~/$HOME}"
                if [[ ! -f "$FILE_PATH" ]]; then
                    report_error "文件不存在：$FILE_PATH"
                    exit 1
                fi
                launch_mark_shot --pin-image "$FILE_PATH"
                ;;
            "$MS_TOOLS_SCAN")
                launch_mark_shot --scan
                ;;
            "$MS_TOOLS_SETTINGS")
                launch_mark_shot --settings
                ;;
            "$MS_TOOLS_DISPLAYS")
                open_terminal "Mark Shot - 显示器列表" mark-shot --list-displays
                ;;
            *)
                report_error "未知的 Mark Shot 辅助工具选项：$SELECTED"
                exit 1
                ;;
        esac
        ;;

    *)
        report_error "未知的 Mark Shot 分类：$CATEGORY_SELECTED"
        exit 1
        ;;
esac
