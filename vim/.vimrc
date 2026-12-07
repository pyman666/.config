syntax on               " 语法高亮
" filetype on             " 自动识别文件类型
" filetype plugin on      " 加载文件类型相关插件
" filetype indent on      " 加载文件类型相关的缩进规则
filetype plugin indent on  " 上面三合一


let mapleader = " "     " 空格设为leader键


set nocompatible        " 关闭 Vim 的 Vi 兼容模式，启用 Vim 自己的功能和行为
set clipboard=unnamed   " 默认寄存器设为系统剪切板
set nrformats=          " 数字统一当十进制处理
set belloff=all         " 关闭各种提示响铃，包括错误操作时的响铃
set noswapfile          " 不创建交换文件
set autoread            " 文件被外部修改时自动读取
set path+=**            " 把当前目录及其所有子目录加入 Vim 的文件搜索路径
set path+=~/
" set undofile            " 持久化撤销历史
" set undodir=expand('$HOME/.vim/undo/')  " 保存撤销历史
" set viminfofile=$HOME/.vim/.viminfo  " 保存 Vim 的历史和状态信息

set number              " 显示绝对行号
set relativenumber      " 显示相对行号
set signcolumn=yes      " 始终保留左侧符号栏，避免诊断标记出现时文本左右跳动
set splitbelow          " 水平分屏新窗口放下面
set splitright          " 垂直分屏新窗口放右边
set laststatus=2        " 始终显示状态栏
set statusline=%f:%l:%c\ %m%r%h%w%q%y\ [enc=%{&fileencoding}]\ [%{&ff}]  " 自定义底部状态栏，显示文件名、行列号、修改状态、文件类型、编码和换行格式

set background=dark     " 告诉配色方案使用深色背景风格，不是直接设置背景颜色
set termguicolors       " 启用真彩色
set cursorcolumn        " 高亮当前列
set cursorline          " 高亮当前行
set hlsearch            " 高亮搜索结果
set incsearch           " 搜索自动跳转，不用按 Enter
set colorcolumn=80,120  " 在 80、120 列显示参考线
set showcmd             " 输入过程中，右下角会显示尚未完成的命令
set number list listchars=tab:-->,trail:~,nbsp:␣  " 显示 Tab、行尾空格等不可见字符

set autoindent          " 自动继承上一行缩进
set expandtab           " Tab 转空格
set tabstop=4           " Tab 显示宽度为 4
set shiftwidth=4        " 自动缩进宽度为 4
set softtabstop=4       " 插入模式下 Tab/Backspace 按 4 格处理
set smarttab            " 行首按 Tab 时，使用 shiftwidth 的宽度进行缩进
set fileformat=unix     " 默认文件格式使用 Unix 换行符 LF

set ignorecase          " 搜索默认忽略大小写
set smartcase           " 搜索词包含大写时区分大小写
set infercase           " 补全时尽可能沿用你输入的大小写风格
set wildignorecase      " 文件名补全时忽略大小写

" set textwidth=100       " 设置文本的自动换行宽度为 100 个字符，会影响文件内容
set nowrap              " 代码默认不折行；纯文本由 user_wrap 按文件类型打开
set breakindent         " 折行时保持缩进对齐

" 只有这些文档/纯文本类文件折行；代码一律不折行。
" wrap 是窗口级选项：同一个窗口从 md 切到代码时必须显式复位，否则会残留。
function! s:SetWrapByFiletype()
  if index(['text', 'plaintex', 'typst', 'gitcommit', 'markdown'], &filetype) >= 0
    setlocal wrap
  else
    setlocal nowrap
  endif
endfunction
augroup user_wrap
  autocmd!
  autocmd BufEnter,FileType * call <SID>SetWrapByFiletype()
augroup END
set nofoldenable        " 默认关闭代码折叠的显示效果

" set guioptions-=L       " GUI 下不显示左侧滚动条
" set guioptions-=T       " GUI 下不显示工具栏
" set guioptions-=m       " GUI 下不显示菜单栏
" set guioptions-=r       " GUI 下不显示右侧滚动条
" set guioptions+=k       " GUI 下启用键盘快捷键相关的选项，具体效果取决于 GUI 实现
set guifont=JetBrainsMono\ Nerd\ Font\ Mono:h11  " 设置字体

