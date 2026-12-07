# oh-my-Config

个人配置的 git 备份与同步仓库。Windows 为主，兼顾 macOS / Linux 参考。

## 定位

**backup 优先，不是一键部署。** Windows 上各 app 配置散落在 `%APPDATA%`、`~/.codex`、`~/.claude`、`~/Documents/PowerShell` 等各自目录，没有统一的 `~/.config`，所以做不到 Linux 那种 `git pull` 即全部生效。仓库作为唯一编辑入口和参考快照，换机时按需复制或跑同步脚本。

详细的设计决策与取舍见 [AGENTS.md](AGENTS.md)。

## 同步方式

配置分两类，对应两种机制：

**1. dot-source 桩（改 repo 保存即生效）**

原生支持 include 的 app，原生路径只放一行桩文件 source 到本仓库副本。repo 就是活配置，无两份副本。

- pwsh profile：`~\Documents\PowerShell\Microsoft.PowerShell_profile.ps1` → `pwsh/Microsoft.PowerShell_profile.ps1`
- vimrc：`~\.vimrc` → `vim/.vimrc`；`~\_ideavimrc` → `vim/_ideavimrc`（IdeaVim 独立配置，不 source `.vimrc`）

**2. `sync.ps1` 单向复制（其余 app）**

没有 include 机制的 app（codex / claude / opencode / pi / vscode / windows-terminal / wezterm / herdr）走脚本单向复制。方向遵循 git 语义：**本地是活配置、repo 是备份**。`git/gitconfig` 刻意不同步（含公司内网地址和工作邮箱）。

```powershell
.\sync.ps1              # 本地 -> repo，备份活配置（日常操作）
.\sync.ps1 -Pull        # repo -> 本地，恢复到本机（新机器/回滚，危险，先 -WhatIf）
.\sync.ps1 -WhatIf      # 预览
```

脚本**从不自动 commit**，备份跑完按提示 review diff 再手动提交。

## 换机恢复

```powershell
git clone <repo> ~/Documents/Scripts/my-config
cd ~/Documents/Scripts/my-config
.\sync.ps1 -Pull     # 把 repo 副本铺到各原生路径（默认方向是反向备份，别用错）
```

pwsh / vim 的桩需要手动重建（pwsh 一个、vim 两个，见 AGENTS.md 第 9 节）。nvim 是独立 repo `oh-my-Neovim`，单独 clone。

## 注意

- **不要把 secret 或机器专属绝对路径提交进仓库。** 含密钥的配置已改为读环境变量；如需纳入其他含 secret 文件，先脱敏或放 `local/` 并自己加 `.gitignore` 规则（当前是黑名单，不会自动忽略 `local/`）。
- 新增要同步的文件，先加进 `sync.ps1` 的映射表才会被跟踪。
- 各 agent（opencode / pi / claude / codex / herdr / wezterm）的 shell 已统一为 pwsh，机制和已知取舍见 AGENTS.md 第 10 节。
