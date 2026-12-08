" 开启语法高亮
syntax on

" 显示行号
set number

" 使用 Catppuccin 配色
colorscheme catppuccin

" Visual 模式下 Ctrl-C 复制到系统剪贴板
xnoremap <silent> <C-c> :w !wl-copy<CR>

" 启用快速注释快捷键插件
packadd comment
filetype plugin on

