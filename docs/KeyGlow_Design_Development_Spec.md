# KeyGlow 设计与开发文档（Keystroke Pro 1:1 复刻规格）

> 基于 `/Users/shuifa/Downloads/Keystroke Pro – press kit` 中的 10 张 macOS 截图、`2021-keystroke-pro-2@1080p.mp4` 预览视频与官方新闻稿分析，结合当前 `KeyGlow` macOS 工程基线编写。

---

## 1. 产品定位与当前工程基线分析

### 1.1 目标产品定位
**KeyGlow** 定位为一款轻量级 macOS 菜单栏按键可视化工具（复刻 Keystroke Pro v2 核心体验），服务于录屏教程、技术演讲、代码演示、远程协作与直播场景。核心价值在于**极致的拟物按键质感、丝滑的物理/3D 过渡动画、直观的多屏定位交互与零干扰的隐私保护**。

### 1.2 当前 KeyGlow 工程基线
当前工作区 `/Users/shuifa/workspace/KeyGlow` 为全新初始化的 SwiftUI macOS 工程：
- **工程格式**：Xcode 同步目录格式（`KeyGlow.xcodeproj/project.xcproj`），`KeyGlow/` 目录采用 folder-sync 自动纳入编译与资源。
- **编译配置**：`Swift 5.0`、`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`、`MACOSX_DEPLOYMENT_TARGET = 27.2`。
- **现状代码**：仅包含模板入口 `KeyGlowApp.swift`（`WindowGroup`）与占位 `ContentView.swift`，`AccentColor.colorset` 尚未配置颜色。
- **关键工程风险提示**：当前配置开启了 `ENABLE_APP_SANDBOX = YES`。若使用 `CGEvent.tapCreate` 或 `IOHIDManager` 进行全局键盘监听（Input Monitoring），在 macOS 上需明确评估沙盒权限与分发策略（详见证第 6 节）。

---

## 2. Press Kit 视觉资产与功能矩阵拆解

### 2.1 截图与视频逐项映射

| 素材来源 | 展示界面 / 场景 | 提取的关键功能与视觉要素 |
| :--- | :--- | :--- |
| `...-1.png` / `-6.png` | Settings → Appearance（浅色模式） | 顶部三段式图标 Tab；深色网格实时预览画布；Style / Size / Transition / Display Duration（乌龟↔兔子刻度滑块）；4 组带迷你键帽色块的配色下拉框 |
| `...-2.png` | 屏幕左下角悬浮窗（浅色边框） | 白色/浅灰外框容器；`caps lock` 左上角绿色发光 LED 指示灯；`caps lock` + `command` + `X` 组合键帽 |
| `...-3.png` | 按键材质特写（深色边框） | 3D 拟物键帽结构：顶面线性渐变、1px 顶部高光、底部立体键帽裙边（Lip/Skirt）、容器内凹阴影 |
| `...-4.png` | Settings → Displays（深色模式） | 深色主题窗口；多显示器等比例排列交互图（带 Dock 条示意与显示器名称）；每屏 8 个热区位置胶囊；底部每屏独立开关、`Position`（带方向箭头）与 `Spacing` |
| `...-5.png` | 屏幕右上角悬浮窗（iMac） | `Top Trailing` 位置展示 `caps lock` + `shift` + `I`；边缘安全间距效果 |
| `...-7.png` | `Agate Gray` 边框组合展示 | `Agate Gray`（玛瑙灰）边框 + `Space` 修饰键 + `Aluminium` 普通键 |
| `...-8.png` | Settings → General（浅色模式） | `Input Monitoring` 权限状态检测与跳转按钮、`Display Mode`（全部按键 / 仅修饰键）、`Autostart` 开机启动、可视化 `Hot Key` 组合键选择器 |
| `...-9.png` | 紫色主题修饰键效果 | `Modifier Color = Purple` 与 `Key Color = Space` 混搭效果，验证修饰键与普通键独立配色 |
| `...-10.png` | 全色板与特殊功能键总览 | 覆盖 10+ 种键帽配色、多种边框色，以及 `escape`、`tab`、`delete`、`return`、`space`、`launch pad`、`mission control`、`brightness`、`page up`、`home`、方向键等特殊按键图标与排版 |
| `2021-keystroke-pro-2@1080p.mp4` | 完整动态演示视频 | 确认 5 种 Transition 动画效果（Tick / Jump / Flip / Warp / Glue）、菜单栏 `⌘` 图标与右键/点击菜单结构、`Display Mode` 选项与多屏交互响应 |

