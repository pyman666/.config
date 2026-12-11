# oh-my-Config

<div align="center">
  <img src="https://pbs.twimg.com/media/HZPS1iAbgAAUZlH?format=png&name=large" alt="pwsh 启动画面" width="800" />
  <br />
  <sub>Windows Terminal + pwsh：盘龙 ASCII + 竖排「昭昭日月 / 故国有明」</sub>
</div>

<div align="center">
  <img src="https://img.shields.io/badge/PowerShell-7%2B-5391FE?logo=powershell&logoColor=white" alt="PowerShell" />
  <img src="https://img.shields.io/badge/Windows-11-0078D4?logo=windows&logoColor=white" alt="Windows" />
  <img src="https://img.shields.io/badge/Vim-%E2%9C%93-019733?logo=vim&logoColor=white" alt="Vim" />
  <img src="https://img.shields.io/badge/Git-backup-F05032?logo=git&logoColor=white" alt="Git" />
</div>

个人配置的 git 备份与同步仓库。Windows 为主，兼顾 macOS / Linux 参考。

## 定位

**backup 优先，不是一键部署。** Windows 上各 app 配置散落在 `%APPDATA%`、`~/.claude`、`~/Documents/PowerShell` 等各自目录，没有统一的 `~/.config`，所以做不到 Linux 那种 `git pull` 即全部生效。仓库用作备份和参考，换机时按需恢复。

详细的设计决策与取舍见 [AGENTS.md](AGENTS.md)。

## 同步方式

**1. dot-source 桩（改 repo 保存即生效）**

原生支持 include 的 app，原生路径只放一行桩文件 source 到本仓库副本。repo 就是活配置，无两份副本。

- pwsh profile：`~\Documents\PowerShell\Microsoft.PowerShell_profile.ps1` → `pwsh/Microsoft.PowerShell_profile.ps1`
- vimrc：`~\.vimrc` → `vim/.vimrc`；`~\_ideavimrc` → `vim/_ideavimrc`（IdeaVim 独立配置，不 source `.vimrc`）

**2. `sync.ps1` 单向复制**

没有 include 机制的 app（claude / copilot / opencode / pi / vscode / windows-terminal / wezterm / herdr）走脚本单向复制。方向遵循 git 语义：**本地是活配置、repo 是备份**。`git/gitconfig` 刻意不同步（含公司内网地址和工作邮箱）。

```powershell
.\sync.ps1              # 本地 -> repo，备份活配置（日常操作）
.\sync.ps1 -Pull        # repo -> 本地，恢复到本机（新机器/回滚，危险，先 -WhatIf）
.\sync.ps1 -WhatIf      # 预览
```

脚本**从不自动 commit**，备份跑完按提示 review diff 再手动提交。

**Copilot CLI**

[`copilot/settings.json`](copilot/settings.json) 开启页脚的上下文用量和 Copilot 套餐用量，并关闭提交时自动添加的 `Co-authored-by` trailer。`sync.ps1` 对应 `~\.copilot\settings.json`（如设置了 `COPILOT_HOME`，则用该目录下的 `settings.json`）。与其他配置一样整文件复制：`-Pull` 会覆盖已有设置和 Herdr hook；备份后需检查 hook 中的机器专属绝对路径，不要直接提交。CLI 管理的 `config.json`、登录状态和会话不入库。

## 启动画面

pwsh 交互式启动时先打印盘龙 ASCII（图案与 nvim dashboard 的 header 同源，见 [`pwsh/dragon.txt`](pwsh/dragon.txt)），右侧竖排两列、右起读「昭昭日月 / 故国有明」。上图为实际效果。

- 颜色：龙 `#ff5555`，字 `#e0af68`。
- `clear` / `cls` / `Ctrl+L` 清屏后自动重打。
- 只在交互式终端显示；agent 工具、重定向输出不打印，避免污染命令结果。
- 逻辑在 [`pwsh/Microsoft.PowerShell_profile.ps1`](pwsh/Microsoft.PowerShell_profile.ps1) 的 `Show-Banner`。

## 换机恢复

```powershell
git clone <repo> ~/Documents/Scripts/my-config
cd ~/Documents/Scripts/my-config
.\sync.ps1 -Pull     # 把 repo 副本铺到各原生路径（默认方向是反向备份，别用错）
```

pwsh / vim 的桩需要手动重建（pwsh 一个、vim 两个，见 AGENTS.md 第 9 节）。nvim 是独立 repo `oh-my-Neovim`，单独 clone。

## 注意

- **不要把 secret 或机器专属绝对路径提交进仓库。** 含密钥的配置已改为读环境变量；如需纳入其他含 secret 文件，先脱敏或放 `local/` 并自己加 `.gitignore` 规则（当前是黑名单，不会自动忽略 `local/`）。
- 只有 `sync.ps1` 映射表中的文件会由脚本复制。
- 各工具选择 pwsh 的机制和限制见 AGENTS.md 第 6 节。
