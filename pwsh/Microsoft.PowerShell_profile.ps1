# 查找 omp 安装目录
$ompPackage = Get-ChildItem "C:\Program Files\WindowsApps" -Directory -Filter "ohmyposh.cli_*" |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

$env:POSH_THEMES_PATH = Join-Path $ompPackage.FullName "themes"  # 设置主题目录
$env:HTTP_PROXY="http://127.0.0.1:3128"
$env:HTTPS_PROXY="http://127.0.0.1:3128"
$env:NODE_USE_ENV_PROXY="1"
$env:CLAUDE_CODE_DISABLE_ADAPTIVE_THINKING="1"

$OutputEncoding = [Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# 初始化 omp
oh-my-posh init pwsh --config "$env:POSH_THEMES_PATH\montys.omp.json" | Invoke-Expression

# OSC 7：通知终端当前目录
# Windows Terminal：按当前目录自动给 tab 上色（相同目录固定同色）
$script:WTTabPalette = @(
    '5B/7B/DE',  # blue
    '8B/6F/D6',  # purple
    '4E/9A/70',  # green
    '3E/9B/A6',  # teal
    'C9/8B/4B',  # orange
    'B8/5C/68',  # red
    'A8/9B/52',  # olive
    'B0/6A/9B'   # pink
)
function Set-WTTabColorForLocation([string]$path) {
    if (-not $env:WT_SESSION) { return }
    $key = ($path -replace '[\\/]+$', '').ToLowerInvariant()
    $hash = 0
    foreach ($ch in $key.ToCharArray()) {
        $hash = (($hash * 31) + [int]$ch) -band 0x7fffffff
    }
    $color = $script:WTTabPalette[$hash % $script:WTTabPalette.Count]
    $esc = [char]27
    [Console]::Write("${esc}]4;264;rgb:${color}${esc}\")
}
$ompPrompt = (Get-Command prompt -CommandType Function).ScriptBlock
function prompt {
    $loc = $ExecutionContext.SessionState.Path.CurrentLocation
    if ($loc.Provider.Name -eq 'FileSystem') {
        $esc = [char]27
        $providerPath = $loc.ProviderPath -replace '\\', '/'
        [Console]::Write("${esc}]7;file://$env:COMPUTERNAME/$providerPath${esc}\")
        Set-WTTabColorForLocation $loc.ProviderPath
    }
    & $ompPrompt
}

Import-Module Terminal-Icons  # 加载 Terminal-Icons

# 配置 PSReadLine
# PSReadLine 预测补全依赖虚拟终端（VT），非交互 shell（agent 工具、重定向）没有 VT，
# 直接设会刷 "cannot be enabled...virtual terminal" / "The handle is invalid" 报错。
# 交互式判定：非交互进程 / 宿主不支持 VT / 输出被重定向（agent 抓输出时 IsOutputRedirected=true）
# 任一不满足就不算。SupportsVirtualTerminal 在重定向场景下可能误报 true，故必须叠加 IsOutputRedirected。
$profileInteractive = [Environment]::UserInteractive -and $Host.UI.SupportsVirtualTerminal -and -not [Console]::IsOutputRedirected

Set-PSReadLineOption -EditMode Vi  # Vim mode（-ViMode 键位依赖此项，必须先设）
Set-PSReadLineOption -ViModeIndicator Cursor  # 以光标形状区分 Vim 模式

if ($profileInteractive) {
    Set-PSReadLineOption -PredictionSource History  # 根据历史命令预测输入内容
    Set-PSReadLineOption -PredictionViewStyle ListView  # 预测结果以列表形式显示，而不是只显示一条灰色建议
    # Vi normal 模式 k/j：按整行前缀翻历史（对应 vim 的 Ctrl-p/Ctrl-n）
    # HistorySearchBackward 只取「光标之前」的文本当前缀；Esc 后光标停在最后一个字符上，
    # 直接绑定会漏掉末字符，所以搜索前先 EndOfLine 把光标移到行尾。
    # 空行时前缀为空 -> 退化为全局历史，和 vim 里直接按 k/j 一致。
    Set-PSReadLineKeyHandler -Chord 'k' -ViMode Command -ScriptBlock {
        param($key, $arg)
        [Microsoft.PowerShell.PSConsoleReadLine]::EndOfLine()
        [Microsoft.PowerShell.PSConsoleReadLine]::HistorySearchBackward()
    }
    Set-PSReadLineKeyHandler -Chord 'j' -ViMode Command -ScriptBlock {
        param($key, $arg)
        [Microsoft.PowerShell.PSConsoleReadLine]::EndOfLine()
        [Microsoft.PowerShell.PSConsoleReadLine]::HistorySearchForward()
    }
    # Tab 补全成菜单（同 vim 的 wildmenu）；Shift+Tab 反向沿用默认 TabCompletePrevious
    Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
}
# 语法高亮配色（Tokyo Night 色系，只影响输入行，不改变行为）
Set-PSReadLineOption -Colors @{
    Command   = '#7aa2f7'  # 蓝：命令名
    Parameter = '#73daca'  # 青：参数
    String    = '#9ece6a'  # 绿：字符串
    Variable  = '#c0caf5'  # 浅色：变量
    Number    = '#ff9e64'  # 橙：数字
    Operator  = '#89ddff'  # 青：运算符
    Member    = '#73daca'  # 青：成员访问
    Comment   = '#565f89'  # 灰：注释
    Keyword   = '#bb9af7'  # 紫：关键字
}

# 设置命令别名
Set-Alias lg lazygit

# 启动画面
# logo 内容和 nvim dashboard 的 header 同源，图案放在本目录 loong.txt。
# 只在交互式终端打印：agent 工具 / 重定向输出里不跑，避免污染命令输出。
if ($profileInteractive -and (Test-Path "$PSScriptRoot\loong.txt")) {
    $BannerArt = "$PSScriptRoot\loong.txt"

    function Show-Banner {
        $esc = [char]27
        $red = "$esc[38;2;255;85;85m"
        $gold = "$esc[38;2;224;175;104m"
        $reset = "$esc[0m"
        # 行号是 0 基：传统竖排右起（右列昭昭日月、左列故国有明），每列右边加 | 边框
        $motto = @{ 10 = '故| 昭|'; 11 = '国| 昭|'; 12 = '有| 日|'; 13 = '明| 月|' }
        $art = ((Get-Content $BannerArt -Raw) -replace '\s+$', '') -split "\r?\n"
        for ($i = 0; $i -lt $art.Count; $i++) {
            $line = "{0}{1}{2}" -f $red, $art[$i].PadRight(60), $reset
            if ($motto.ContainsKey($i)) {
                Write-Host ("{0}    {1}{2}{3}" -f $line, $gold, $motto[$i], $reset)
            } else {
                Write-Host $line
            }
        }
    }

    Show-Banner

    # clear / cls 清屏后把 logo 打回来。先存下原生 Clear-Host，
    # 避免重复 dot-source 本 profile 时把包装函数捕获成“自己”导致递归。
    if (-not $originalClearHost) {
        $originalClearHost = (Get-Command Clear-Host).ScriptBlock
    }
    function Clear-Host {
        & $originalClearHost
        Show-Banner
    }

    # Ctrl+L 走同一条路：把 clear 塞进输入行并回车，清屏后正常重绘提示符
    Set-PSReadLineKeyHandler -Chord 'Ctrl+l' -ScriptBlock {
        param($key, $arg)
        [Microsoft.PowerShell.PSConsoleReadLine]::RevertLine()
        [Microsoft.PowerShell.PSConsoleReadLine]::Insert('clear')
        [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine()
    }
}

# ============================================================================
# CLI 工具集成（带守卫：未安装就跳过，不报错；装上后重开 shell 自动生效）
# ============================================================================

# --- zoxide：智能 cd，`z 关键词` 跳到常去目录 ---
# 安装：winget install ajeetdsouza.zoxide
if (Get-Command zoxide -ErrorAction SilentlyContinue) {
    Invoke-Expression (& { (zoxide init powershell | Out-String) })
}

# --- eza：ls 替代，带图标/git 状态 ---
# 安装：winget install eza-community.eza
# 只在交互式 shell 覆盖：非交互（agent 工具）保留原生 ls，
# 免得 ls -Recurse / -Filter 之类 PowerShell 参数失效。
if ($profileInteractive -and (Get-Command eza -ErrorAction SilentlyContinue)) {
    # 默认 ls 是 Get-ChildItem 的别名，别名优先级高于函数；不先删掉，下面的 function ls 永远不生效
    Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue
    # --icons=auto：非交互/不支持 VT 时自动关图标，避免乱码
    function ls  { eza --icons=auto --group-directories-first @args }
    function ll  { eza -l --icons=auto --group-directories-first --git @args }
    function la  { eza -la --icons=auto --group-directories-first --git @args }
    function lt  { eza --tree --level=2 --icons=auto @args }
}

# --- bat：cat 替代，带语法高亮/git 集成 ---
# 安装：winget install sharkdp.bat
# bat.exe 本身已可直接调用；不覆盖 cat（保留原生 cat 的管道/重定向行为）

# --- PSFzf：模糊查找，Ctrl+t 选文件 / Ctrl+r 搜历史 ---
# 安装：Install-Module PSFzf -Scope CurrentUser（依赖 fzf.exe：winget install junegunn.fzf）
# 仅交互式导入：PSFzf 要求 PSReadLine 已加载，且只在有终端时才有意义。
if ($profileInteractive -and (Get-Module -ListAvailable PSFzf) -and (Get-Command fzf -ErrorAction SilentlyContinue)) {
    Import-Module PSFzf
    Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
}

# --- 备份健康检查：一眼看活配置 vs 仓库、仓库 vs 远端 ---
# 本仓库定位是 backup（见 AGENTS.md），最怕“改完忘了同步”。跑这个就知道差多少。
function config-drift {
    $repo = "$env:USERPROFILE\Documents\Scripts\my-config"
    if (-not (Test-Path "$repo\.git")) { Write-Warning "找不到 git 仓库：$repo"; return }
    git -C $repo fetch --quiet 2>$null
    "== 活配置 vs 仓库（只预览，不复制；有差异会打出 WhatIf 行）=="
    & "$repo\sync.ps1" -WhatIf
    ""
    "== 未提交改动（工作区 -> HEAD）=="
    git -C $repo status --short
    ""
    "== 本地领先远端的提交（还没 push）=="
    git -C $repo log --oneline '@{u}..HEAD' 2>$null
    ""
    "== 与远端的差异统计 =="
    git -C $repo diff --stat '@{u}' 2>$null
    ""
    "提示：先跑 .\sync.ps1 把活配置备份进仓库，再 cd $repo && git add -A && git commit（sync.ps1 永不自动 commit）"
}
