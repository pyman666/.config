
# ==== PATH 必须最先设置 ====
# 从图形界面(Ghostty/Finder)启动时，PATH 只有系统默认值，
# 不含 ~/.local/bin。fzf/zoxide/yazi/fnm 都在这里，必须先加进 PATH，
# 否则下面的初始化会因为 command not found 而失败。
. "$HOME/.local/bin/env"
export PATH="$HOME/.local/bin:$PATH"
eval "$(fnm env --use-on-cd)"
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# ==== Oh My Zsh 配置 ====
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="fino"
plugins=(git node npm macos colored-man-pages command-not-found extract copypath jsontools fzf-tab vi-mode zsh-autosuggestions zsh-syntax-highlighting)
# vi-mode 插件加载时会执行 bindkey -v（在 lib/key-bindings.zsh 的 bindkey -e 之后）
# 所以不要再手动写 bindkey -v：写在 source 之前会被 bindkey -e 覆盖，
# 写在 source 之后又和插件重复。旧配置的写法留在这里备查：
# bindkey -v
# 这些变量必须在 source oh-my-zsh.sh 之前设置，插件加载时会读取
VI_MODE_SET_CURSOR=true
VI_MODE_CURSOR_NORMAL=2   # normal 模式：实心方块
VI_MODE_CURSOR_INSERT=6   # insert 模式：竖线
source $ZSH/oh-my-zsh.sh

# fzf 快捷键: Ctrl+R 模糊搜历史, Ctrl+T 模糊选文件, Alt+C 模糊进目录
[ -f "$HOME/.local/bin/fzf" ] && eval "$(fzf --zsh)"

# zoxide: z 跳目录, zi 交互式选目录 (替代 omz 的 z 插件)
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"

# yazi: 退出时把终端 cd 到你浏览到的目录
if command -v yazi >/dev/null; then
  function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
      builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
  }
fi

# 原来的猫咪提示符(想换回来时取消注释并把上面的 omz 配置注释掉)
# PROMPT="🐈  🐾  🐾  🐾  🐾  🐾  🐾  🐾  🐾
# 🐱 %F{blue}%n%f %F{green}%~%f
# 👉 "




# 原 conda base 环境迁移而来的全局 python 环境
export PATH="$HOME/.venvs/py313/bin:$PATH"
export UV_PYTHON_PREFERENCE=only-managed

# >>> 现代 CLI 工具别名 >>>
command -v rg >/dev/null && alias grep='rg'            # rg 替代 grep (更快, 自动彩色)
command -v fd >/dev/null && alias find='fd'            # fd 替代 find (更直观)
# 想搜隐藏文件/被 gitignore 忽略的内容时用这两个
command -v rg >/dev/null && alias rgall='rg --hidden --no-ignore'
command -v fd >/dev/null && alias fdall='fd --hidden --no-ignore'
