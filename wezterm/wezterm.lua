-- wezterm 配置 — 综合参考 prabirshrestha（tmux 键位）+ justjake（tab 栏配色）+ benbpyle（精简外观）
-- 真实生效路径：%USERPROFILE%\.config\wezterm\wezterm.lua
-- 保存即热重载，无需重启。文档：https://wezfurlong.org/wezterm/config/files.html

local wezterm = require 'wezterm'
local act = wezterm.action
local config = wezterm.config_builder()

-- ============================================================================
-- 基础
-- ============================================================================
-- 默认 shell：pwsh（解决启动进 cmd 的问题）
config.default_prog = { 'pwsh.exe', '-NoLogo' }

-- 字体：本机装的是 Consolas 系 Nerd Font，真名 CaskaydiaMono Nerd Font Mono
config.font = wezterm.font 'CaskaydiaMono Nerd Font Mono'
config.font_size = 12.0
config.line_height = 1.1

-- 主题：Tokyo Night Moon（比 Tokyo Night 略亮的深蓝，社区高人气）
config.color_scheme = 'Tokyo Night Moon'

-- ============================================================================
-- 外观
-- ============================================================================
-- 渲染：WebGpu 在本机跑 nvim 有轻微卡顿，先用 OpenGL + 60fps 更稳
config.front_end = 'OpenGL'
config.max_fps = 60
config.animation_fps = 1 -- 减少无谓动画重绘

-- 窗口内边距（用 cell 相对单位，缩放字号也协调）
config.window_padding = {
  left = '0.5cell',
  right = '0.5cell',
  top = '0.5cell',
  bottom = '0.5cell',
}

-- 光标
config.default_cursor_style = 'BlinkingBlock'
config.cursor_blink_rate = 800
config.cursor_thickness = '2'

-- 滚动
config.scrollback_lines = 10000
config.scroll_to_bottom_on_input = true

-- 关掉蜂鸣
config.audible_bell = 'Disabled'
-- 关闭关闭窗口确认
config.window_close_confirmation = 'NeverPrompt'

-- ============================================================================
-- Tab 栏（顶部自绘，多 tab；fancy 样式 + 活动 tab 跟 pane 同色）
-- ============================================================================
-- 顶部用 WezTerm 自己的 tab 栏：多个 tab 都显示，窗口按钮集成在同一条栏里
-- （Windows 原生标题栏没法放多个 tab，所以这里不是系统标题栏）
config.window_decorations = 'INTEGRATED_BUTTONS|RESIZE'
config.hide_tab_bar_if_only_one_tab = false
config.tab_bar_at_bottom = false
config.show_tabs_in_tab_bar = true
config.show_new_tab_button_in_tab_bar = true
-- fancy 是 WezTerm 原生样式，边缘/分隔比 retro 的圆润，更接近系统终端
config.use_fancy_tab_bar = true
config.tab_max_width = 40 -- 窄窗口时路径从左截断

-- Tokyo Night Moon：活动 tab 跟 pane 同色，非活动 tab/底栏更深，形成悬浮感
local PANE_BG = '#222436'   -- pane 背景，活动 tab 用这个
local TAB_BAR_BG = '#191b28' -- tab 栏背景，比 pane 深
local INACTIVE_TAB = '#1e2030'
local TAB_HOVER = '#2f334d'
local TAB_TEXT = '#c8d3f5'
local TAB_MUTED = '#828bb8'

config.colors = {
  tab_bar = {
    background = TAB_BAR_BG,
    inactive_tab_edge = INACTIVE_TAB,
    active_tab = {
      fg_color = TAB_TEXT,
      bg_color = PANE_BG,
      intensity = 'Bold',
    },
    inactive_tab = {
      fg_color = TAB_MUTED,
      bg_color = INACTIVE_TAB,
    },
    inactive_tab_hover = {
      fg_color = TAB_TEXT,
      bg_color = TAB_HOVER,
    },
    new_tab = {
      fg_color = TAB_MUTED,
      bg_color = TAB_BAR_BG,
    },
    new_tab_hover = {
      fg_color = TAB_TEXT,
      bg_color = TAB_HOVER,
    },
  },
  -- leader 等待后续按键时光标变色
  compose_cursor = '#82aaff',
}

-- window_frame：tab 栏/按钮底色用更深的栏色，活动 tab 才像浮在 pane 上
config.window_frame = {
  active_titlebar_bg = TAB_BAR_BG,
  inactive_titlebar_bg = TAB_BAR_BG,
  active_titlebar_fg = TAB_TEXT,
  inactive_titlebar_fg = TAB_MUTED,
  button_fg = TAB_MUTED,
  button_bg = TAB_BAR_BG,
  button_hover_fg = TAB_TEXT,
  button_hover_bg = TAB_HOVER,
  -- tab 栏用 Windows 系统默认 UI 字体（Segoe UI，常规字重）
  font = wezterm.font_with_fallback {
    { family = 'Segoe UI', weight = 'Regular' },
    { family = 'Microsoft YaHei UI', weight = 'Regular' },
  },
  font_size = 10.0,
}

