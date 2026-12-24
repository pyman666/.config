# CLI 全局执行规范

- **严禁用终端命令（`run_command`）查目录或读工作区文件**：
  - 当前 CLI 未挂载 `list_dir` 工具，但调用 `run_command`（如 `Get-ChildItem`、`dir`、`ls`、`rg`、`Get-Content`）会触发权限弹窗打断用户。
  - 凡是读取工作区内的代码、配置、文档，**必须直接使用 `read_file`**（若不确定文件名，优先根据上下文、仓库名或常见插件目录结构如 `lua/<plugin>/init.lua`、`README.md` 直接用 `read_file` 探测，禁止先跑 `Get-ChildItem` 列目录）。
  - 修改和创建工作区内文件**必须使用 `edit_file` / `write_file`**。
- **终端命令保持极简与可前缀匹配**：
  - 仅在真正需要执行构建、测试、外部 CLI 工具时才调用 `run_command`。
  - 保持单条命令简洁独立，避免拼接超长的 PowerShell `ForEach-Object` 单行复合脚本，不要用 `Write-Host` 分隔多条不相关的命令，以便 CLI 的白名单前缀匹配生效。
- **工作区外全局文件（如 `SKILL.md`）读取回退**：
  - 当需要读取工作区外的全局技能文件（如 `SKILL.md` 及其同级 `references/`、`scripts/` 文件）时，优先调用 `read_file`；若遇到 `Permission denied`（受 `nonWorkspaceFileAccessPolicy` 限制），再改用终端只读命令（如 `Get-Content -Raw -Encoding UTF8 "<完整路径>"`）读取并继续流程，不要中断对话向用户索要文件内容。