### 2.2 核心功能清单

1. **菜单栏常驻与快速控制（Menu Bar App）**
   - 隐藏 Dock 图标（`LSUIElement = YES`），仅在系统状态栏显示 `⌘` 徽章图标。
   - **Option + 点击**菜单栏图标：一键启用 / 禁用监听（Quick-toggle）。
   - 左键菜单结构：
     - `✓ Enable Keystroke Pro`（对应 KeyGlow 开关）
     - 分割线
     - `Settings...`（快捷键 `⌘,`）
     - `About...`
     - 分割线
     - `Quit`（快捷键 `⌘Q`）
2. **全局键盘事件捕获与组合识别**
   - 支持修饰键实时点亮（`command`、`option`、`control`、`shift`、`caps lock`、`fn`）与主键组合展示（如 `⌘⌥A`、`⌃⇧X`）。
   - 支持 `Caps Lock` 锁定状态同步（绿点 LED 常亮/熄灭）。
   - **显示模式（Display Mode）**：
     - `Show all keystrokes`：显示所有单键与组合键。
     - `Show keystrokes with modifier only`：仅当按下修饰键或修饰键组合时显示（避免打字刷屏）。
   - **全局热键（Hot Key）**：自定义任意 `Shift / Control / Option / Command` 组合 + 主键，随时开关 KeyGlow。
   - **隐私保护（核心刚需）**：
     - 全程本地离线处理，不记录、不持久化任何按键历史。
     - **安全输入检测**：当焦点处于密码框或开启 Secure Input 时（`IsSecureEventInputEnabled()`），自动静默屏蔽所有事件捕获与浮窗展示。
3. **外观定制（Appearance）**
   - **Style（风格）**：`Skeuomorph`（核心拟物 3D 风格，重点复刻）、可扩展 `Flat`（扁平无裙边）/ `Minimal`（极简文字）。
   - **Size（尺寸）**：`Small`、`Medium`、`Regular`、`Large` 等预设缩放档位。
   - **Transition（动画）**：`Tick`、`Jump`、`Flip`、`Warp`、`Glue`（以及可选 `None` / `Fade`）。
   - **Display Duration（驻留时长）**：5 档离散滑块（如 `0.5s`、`0.75s`、`1s`、`1.5s`、`2.5s`），两侧配乌龟/兔子图标，下方实时显示 `1 second` 等文本。
   - **4 维独立配色**：
     - `Key Color`（普通键帽）
     - `Modifier Color`（修饰键：`cmd`、`option`、`control`、`shift`、`caps lock`）
     - `Escape Color`（`escape` 键独立高亮色，默认 `Accent Color`）
     - `Border Color`（外层托盘边框色）
4. **多显示器与智能定位（Displays）**
   - 自动读取 `NSScreen.screens` 布局，等比例绘制所有已连接显示器（含主屏 Dock 标识）。
   - 支持按显示器**独立启用/禁用**悬浮展示。
   - 每台显示器支持 **8 个智能锚点（Smart Positions）**，可通过预览图点击胶囊或底部下拉框切换：
     - 顶部：`Top Leading`、`Top Center`、`Top Trailing`
     - 中部：`Center Leading`、`Center Trailing`
     - 底部：`Bottom Leading`、`Bottom Center`、`Bottom Trailing`
   - 每台显示器独立设置 **Spacing（边距）**：如 `Compact`、`Regular`、`Large`（对应屏幕边缘安全内边距）。
5. **系统集成**
   - **Input Monitoring 权限引导**：检测权限状态，未授权时提示引导，提供 `System Settings...` 一键跳转隐私设置页（`x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent`）及 `(i)` 说明弹窗。
   - **Autostart**：`Launch app on login`（使用 `SMAppService.mainApp`）。
   - **Apple Shortcuts 支持**：通过 `AppIntents` 暴露 Enable / Disable / Toggle KeyGlow 动作。

---

## 3. UI 架构与窗口规范