-- ============================================================================
-- Tab 标签：只显示末级目录名；窗口标题仍显示完整路径
-- ============================================================================
-- 解析 cwd：WezTerm >= 20240127 返回 Url 对象（Lua 里 type 是 userdata），
-- 旧版返回 file:// 字符串。这里两种都兼容。
local function path_from_uri(cwd_uri)
  if not cwd_uri then return nil end
  local path
  if type(cwd_uri) == 'string' then
    path = cwd_uri:gsub('^file://[^/]*/', '')
  elseif cwd_uri.file_path then
    path = cwd_uri.file_path
  else
    return nil
  end
  path = path:gsub('\\', '/'):gsub('/$', ''):gsub('^/(%a:)', '%1')
  if path == '' then return nil end
  return path
end

-- home 目录缩写成 ~，让 tab 标签和窗口标题都短一点
local function pretty_path(path)
  if not path then return nil end
  local home = (os.getenv('USERPROFILE') or wezterm.home_dir or ''):gsub('\\', '/'):gsub('/$', '')
  if home ~= '' then
    if path:lower() == home:lower() then return '~' end
    if path:lower():sub(1, #home + 1) == home:lower() .. '/' then
      return '~/' .. path:sub(#home + 2)
    end
  end
  return path
end

-- leader+r 手动改过的 tab 名优先；否则用路径
local function tab_title(tab)
  local title = tab.tab_title
  if title and #title > 0 then return title end
  -- format-tab-title 拿到的是 PaneInformation 快照，只能读字段，不能调方法
  local path = pretty_path(path_from_uri(tab.active_pane.current_working_dir))
  if path then return path end
  return tab.active_pane.title
end

-- tab 标签只取最后一段路径；leader+r 手动改的名字原样显示
local function tab_label(tab)
  local manual = tab.tab_title
  if manual and #manual > 0 then return manual end
  local title = tab_title(tab)
  if title == '~' then return '~' end
  return title:match('[^/]+$') or title
end

-- 窗口标题（任务栏 / Alt-Tab）显示当前 tab 路径；多个 tab 时带序号
wezterm.on('format-window-title', function(tab, pane, tabs, panes, cfg)
  local title = tab_title(tab)
  if #tabs > 1 then
    title = string.format('[%d/%d] %s', tab.tab_index + 1, #tabs, title)
  end
  return title
end)

wezterm.on('format-tab-title', function(tab, tabs, panes, cfg, hover, max_width)
  local title = tab_label(tab)
  -- 序号跟快捷键一致：Ctrl+a 1 切到 1，Ctrl+a 0 切到 10
  local index = tab.tab_index + 1
  local prefix = tostring(index) .. ' '
  local width = tonumber(max_width) or 40
  -- 兜底截断：目录名极长时保留尾部
  local trimmed = wezterm.truncate_left(title, math.max(1, width - #prefix - 2))
  local format = { { Text = ' ' .. prefix .. trimmed .. ' ' } }
  -- 最后一个 tab 右侧补 padding，颜色跟 tab 栏背景一致
  if tab.tab_index + 1 ~= #tabs then
    table.insert(format, { Background = { Color = TAB_BAR_BG } })
    table.insert(format, { Text = ' ' })
  end
  return format
end)

-- ============================================================================
-- 键位：tmux 风格（学 prabirshrestha），leader = Ctrl+a
-- 关掉默认键位从零定义，逻辑干净、可迁移
-- ============================================================================
config.leader = { key = 'a', mods = 'CTRL', timeout_milliseconds = 1000 }
config.disable_default_key_bindings = true

config.keys = {
  -- 连按 Ctrl+a Ctrl+a 发送字面 Ctrl+a 给终端
  { key = 'a', mods = 'LEADER|CTRL', action = act { SendString = '\x01' } },

  -- 分屏：leader+- 上下分，leader+\ 左右分
  { key = '-', mods = 'LEADER', action = act { SplitVertical = { domain = 'CurrentPaneDomain' } } },
  { key = '\\', mods = 'LEADER', action = act { SplitHorizontal = { domain = 'CurrentPaneDomain' } } },

  -- pane 导航：leader+hjkl
  { key = 'h', mods = 'LEADER', action = act { ActivatePaneDirection = 'Left' } },
  { key = 'j', mods = 'LEADER', action = act { ActivatePaneDirection = 'Down' } },
  { key = 'k', mods = 'LEADER', action = act { ActivatePaneDirection = 'Up' } },
  { key = 'l', mods = 'LEADER', action = act { ActivatePaneDirection = 'Right' } },

  -- pane 调大小：leader+Shift+hjkl
  { key = 'H', mods = 'LEADER|SHIFT', action = act { AdjustPaneSize = { 'Left', 3 } } },
  { key = 'J', mods = 'LEADER|SHIFT', action = act { AdjustPaneSize = { 'Down', 3 } } },
  { key = 'K', mods = 'LEADER|SHIFT', action = act { AdjustPaneSize = { 'Up', 3 } } },
  { key = 'L', mods = 'LEADER|SHIFT', action = act { AdjustPaneSize = { 'Right', 3 } } },

  -- 放大/还原当前 pane：leader+z
  { key = 'z', mods = 'LEADER', action = 'TogglePaneZoomState' },

  -- 关闭当前 pane：leader+x；关闭当前 tab：leader+Shift+&
  { key = 'x', mods = 'LEADER', action = act { CloseCurrentPane = { confirm = true } } },
  { key = '&', mods = 'LEADER|SHIFT', action = act { CloseCurrentTab = { confirm = true } } },

  -- 新建 tab：leader+c
  { key = 'c', mods = 'LEADER', action = act { SpawnTab = 'CurrentPaneDomain' } },
  -- 按 tab 标签上的序号切 tab：leader+1..9，leader+0 是第 10 个
  { key = '1', mods = 'LEADER', action = act { ActivateTab = 0 } },
  { key = '2', mods = 'LEADER', action = act { ActivateTab = 1 } },
  { key = '3', mods = 'LEADER', action = act { ActivateTab = 2 } },
  { key = '4', mods = 'LEADER', action = act { ActivateTab = 3 } },
  { key = '5', mods = 'LEADER', action = act { ActivateTab = 4 } },
  { key = '6', mods = 'LEADER', action = act { ActivateTab = 5 } },
  { key = '7', mods = 'LEADER', action = act { ActivateTab = 6 } },
  { key = '8', mods = 'LEADER', action = act { ActivateTab = 7 } },
  { key = '9', mods = 'LEADER', action = act { ActivateTab = 8 } },
  { key = '0', mods = 'LEADER', action = act { ActivateTab = 9 } }, -- 第 10 个 tab
  -- 前后切 tab：leader+n / leader+p
  { key = 'n', mods = 'LEADER', action = act.ActivateTabRelative(1) },
  { key = 'p', mods = 'LEADER', action = act.ActivateTabRelative(-1) },

  -- 重命名 tab：leader+r
  {
    key = 'r',
    mods = 'LEADER',
    action = act.PromptInputLine {
      description = '输入新 tab 名称',
      action = wezterm.action_callback(function(window, pane, line)
        if line then
          window:active_tab():set_title(line)
        end
      end),
    },
  },

  -- 复制模式：leader+[（同 tmux）
  { key = '[', mods = 'LEADER', action = act.ActivateCopyMode },
  -- 快速选择：leader+f（正则挑 URL/路径/哈希）
  { key = 'f', mods = 'LEADER', action = act.QuickSelect },

  -- 复制/粘贴：Ctrl+Shift+c / Ctrl+Shift+v
  { key = 'c', mods = 'CTRL|SHIFT', action = act.CopyTo 'Clipboard' },
  { key = 'v', mods = 'CTRL|SHIFT', action = act.PasteFrom 'Clipboard' },

  -- 命令面板：Ctrl+Shift+P（IntelliJ Actions 风格，忘了按键就在这 fuzzy 搜命令名）
  -- 面板里每条命令右侧会显示对应快捷键
  { key = 'p', mods = 'CTRL|SHIFT', action = act.ActivateCommandPalette },

  -- 全屏：Ctrl+Shift+n
  { key = 'n', mods = 'CTRL|SHIFT', action = 'ToggleFullScreen' },

  -- 字体缩放：Ctrl+Shift+= / - / 0
  { key = '=', mods = 'CTRL|SHIFT', action = 'IncreaseFontSize' },
  { key = '-', mods = 'CTRL|SHIFT', action = 'DecreaseFontSize' },
  { key = '0', mods = 'CTRL|SHIFT', action = 'ResetFontSize' },
}

-- 复制模式保留 WezTerm 默认键位：默认表已包含 hjkl/w/b/0/$/v/V/Esc，
-- 以及 y 复制、/ 搜索、翻页等；整体覆盖 copy_mode 会把这些默认绑定丢掉。

return config
