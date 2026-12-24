# AGENTS.md — oh-my-Config 仓库上下文

远端：`https://github.com/pyman666/oh-my-Config.git`（私有，按私有仓库对待）。
本仓库是各 app 配置的 **git 备份/参考**，不是一键部署。变更历史看 `git log`。

## 1. 定位与组件归属

**不做 symlink / junction / bootstrap 的"一键配置"系统。** 原生路径是唯一编辑入口，repo 是备份。
理由：真正高配置的只有 nvim（已独立 repo 解决）；其余 app 只有几行配置，维护链接的成本大于收益，且"链接断了"比"忘了同步"更致命。环境变量路由（`XDG_CONFIG_HOME` / `GIT_CONFIG_GLOBAL` / `VIMINIT`）和 chezmoi 都评估过，不引入。

| 组件 | 处理方式 |
|---|---|
| nvim | 独立 repo `oh-my-Neovim`（`~/nvim` junction 到 `%LOCALAPPDATA%\nvim`），不并入、不用 submodule |
| im-switch.vim / im-switch.nvim | 独立 repo，由 vim-plug / lazy.nvim 自动安装 |
| vimrc / _ideavimrc / pwsh profile | dot-source 桩，repo 副本即活配置（见 §5） |
| claude / opencode / pi / agy / vscode / windows-terminal / wezterm / herdr | `sync.ps1` 单向复制（见 §3） |
| Copilot CLI | `copilot/settings.json` 由 `sync.ps1` 整文件复制（见 §3） |
| zsh / kitty / ghostty | 纯参考（macOS/WSL），Windows 上无生效文件 |
| git | **不同步**：`~/.gitconfig` 含公司内网地址和工作邮箱 |

## 2. 活配置位置

- Vim：`~/.vimrc`、`~/_ideavimrc`、`~/vimfiles/`
- claude / pi：`~/.claude/`、`~/.pi/`
- agy：`~/.gemini/config/`（`config.json`、`GEMINI.md`）
- Copilot CLI：`~\.copilot\settings.json`（设置 `COPILOT_HOME` 时用该目录）
- opencode：`~/.config/opencode/`
- VSCode：`%APPDATA%\Code\User\settings.json`
- pwsh：`~/Documents/PowerShell/`（已做桩）；`~/Documents/WindowsPowerShell/`（5.1，仍是独立明文）
- herdr：`%APPDATA%\herdr\config.toml`（Windows 不读 `~/.config/herdr/`）

提交前注意 secret / 绝对路径：claude/opencode settings 里的 key 已改为读环境变量，VSCode settings 有绝对路径。不要把明文 secret 提交进 repo。

## 3. sync.ps1

原生（live）→ repo 单向复制，**从不自动 commit**。

- `.\sync.ps1`：活配置备份进 repo（日常操作）
- `.\sync.ps1 -Pull`：repo → 活配置（新机/回滚用；会覆盖本机，跑前先 `-WhatIf`）
- `-WhatIf` 只预览；`-Verbose` 额外列出已一致的文件

覆盖：claude、copilot、opencode、pi、agy、vscode、windows-terminal、wezterm、herdr。
不在表里：pwsh / vim（桩）、git（含公司信息）、`claude/get-key.bat`（换机时手动放）。
pwsh 里另有 `config-drift`：一次看活配置 vs 仓库、未提交改动、未 push、与远端差异。

Copilot CLI 的路径优先用 `COPILOT_HOME`，否则用 `~\.copilot`。`-Pull` 会整份覆盖设置（包括 Herdr hook）；备份后检查并脱敏 hook 中的机器专属路径。CLI 自管的 `config.json`、登录状态和会话数据不纳入同步。

agy 只同步 `~/.gemini/config/` 下的 `config.json` 和 `GEMINI.md`。`~/.gemini/antigravity-cli/settings.json` 每次弹窗授权都会变动，`hooks.json` 含 Herdr 自动注入的本机绝对路径，`skills/` 为指向外部目录的链接，均不纳入同步。

## 4. .gitignore

仍是黑名单模板，**不是白名单**，`local/` 不会自动忽略——放 secret 或机器专属值前自己加规则。
`*.md` 默认忽略（仅放行 `README.md`、`README.zh-CN.md`、`GEMINI.md`），新增其他需入库的 `.md` 需补 `!` 规则或 `git add -f`。
白名单方案评估过未实施；若要启用：`!*/` 必须先放行目录遍历，具体文件写 `!vim/**` 这种形式，`local/` 由 `*` 天然忽略。
本机专属值沿用 nvim `machine.lua` 模式：`*.example` 进 git，真实值 gitignore。

## 5. dot-source 桩

| 原生路径 | 内容 |
|---|---|
| `~\Documents\PowerShell\Microsoft.PowerShell_profile.ps1` | `. "$env:USERPROFILE\Documents\Scripts\my-config\pwsh\Microsoft.PowerShell_profile.ps1"` |
| `~\.vimrc` | `source ~/Documents/Scripts/my-config/vim/.vimrc` |
| `~\_ideavimrc` | `source ~/Documents/Scripts/my-config/vim/_ideavimrc`（IdeaVim 独立配置，**不** source `~/.vimrc`） |

局限：只适用于支持 `source` / include 的 app；JSON/TOML 类走 `sync.ps1` 或手动合并。

## 6. shell 统一为 pwsh

目标：agent 的输入框 `!` 和工具 shell 都用 PowerShell 7（`pwsh`）。

| app | 机制 |
|---|---|
| opencode | `opencode.json` 顶层 `"shell": "pwsh"` |
| pi | `settings.json` 的 `shellPath`：`~/AppData/Local/Microsoft/WindowsApps/pwsh.exe`（不展开 `%LOCALAPPDATA%`） |
| claude | `defaultShell: "powershell"` + `CLAUDE_CODE_USE_POWERSHELL_TOOL=1`；`permissions.allow` 需同时有 `PowerShell(...)` |
| Copilot CLI | Windows 优先用 `PATH` 上的 `pwsh.exe`，找不到则用 Windows PowerShell 5.1；`powershellFlags` 只控制启动参数。沙箱不支持 Microsoft Store 版 pwsh |
| agy | Windows 下工具 shell 固定为 Windows PowerShell 5.1，无切换 `pwsh` 配置项 |
| herdr | `[terminal] default_shell = "pwsh"`（`[[keys.command]]` 仍走 `cmd.exe /d /c`） |
| wezterm | `config.default_prog = { 'pwsh.exe', '-NoLogo' }` |

取舍：pi 的内置工具名仍叫 `bash`，模型可能按 bash 语法写命令；`pwsh -lc` 不是合法参数（用 `-c`）。

## 7. 硬约束

- 每次 repo 配置改动或者本地配置改动，不自动进行 repo 和本地的 sync，用户自己 sync。
- 未经用户确认，不要改各 app 的实际生效配置（`~/.vimrc`、`~/.claude/*`、`~/.config/opencode/*`、VSCode settings 等）。
- 不提交 secret 或机器专属绝对路径；必须纳入时先脱敏或放 `local/`。
- 用户偏好：方案越简单越好，不引入不必要的工具、守护进程或复杂机制。
- im-switch.vim / im-switch.nvim 两条底线：① 按 `Esc` 离开插入模式后必须是英文输入法；② Vim 全程不卡顿（只许异步 job，禁止同步 shell）。`/` `?` 搜索切中文也必须在这两条之下；`f{char}` 无法输入中文是固有取舍，不是 bug。
- 升级为一键部署的触发条件：常用机器 ≥ 3 台、某个小配置变复杂、经常忘记备份导致 repo 失去参考价值。