### 3.1 悬浮展示浮窗（Overlay HUD Window）
- **窗口基类**：自定义 `NSPanel`（`.nonactivatingPanel` + `.borderless`）。
- **关键行为属性**：
  - `isOpaque = false`，`backgroundColor = .clear`，`hasShadow = false`（阴影由 SwiftUI 层精确绘制，避免双层阴影）。
  - `ignoresMouseEvents = true`（鼠标完全穿透，不影响演示点击）。
  - `level = .screenSaver`（或 `.statusBar + 1`，确保覆盖全屏应用与菜单栏，并可被全屏录屏软件采集）。
  - `collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]`。
- **多屏实例管理**：为每一个已启用的 `NSScreen` 维护独立（或共享视图模型绑定）的 `OverlayPanelController`，根据该屏幕 `visibleFrame`（或 `frame`）+ `Position` + `Spacing` 计算窗口锚点。注意：使用 `NSView` / SwiftUI `GeometryReader` 动态尺寸时，推荐固定一个足够容纳组合键的最大透明画布或动态更新 `panel.setFrame` 并按锚点对齐（左对齐/居中/右对齐），防止组合键增减时发生抖动。

### 3.2 设置窗口（Settings Window）
- **窗口规格**：
  - 标题：`KeyGlow Settings`（禁用全屏按钮，支持关闭、最小化）。
  - 建议尺寸：固定宽度 **`500 pt`**，高度随 Tab 自适应或固定约 **`660–720 pt`**（对比截图 1/4/8：窗口宽高比约为 `1 : 1.44`）。
- **结构分层（从上到下）**：
  1. **Unified Header & Tab Bar（高度 ~76 pt）**：
     - 居中标题 `KeyGlow Settings`（13pt Semibold）。
     - 3 个纵向图文 Tab 按钮：`General`（`gearshape`）、`Appearance`（`keyboard`）、`Displays`（`display.2`）。
     - 选中态：圆角矩形微弱底色胶囊 + **薄荷青（Accent Color）** 图标与文字。
  2. **Live Interactive Stage（高度 ~230 pt）**：
     - 全宽深色微网格背景（`#252525` + 极细点阵/网格纹理），底部带极淡径向暗角。
     - 在 `General` 和 `Appearance` 页：居中展示**实时拟物键帽预览**（当设置修改或实际敲击键盘时实时联动，且支持空闲演示循环或最近一次按键）。
     - 在 `Displays` 页：渲染**多屏等比例拓扑图**，支持直接点击各屏幕内的 8 个位置胶囊，以及悬停高亮显示屏幕名称。
  3. **Controls Area（Form Body）**：
     - 采用双栏对齐表单：左侧 `140–150 pt` 右对齐标签，右侧固定宽度 `~220–240 pt` 控件。
     - 分组之间使用 1pt 细线分隔（浅色 `#E5E5E5` / 深色 `#383838`）。
     - 自定义下拉选择器（Picker Pill）：白底/深灰底圆角框 + 左侧值 + 右侧 **薄荷青圆角胶囊双箭头（`chevron.up.chevron.down`）**，这是 Keystroke Pro 最具辨识度的 UI 细节。

### 3.3 三大 Tab 详细控件规格

#### A. General Tab
1. **Input Monitoring**：
   - 状态行：实心圆对勾图标（已授权 `#14E3BB`，未授权橙/红警告）+ `Access granted` / `Permission required`。
   - 说明文案（11pt Secondary）：`This app needs permission to monitor your keyboard input to display keystrokes.`
   - 操作行：`System Settings...` 按钮 + `info.circle` 按钮（点击弹出 Popover 解释为何需要输入监控以及 100% 本地隐私承诺）。
2. **Display Mode**：
   - 下拉菜单：`Show all keystrokes`、`Show keystrokes with modifier only`。
3. **Autostart**：
   - 自定义 Accent 色复选框 + `Launch app on login`。
4. **Hot Key**：
   - 自定义**内嵌式微缩键帽选择器**（深色圆角托盘内水平排列 5 颗控件）：
     - 4 颗可点击切换的修饰键：`shift ⇧`、`control ⌃`、`option ⌥`、`cmd ⌘`（未选中态半透明深灰底+暗字；选中态 `Aluminium` 银白亮起+深色字）。
     - 1 颗主键下拉框（如 `K` + 薄荷青双箭头）。
   - 下方提示文字：`⌥⌘K will turn the app on or off.`（动态随选中键位变化）。