set wildmenu            " 显示补全候选
set wildcharm=<Tab>     " 设置用于触发命令行补全的特殊按键
set pumheight=50        " 补全弹出菜单最多显示 50 行
set wildoptions=pum     " 文件名等命令行补全使用弹出菜单
" set complete=.,w,b,u,t  " 设置插入模式下 Ctrl-n / Ctrp-p 等补全的搜索来源
" set completeopt=menuone,noselect,popup  " 补全菜单即使只有一个候选也显示；默认不自动选中；使用弹出窗口显示额外信息

" set iskeyword=@,48-57,_,192-255,-  " 定义哪些字符属于关键词的一部分
" set grepformat=%f:%l:%c:%m,%f:%l:%m  " 如何解析外部 grep 搜索工具返回的结果
" set shortmess=flnxtocTOCI " 控制减少部分状态、提示和消息文本，字母各自对应不同消息规则


cnoremap <expr> %% getcmdtype( ) == ':' ? expand('%:h').'/' : '%%'  " 用%%表示当前打开文件所在目录，同%:h<Tab>
nnoremap<silent> <C-l> :<C-u>nohlsearch<CR><C-l>  " <C-l>来表示:noh
nnoremap & :&&<CR>  " 修正普通模式替换操作&
xnoremap & :&&<CR>  " 修正可视模式替换操作&
" 在可视模式下搜索选中的字符串
xnoremap * :<C-u>call <SID>VSetSearch('/')<CR>/<C-R>=@/<CR><CR>
xnoremap # :<C-u>call <SID>VSetSearch('?')<CR>?<C-R>=@/<CR><CR>
function! s:VSetSearch(cmdtype)
    let temp = @s
    norm! gv"sy
    let @/ = '\V' . substitute(escape(@s, a:cmdtype.'\'), '\n', '\\n', 'g')
    let @s = temp
endfunction

call plug#begin()

Plug 'pyman666/im-switch.vim'
Plug 'sainnhe/everforest'             " 配色主题
Plug 'vim-airline/vim-airline'        " 状态栏，自动显示
Plug 'vim-airline/vim-airline-themes' " 状态栏主题，需要配置主题

Plug 'tpope/vim-surround'             " 修改包围符号
Plug 'tpope/vim-commentary'           " 注释
Plug 'junegunn/vim-easy-align'        " 按分隔符对齐文本
Plug 'MattesGroeger/vim-bookmarks'    " 设置书签
Plug 'tpope/vim-sleuth'               " 打开文件时自动检测缩进
Plug 'tpope/vim-repeat'               " 自动增强插件操作对点命令的支持

Plug 'preservim/nerdtree'             " 文件树

Plug 'airblade/vim-gitgutter'         " Git 修改标记，自动显示
Plug 'yegappan/lsp'                   " LSP 支持，需要配置语言服务器

call plug#end()


" 加载 matchit
runtime macros/matchit.vim    " 增强 % 的功能

" Colorscheme
colorscheme everforest

" Airline
let g:airline#extensions#tabline#enabled = 1
let g:airline_theme = 'everforest'

" GitGutter
let g:gitgutter_enabled = 1

" EasyAlign
xmap ga <Plug>(EasyAlign)
nmap ga <Plug>(EasyAlign)

" NERDTree
nnoremap <leader>tr :NERDTreeToggle<CR>

" 无文件参数启动自动打开；带文件启动不弹。
" vim . 由 NERDTree 自带的 NERDTreeHijackNetrw（默认开启）处理，不会重复打开。
augroup user_nerdtree
  autocmd!
  autocmd VimEnter * if argc() == 0 | NERDTree | endif
augroup END

" LSP
autocmd User LspSetup call LspAddServer([#{
    \ name: 'pyright',
    \ filetype: ['python'],
    \ path: 'pyright-langserver',
    \ args: ['--stdio']
    \ }])

autocmd User LspAttached {
    nnoremap <buffer> gd <cmd>LspGotoDefinition<CR>       " 跳转定义
    nnoremap <buffer> gr <cmd>LspShowReferences<CR>       " 查找引用
    nnoremap <buffer> K <cmd>LspHover<CR>                 " 查看文档/类型
    nnoremap <buffer> <leader>rn <cmd>LspRename<CR>       " 重命名
    nnoremap <buffer> <leader>ca <cmd>LspCodeAction<CR>   " 代码操作
}