#### B. Appearance Tab
1. **Style**：`Skeuomorph`（默认）、`Flat`（可选扩展）。
2. **Size**：`Small`、`Medium`、`Regular`、`Large`（对应高度与字体等比缩放）。
3. **Transition**：`Tick`、`Jump`、`Flip`、`Warp`、`Glue`。
4. **Display Duration**：5 档刻度滑块（`0.5s`, `0.75s`, `1.0s`, `1.5s`, `2.0s`），左端 `tortoise.fill`，右端 `hare.fill`，滑块下方居中显示当前时长文本（如 `1 second`）。
5. **Color Customization（4 行，每行带 `24x24 pt` 迷你实时键帽图标预览）**：
   - `Key Color`（图标显示 `A`）
   - `Modifier Color`（图标显示 `⌘`）
   - `Escape Color`（图标显示 `⎋`）
   - `Border Color`（图标显示外框缩略图）

#### C. Displays Tab
- 上方交互画布：将 `NSScreen.screens` 的外接矩形总边界归一化缩放至画布内（留 24pt 内边距）。每块屏幕绘制为圆角矩形（`cornerRadius: 6`），主屏底部绘制一条水平半透明 Dock 示意条。每块屏幕内部放置 8 个位置胶囊（`24x10 pt` 圆角矩形，选中态 `#01C8A3`，未选中态 `#8A8A8A`）。
- 下方屏幕列表卡片（每屏一张圆角卡片，最多滚动作列表）：
  - 左侧：Accent 复选框 + 显示器名称（`screen.localizedName`）。
  - 中间：`Position` 下拉框（选项带方向符号：`↖ Top Leading`、`↑ Top Center`、`↗ Top Trailing`、`← Center Leading`、`→ Center Trailing`、`↙ Bottom Leading`、`↓ Bottom Center`、`↘ Bottom Trailing`），下方小字副标题 `Position`。
  - 右侧：`Spacing` 下拉框（`Compact`、`Regular`、`Large`），下方小字副标题 `Spacing`。

---

## 4. 精准配色系统（Color Palette Specification）

以下色值均从 Press Kit 原图（2880×1800 sRGB）逐像素采样校准：

### 4.1 窗口与界面基础色（Chrome & Surfaces）

| 语义 Token | Light Mode (Hex) | Dark Mode (Hex) | 用途说明 |
| :--- | :--- | :--- | :--- |
| `AccentPrimary` | `#19E4BC` / `#14E3BB` | `#01C8A3` | 核心品牌薄荷青：Tab 激活态、下拉箭头徽章、复选框、Displays 选区胶囊 |
| `WindowHeaderBg` | `#FBFBFB` | `#363636` | 设置窗口顶部标题栏与 Tab 栏背景 |
| `WindowBodyBg` | `#F6F6F6` | `#292929` | 设置窗口下半部表单区域背景 |
| `TabActivePillBg` | `#EDEDED` | `#4A4A4A` | 顶部当前选中 Tab 的背景胶囊 |
| `PreviewCanvasBg` | `#252525` | `#242424` | 实时预览区与多屏拓扑图深色画布背景（叠加 4% 白色 8pt 点阵网格） |
| `DisplayCardBg` | `#FFFFFF` | `#323232` | Displays 页底部显示器配置卡片底色 |
| `DisplayRectFill` | `#474747` | `#474747` | 多屏拓扑图中的显示器矩形底色 |
| `ControlBg` | `#FFFFFF` | `#3C3C3C` | 下拉选择框背景 |
| `ControlBorder` | `#E0E0E0` | `#4D4D4D` | 下拉框与卡片 1px 描边 |
| `CapsLockLED` | `#6FDD19` | `#6FDD19` | Caps Lock 激活指示灯（配同色 4pt 外发光） |

### 4.2 键帽与边框主题色板（Keycap & Border Swatches）

每套拟物键帽颜色由 **4 个层级色值** 构成：`TopColor`（顶面顶部）、`BottomColor`（顶面底部）、`LipColor`（底部 3D 侧面裙边）与 `ForegroundColor`（文字/图标色）。

| 主题名称 | Top Color | Bottom Color | 3D Lip Color | 文字/图标色 | 备注 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Aluminium** | `#F5F5F5` | `#C7C7C7` | `#B1B1B1` | `#1D1D1D` | 默认普通键；Mac 铝制银白质感 |
| **Space** | `#3B3B3B` | `#252525` | `#1B1A1A` | `#FFFFFF` | 深空灰；`-1.png`/`-2.png` 默认修饰键 |
| **Agate Gray** | `#5A5A5A` | `#424242` | `#2E2E2E` | `#FFFFFF` | 玛瑙灰；也可作边框色 `#737373` |
| **Black** | `#242424` | `#141414` | `#0A0A0A` | `#FFFFFF` | 纯黑键帽 / 纯黑边框 `#1D1D1D` |
| **Accent Color** | `#19E4BC` | `#00CF96` | `#02B07F` | `#FFFFFF` | 品牌薄荷青；默认 Escape 键色 |
| **Blue** | `#4E74FA` | `#4567EC` | `#3452C9` | `#FFFFFF` | 宝蓝（`-10.png` Mission Control / Option） |
| **Purple** | `#7257F3` | `#6C4FFB` | `#5E48C7` | `#FFFFFF` | 紫罗兰（`-9.png` / `-10.png` Control / Caps Lock） |
| **Green** | `#7AD61E` | `#6AC700` | `#56A300` | `#FFFFFF` | 亮翠绿（`-10.png` Launchpad / U） |
| **Yellow** | `#FEB632` | `#FCAD26` | `#DD9E2A` | `#FFFFFF` | 琥珀黄（`-10.png` E 键） |
| **Orange** | `#FF7E34` | `#FF5D1F` | `#E35C19` | `#FFFFFF` | 活力橙（`-10.png` Brightness / Control） |
| **Magenta** | `#EA36CD` | `#D535BB` | `#B02599` | `#FFFFFF` | 霓虹品红（`-10.png` Page Up / Home） |
| **Red** | `#FF4F46` | `#F8453E` | `#CC302A` | `#FFFFFF` | 朱砂红（`-10.png` Space） |

**Border Color（外层托盘容器颜色）**：
- `Black`：`#1D1D1D`（约 92% 不透明度，带柔和阴影）
- `Space`：`#464646`（约 90% 不透明度）
- `Agate Gray`：`#737373`（约 90% 不透明度）
- `White`：`#F0F0F0`（浅色亚克力质感，见 `-2.png` 与视频 Jump 帧）

---

## 5. 核心视觉细节：拟物键帽渲染与 5 大过渡动画实现方案

这是复刻 Keystroke Pro 灵魂的核心所在。

### 5.1 拟物键帽（Skeuomorph Keycap）几何与分层规范
以 **Medium / Regular 尺寸**（基准键帽高度 **`H = 56 pt`**）为参考，其他尺寸等比缩放（`Small = 0.78x`、`Medium = 1.0x`、`Regular = 1.15x`、`Large = 1.35x`）：

1. **外层托盘（Container Tray）**：
   - 圆角矩形 `RoundedRectangle(cornerRadius: 14, style: .continuous)`（约为单键圆角的 `1.5x`）。
   - 内边距 `padding = 8 pt`，内部键帽间距 `spacing = 6 pt`。
   - 阴影：`shadow(color: .black.opacity(0.32), radius: 16, x: 0, y: 8)` + 内边缘极细高光（`1px` `.white.opacity(0.12)`）。
2. **单颗键帽 4 层绘制结构（ZStack）**：
   - **Layer 1（底座阴影与 3D 裙边 Lip）**：
     - 完整尺寸 `W × H`，圆角 `8 pt`，填充 `LipColor`，底部施加紧致接触阴影（`radius: 3, y: 2`）。
   - **Layer 2（键帽顶面 Key Face）**：
     - 底部上缩 **`4 pt`**（即有效顶面高度 `H - 4`，左右可微缩 `0.5 pt` 形成自然梯形倾角感），圆角 `7.5 pt`。
     - 填充垂直 `LinearGradient(colors: [TopColor, BottomColor], startPoint: .top, endPoint: .bottom)`。
   - **Layer 3（顶部高光倒角 Inner Bevel）**：
     - 对顶面叠加内描边（`strokeBorder`），使用垂直渐变 `.white.opacity(0.45)`（顶部）→ `.clear`（中部）→ `.black.opacity(0.15)`（底部），形成真实的物理斜角反光。
   - **Layer 4（键帽内容排版）**：
     - **普通字符键**（`A`、`X`、`U`、`1`）：方形 `W = H`，居中单字，SF Pro Rounded/Display Medium，`fontSize = H * 0.44`。
     - **修饰键**（`command`、`option`、`control`、`shift`、`caps lock`、`tab`、`return`、`delete`）：宽矩形 `W ≈ H * 1.45 ~ 1.75`。
       - **右上角**：SF Symbols / 等宽符号（`⌘`、`⌥`、`⌃`、`⇧`、`⇪`、`⇥`、`↩`、`⌫`），`padding(top: 7, trailing: 9)`。
       - **右下角**：小写英文名称（如 `command`、`caps lock`），`fontSize = H * 0.22`，`padding(bottom: 8, trailing: 9)`。
       - **特例 `caps lock`**：左上角额外绘制直径 `7 pt` 的圆形 LED（开启时 `#6FDD19` + 径向绿光辉；未激活时可暗色凹槽或隐藏）。
     - **Escape 键**：方形或微宽矩形，左上角 `⎋` 图标（或逆时针箭头 `escape` 图标），左下角 `escape` 文字。
     - **Space 键**：超宽矩形 `W ≈ H * 2.8`，居中 `space` 文字。

> **按压反馈动画（Key Down Micro-interaction）**：当同一按键处于持续按下（KeyDown）状态时，顶面 Layer 2 & 3 向下位移 **`2 pt`**（缩短裙边露白至 `2 pt`），释放（KeyUp）时以 `spring(response: 0.18, dampingFraction: 0.7)` 弹回，模拟真实机械按键行程！

### 5.2 五大过渡动画（Transition）精确实现参数

基于视频帧分析（`transitions_01`–`transitions_04`），5 种过渡均作用于**整个悬浮托盘容器（`KeycapContainerView`）**的入场（Insertion）与退场（Removal，或状态切换时）：

| 动画名称 | 物理视觉特征（视频实测） | SwiftUI / CoreAnimation 数学实现建议 |
| :--- | :--- | :--- |
| **1. Tick** | 垂直干脆步进滑入，带轻微速度残影感，无多余回弹 | **Offset + Opacity + Slight Scale**<br>入场：`offset(y: +24)` + `opacity(0)` → `offset(y: 0)` + `opacity(1)`<br>曲线：`spring(response: 0.22, dampingFraction: 0.86)`（高阻尼快速卡位）<br>退场：`offset(y: -12)` + `opacity(0)`（时长 `0.15s`） |
| **2. Jump** | 像弹簧一样向上轻跃并伴随轻微缩放弹跳 | **Scale + Vertical Bounce**<br>入场：`scaleEffect(0.75)` + `offset(y: +28)` + `opacity(0)` → 目标态<br>曲线：`spring(response: 0.32, dampingFraction: 0.58)`（低阻尼制造明显 Q 弹过冲 Jump 感）<br>退场：`scaleEffect(0.85)` + `opacity(0)` |
| **3. Flip** | 沿 Y 轴/X 轴 3D 透视翻转切入（见 `transitions_02` 第 3 行） | **3D Perspective Rotation (`rotation3DEffect`)**<br>入场：`rotation3DEffect(.degrees(45), axis: (x: 0.15, y: 1, z: 0), perspective: 0.45)` + `opacity(0)` → `0°`<br>曲线：`spring(response: 0.36, dampingFraction: 0.72)`<br>退场：`rotation3DEffect(.degrees(-35), axis: (x: 0, y: 1, z: 0), perspective: 0.45)` + `opacity(0)` |
| **4. Warp** | 从中心向前/上下挤压变形并伴随轻微 X 轴俯仰展开（见 `transitions_03` 第 1 行） | **Non-uniform Scale + X-Axis Perspective**<br>入场：`scaleEffect(x: 1.15, y: 0.45)` + `rotation3DEffect(.degrees(-28), axis: (x: 1, y: 0, z: 0), perspective: 0.5)` + `opacity(0)` → `(1, 1)` & `0°`<br>曲线：`spring(response: 0.30, dampingFraction: 0.68)` |
| **5. Glue** | 如橡胶粘附般顶部微倾拉伸，随后弹性回正（见 `transitions_04` 第 1 行） | **3D Top-Tilt + Rubber Shear/Stretch**<br>入场：`rotation3DEffect(.degrees(26), axis: (x: 1, y: 0, z: 0), anchor: .bottom, perspective: 0.4)` + `scaleEffect(x: 0.92, y: 1.08, anchor: .bottom)` + `opacity(0)` → 回正<br>曲线：`spring(response: 0.38, dampingFraction: 0.54)`（强弹性果冻回摆） |

**连续按键切换策略（Keystroke Merging & Lifecycle）**：
- 若距离上次按键 **< 合并窗口**（或修饰键保持按下，连续敲击字母键如 `⌘` + `C` → `⌘` + `V`）：保持容器存在，仅替换/刷新右侧普通键帽（附带短暂缩放脉冲 `1.06 -> 1.0`），并重置 `Display Duration` 倒计时器。
- 若独立单键连续输入（无修饰键且间隔 > 150ms）或新组合开始：直接替换为新组，触发选定的 `Transition` 入场动画（使用 `id(sequenceID)` 驱动 SwiftUI `AnyTransition`）。

---

## 6. 核心技术方案与关键难点（macOS 底层架构）

### 6.1 模块分层架构

```
KeyGlow/
├── App/
│   ├── KeyGlowApp.swift              # @main 入口，MenuBarExtra 或 NSApplicationDelegateAdaptor
│   ├── AppDelegate.swift             # 状态栏 NSStatusItem (支持 Option+Click)、Settings 窗口管理
│   └── AppIntents/                   # Apple Shortcuts 支持 (Toggle / Enable / Disable)
├── Core/
│   ├── InputMonitor/
│   │   ├── KeyboardMonitorService.swift  # CGEventTap + FlagsChanged + KeyDown/KeyUp 解析
│   │   ├── KeyCodeMapper.swift           # macOS Virtual KeyCode -> 显示字符/SF Symbol/键类型映射
│   │   ├── SecureInputDetector.swift     # Carbon HIToolbox IsSecureEventInputEnabled() 轮询/检测
│   │   └── PermissionManager.swift       # CGPreflightListenEventAccess / CGRequestListenEventAccess
│   ├── Overlay/
│   │   ├── OverlayWindowManager.swift    # 管理多块 NSScreen 对应的悬浮 NSPanel
│   │   └── KeystrokeOverlayPanel.swift   # 无焦点、穿透鼠标、全空间悬浮 NSPanel
│   └── Store/
│       └── SettingsStore.swift           # @Observable + UserDefaults/AppStorage 持久化模型
├── DesignSystem/
│   ├── KeyThemePalette.swift             # 第 4 节全部色值 Token 定义
│   ├── KeycapTransitions.swift           # Tick / Jump / Flip / Warp / Glue 五大 AnyTransition
│   └── CustomControls.swift              # 复刻薄荷青下拉选择器、离散刻度 Slider、复选框
└── UI/
    ├── Overlay/
    │   ├── KeystrokeContainerView.swift  # 托盘外框 + 动画容器
    │   └── SkeuomorphKeycapView.swift    # 拟物 3D 键帽绘制引擎
    └── Settings/
        ├── SettingsView.swift            # 统一头部 Tab + 舞台 + 内容容器
        ├── GeneralSettingsView.swift     # 权限、模式、开机启动、可视化 HotKey
        ├── AppearanceSettingsView.swift  # 风格、尺寸、动画、时长、4 维色板
        └── DisplaysSettingsView.swift    # 多屏交互拓扑图 + 每屏 Position/Spacing 卡片
```

### 6.2 关键技术要点与避坑指南

1. **沙盒（App Sandbox）与全局键盘监听冲突（重要）**：
   - `KeyGlow.xcodeproj` 当前默认 `ENABLE_APP_SANDBOX = YES`。
   - 在 macOS 中，`CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap, options: .listenOnly, ...)` 属于全局监听 API，**开启 App Sandbox 后在标准沙盒下往往无法接收其他应用的按键事件**（App Store 审核中此类全局按键监听通常使用 `IOHIDManager` 配合 `com.apple.security.temporary-exception` 或非沙盒 Developer ID 分发；若计划上架 Mac App Store，需尽早验证 `CGPreflightListenEventAccess()` / `IOHIDManager` 在沙盒内的实际表现，建议开发调试阶段先将 `ENABLE_APP_SANDBOX` 设为 `NO` 以打通事件流，再决定最终分发签名方案）。
2. **输入监控权限检测与引导**：
   - 使用 `CGPreflightListenEventAccess()` 判断是否已授予“输入监控（Input Monitoring）”权限；未授权时调用 `CGRequestListenEventAccess()` 或引导跳转系统设置：`NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!)`。
   - 权限授予后，macOS 常需监听轮询（每 1s 检查一次 `CGPreflightListenEventAccess()`），一旦变为 `true` 立即自动重建 `CGEventTap` 并更新 UI 为 `Access granted`，无需用户手动重启。
3. **安全输入字段（密码框）隐私屏蔽**：
   - 导入 `Carbon.HIToolbox`，在事件回调中调用 `IsSecureEventInputEnabled()`。
   - 若返回 `true`（例如焦点在登录密码框、Safari 密码框、终端 `sudo` 输入），**立即丢弃事件并强制隐藏当前悬浮窗**，确保密码零泄露。
4. **按键布局本地化映射（QWERTY / 德语 / 法语 / 中文输入法）**：
   - 不能硬编码 `keyCode -> "A"`。必须使用 `TISCopyCurrentKeyboardInputSource()` + `kTISPropertyUnicodeKeyLayoutData` 配合 `UCKeyTranslate` 将物理 `CGKeyCode` 动态翻译为当前系统输入法布局下的字符（忽略修饰键导致的 Shift/Option 变形符号，例如按下 `⌥⌘A` 时显示大写的 `A` 而不是 `å`）。
   - 对于功能键（`0x24 Return`、`0x30 Tab`、`0x33 Delete`、`0x35 Escape`、`0x31 Space`、方向键、F1–F12、媒体/亮度/Mission Control/Launchpad 键 `NX_KEYTYPE_*`），单独建立映射表输出对应的 SF Symbol 与语义标签。
5. **Menu Bar Option+Click 检测**：
   - SwiftUI 原生 `MenuBarExtra` 较难直接拦截 `Option + Click` 而不弹出菜单。推荐使用 `AppDelegate` 创建原生 `NSStatusBar.system.statusItem`，为其 `button` 设置 `sendAction(on: [.leftMouseUp, .rightMouseUp])`：检测到 `NSEvent.modifierFlags.contains(.option)` 时直接切换 `isEnabled` 并更新图标透明度/徽章状态；否则弹出 `NSMenu`。

---

## 7. 分阶段开发实施路线图（Milestones）

| 阶段 | 核心交付物 | 验收标准 |
| :--- | :--- | :--- |
| **Phase 1：设计系统与拟物引擎** | `KeyThemePalette`、`SkeuomorphKeycapView`、`KeystrokeContainerView`、5 种 `KeycapTransitions` | 静态 UI 与 10 张参考截图颜色/材质/比例一致；可在 Preview 中触发 5 种动画及按下微位移 |
| **Phase 2：全局输入监控与隐私引擎** | `PermissionManager`、`KeyboardMonitorService`、`KeyCodeMapper`、`SecureInputDetector` | 后台准确捕获单键/多修饰键组合/Caps Lock LED；在系统密码框内自动静默屏蔽；支持仅修饰键过滤与全局 HotKey |
| **Phase 3：多屏悬浮窗调度系统** | `OverlayWindowManager`、`KeystrokeOverlayPanel` | 鼠标穿透、全屏 App/Spaces 上方可见、多显示器独立按 8 锚点+3 档 Spacing 精确落位 |
| **Phase 4：设置界面与菜单栏集成** | `SettingsView`（General / Appearance / Displays）、`AppDelegate` 状态栏菜单、`SMAppService`、`AppIntents` | 复刻所有设置控件（含可视化 HotKey 与交互式多屏拓扑图）；Option+Click 开关；开机自启与快捷指令可用 |
| **Phase 5：打磨与测试** | `KeyGlowTests`（键码映射/配色/定位计算单测）、内存与 CPU 占用调优 | 连续高速打字无掉帧、CPU 常驻空闲 < 0.5%、无内存泄漏 |
