# 项目质量总账 / Project quality ledger

参考版本：Windows 11 26H2 Build 26300.9974。初始功能基线：[05ceaa169804](https://github.com/YohakuSama/KDE-Windows-Modern/commit/05ceaa16980417c41744de7945484c23c05a6d1f)；架构复核基线：[f54fb1f2f7ab](https://github.com/YohakuSama/KDE-Windows-Modern/commit/f54fb1f2f7ab800b5127f653065d0e9c3d32d35b)（2026-11-27，testing）。目标平台为 KDE Plasma 6 / KWin，优先维护者的 NixOS、Wayland 与 150% 缩放环境。

本文件是项目任务、源码状态、已知差距、优先级和实机验收记录的唯一维护入口。各模块文档继续保存原始证据、详细技术约定和研究历史，不再各自维护完成度。目标是在项目范围内还原原版视觉、布局、功能、交互和动画，兼顾资源来源、性能与稳定性。保留 KDE 的真实服务和原生动作；不添加虚假 Windows 服务、推广内容或重复后端。对宿主限制、不能等效的功能和范围变更，记录依据并取得维护者确认，不自行降低验收标准。

## 统计规则

- I（已实现）：已实现该行定义的有界源码路径。有参考资料或已有实现记录支持；不表示该功能所有输入、所有原版细节或实机均已验证。仅在该行已知的实现缺口解决后标 I；有新差异时重新打开。
- P（部分完成）：已有实现，但仍有明确源码缺口、原版参数/行为证据不足，或适配方案未完成。即使界面已经出现，也不能标 I。
- O（未完成）：已知有一项必要功能/实现缺失。局部诊断、样本或基础设施不等于该项完成。
- U（待盘点）：当前尚无充分的逐项审查，不能推断缺失或完成。REF 表示仍需原版证据；不阻塞其他独立任务。
- 统计固定编号的任务范围，不统计提交数、代码行数或对话数。表中 I/N 为已实现任务范围占比，不是视觉相似度、全项目工程量百分比或剩余时间估计。P 不折算为 50% 或 99%。任务细化时保留原编号或明确映射，记录统计口径变更，禁止用拆分简单任务提高比例。
- 源码完成和实机验收独立记录。实机状态只有 Pending / Pass / Fail / Not applicable（须维护者确认范围）。本基线全部 Pending：当前尚无与该提交对应、覆盖目标环境的完整验收记录。未验收不表示测试失败。只有维护者提供实际环境、提交、场景和结果后才能记 Pass。发现源码差距则同时将对应 I 改回 P/O。
- 源码 100% 需要所有适用任务范围完成、未盘点项和阻塞项清零、参考依据与静态检查覆盖完成。实机 100% 需要适用场景全部通过。达到任务范围占比 100% 不能自动声明像素级相同、稳定发布或免除实机验收。

首次为文档与现有选定实现的基线整理，沿用旧总账 12 项 A01–A12 和 19 项 D01–D19 的原状态，其他项目按当前文档和已知实现保守标记。没有进行全仓库逐文件验证、构建、自动化测试、CI 或实机验证；未核对项目不得当作已确认不存在问题。原始布局压缩包 SHA-256 为 c0e66b05371a0ea1f6447146d21c2b835083c35d448b4e5a0428cda66f315450，首次整理时记录与仓库档案一致。完整原始 PRI/XBF 继续留在维护者私有资料中，仓库只保存可追溯元数据和独立实现。本次进一步核对目录、文件身份和关键实现，见架构复核章节；未完成全仓库逐文件语义审查或重新解析全部原版档案。

## 当前总览

| 工作块 | 优先级 | I | P | O | U | 合计 | I/N |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| [01 全局视觉规范与布局](#block-01) | P0 | 1 | 5 | 0 | 0 | 6 | 16.7% |
| [02 原始图标与光标](#block-02) | P0 | 1 | 4 | 0 | 0 | 5 | 20.0% |
| [03 基础控件与菜单](#block-03) | P0 | 1 | 3 | 0 | 0 | 4 | 25.0% |
| [04 动态配色与材质](#block-04) | P0 | 17 | 7 | 0 | 0 | 24 | 70.8% |
| [05 任务栏与系统托盘](#block-05) | P1 | 1 | 6 | 0 | 0 | 7 | 14.3% |
| [06 开始菜单与搜索](#block-06) | P1 | 4 | 3 | 0 | 0 | 7 | 57.1% |
| [07 快捷中心与通知中心](#block-07) | P1 | 11 | 4 | 0 | 0 | 15 | 73.3% |
| [08 窗口管理与动画](#block-08) | P1 | 2 | 7 | 0 | 0 | 9 | 22.2% |
| [09 锁屏、登录及启动外观](#block-09) | P1 | 0 | 4 | 0 | 0 | 4 | 0.0% |
| [10 文件管理器与终端](#block-10) | P2 | 0 | 5 | 0 | 0 | 5 | 0.0% |
| [11 安装、兼容性与性能](#block-11) | P2（稳定性问题即时处理） | 2 | 6 | 0 | 0 | 8 | 25.0% |
| 总计 | | 40 | 54 | 0 | 0 | 94 | 42.6% |

实机验收：94 项 Pending，0 项有本基线对应的 Pass 记录。新增 4 项架构任务，Q11/V04 从 U 更新为 P；未因文档整理增加 I。任务范围仍可随有证据的遗漏补充，不宣称已列尽全部目标差距。已有功能和源码优势见各行现状，不将 P 项解释为从零开发。

## 模块化源码迁移

维护者确认在 testing 中优先优化架构，再推进各功能还原。按公共核心、功能模块、平台适配与安装管理组织源码。所有任务完成并由维护者独立测试通过后，再由维护者决定创建新仓库。现阶段禁止创建新仓库或合并 main。

首批采用低风险、内容不变的源码迁移：[core](../core/README.md) 管理公共源码，[modules](../modules/README.md) 管理开始菜单、搜索、任务视图、显示桌面、日历、通知等功能源码。原生 Plasma 路径暂为生成镜像，现有安装、构建与验收引用保持有效；现有静态检查与打包入口拒绝漂移。第二批已归类系统托盘、快捷中心、剪贴板、运行、任务栏、锁屏/登录、窗口管理、应用、配色/材质、平台适配及安装工具，七个 applet 的运行源码均已分配所有者。第三批开始取消原生镜像的 Git 跟踪：五个纯 QML applet 内容、三个 KWin 脚本内容、Alt+Tab 内容及两个任务栏布局脚本共 91 个文件改为按需生成。源码安装与主要开发入口使用 --prepare，安装 ZIP 从归档提交的唯一源码生成对应原生文件；第四批将全部已映射的 Plasma 原生源码（七个 applet 的元数据与 C++、锁屏/登录、桌面菜单、全局主题）及 Store 深浅依赖配置改为按需生成，第四批累计 332 个生成输出。第五批进一步移除 50 个 Aurorae/Kvantum/配色模板、Plymouth、应用配置/补丁、常规组件安装与部分资源生成工具的部署镜像，累计 382/436 个生成输出。第六批收敛剩余 54 个重复编辑位置：43 个脚本及工具数据的原生入口改为受映射校验的源码相对链接，安装包从归档提交恢复实体文件；7 个 Konsole 原生文件及 4 个 Nix 表达式保留原生路径为唯一编辑源，移除另一份相同源码。原 436 个映射位置全部完成编辑源唯一化，现映射 425 个输出（382 个生成文件、43 个源码入口），另外 11 个为不经映射的唯一原生源码。第七批将 166 个 Plasma SVG atlas 文件（165 个 SVG、1 个元数据）迁入 platform/plasma/appearance/atlas，保持 Git blob 与权限完全相同，原部署目录改为按需生成。第七批映射 591 个输出（548 个生成文件、43 个源码入口）；另有 11 个唯一原生源码。弹窗、任务栏面板和开关生成器默认写规范源；开始/搜索页与托盘状态改用明确的输入及信号。第八批将任务栏几何、窗口组弹窗、拖放和音频状态依赖改为显式输入；Start、Search、Task View、Icon Tasks 共用 30 逻辑像素图标画布函数，新增 4 个自包含生成输出。第八批映射 595 个输出（552 个生成文件、43 个源码入口）。第九批将壁纸桥接、文件/配置监听、防抖同步及 Win+R/V 注册迁入 Corona 所有的外观监听器和快捷键路由器，开始菜单与时钟共用可选面板能力查找函数，新增 6 个生成输出。第九批映射 601 个输出（558 个生成文件、43 个源码入口）。第十批将面板弹窗焦点协调与 KWin 模糊/滑入效果拆为 PanelPopupController 和 PopupEffects；托盘保留原 QML 接口并委托，新增 4 个生成输出。第十批映射 605 个输出（562 个生成文件、43 个源码入口）。第十一批将 Search 的原生动作所有权迁至 Start 根对象，并通过原生动作变化/就绪信号更新搜索入口；将外观文件的归属验证、原子替换及回滚迁入独立事务模块，新增 1 个源码入口。第十二批将 Konsole 私有插件的 7 个源码文件从 app-decorations/konsole 迁入 platform/qt/konsole，并由 source-map 生成原有构建输入；Nix 构建接口和插件 ABI 保持不变，静态检查先准备生成目录。现映射 613 个输出（569 个生成文件、44 个源码入口），另有 4 个唯一原生 Nix 表达式。图标/壁纸库、部分源生成工具与顶层安装入口保持原路径；后续完成其他公共视觉规范、全局能力生命周期与配色职责收敛。保留运行时自包含包，不新增常驻服务。此阶段没有宣称全部模块已解耦，A14/V07/V08/D20 仍为部分完成。

## 开发顺序与批次

1. 先处理共享视觉根因：原始布局解析及消费者绑定、逻辑尺寸、字体、图标、控件。统一深浅色，不因多个 applet 重复修同一参数。
2. 同时处理不依赖未确认参数的实现工作：配色角色、材质和可复用控件；ICC 等参考阻塞独立列出，不停止其他模块。
3. 在共享规范下并行推进任务栏/托盘、Start/Search、快捷中心/通知中心、窗口管理、锁屏/登录。先修明显布局或交互错误，后补需要原版证据的细节。
4. 补齐文件管理器、终端和其他适用 Qt 应用；安装兼容、安全与性能回归贯穿各批次。优先复用原生机制、现有工具和必要的版本匹配补丁。
5. 同源问题合并到一个批次；独立任务可同批处理。每批在 testing 上集中提交，更新受影响编号、证据/剩余工作与汇总。静态检查和实机验收分开，不增加无收益的诊断批次。只由维护者授权 CI、PR、main 合并及发布。

## 已知参考阻塞及优先获取方式

- A01/A02、S01、W07：目前已具备原始布局档案。优先复用现有 PRI/XBF 参数证据与提取工具，按组件实际模板、状态及 Photon 启用路径解析。静态资源未覆盖的原版运行时行为再集中请求测量。
- A05–A09：复用已审核资源分支与私有 26H2 导入；仅请求缺失的具体原始角色或光标证据，不重复采集完整 ISO，不提交专有资源。
- D01/D02/D04/D06–D12：先复用已有色阶、缓冲区与 ICC 调研材料，缺失数据在同一个采集批次请求；不以重复诊断代替运行时代码。
- M01/M02、W02/W06、E04：存在宿主结构/合成能力差异。先确认可复用原生接口；需额外补丁、可选插件或无法完全等效时记录方案和影响，交维护者确认。
- 所有跨屏、真实硬件、输入、动画和应用刷新结果属于业主实机验收，不等待此验收才推进独立源码任务。

<a name="block-01"></a>

## 01 全局视觉规范与布局

优先级：P0。依赖：基础，无前置工作块。规范源码归属：`core/design/`、`core/controls/`、`platform/plasma/appearance/` 及 `modules/` 各宿主公共布局与排版入口。

依据与实现记录：[原始布局来源](windows11-26h2-layout-sources.json)、[参数证据](windows11-26h2-ui-parameters.json)、[视觉规范](WINDOWS11_FIDELITY.md)、[样式说明](STYLE.md)。

| ID | 状态 | 任务范围 | 现有实现 / 已知能力 | 剩余工作 / 验收边界 |
| --- | --- | --- | --- | --- | --- |
| A01 | P | PRI/XBF 与 Photon 资源定位 | 19 个原始文件及 1481 个有效 XBF 哈希与本地 26H2 镜像逐字节一致；已解码 25 个核心 XBF 字典并记录偏移（新增 `StartDocked/TileStyles`、`TaskbarSearchPageThemeResources`、`ActionCenter/Styling/Styles.Win11`、`JumpViewUI/RefreshedStyles`、`LockApp/StandardStyles`、`LockApp/CreativeOverlay.LockMDL2Font`、`LogonWebHostStyles`、`SnapLayout/CommonStyles` 及 `21h1_themeresources` 字号/控件/滚动条/菜单/动画常量）；已由 `StartMenuExperienceHost` 与 `Client.Photon` 清单及 `wsxpacks.json` 证实原生 XAML（`StartDocked` + `Client.Core/StartMenu`）承载 Start 外框、固定网格、全部应用、底栏与电源菜单，Photon `Windows.Shell.StartMenu` 仅为嵌入 XAML 的 Recommended 推荐流扩展包 | 按下游具体功能项（S04、T03、E04）继续解析非字典模板节点流与运行时视觉状态切换；静态资源未覆盖的运行时条件分支标 REF |
| A02 | P | 原版布局参数 | 登录凭据宽度 296、快捷中心 376/400/48、搜索框圆角 16、托盘内容边距 4、弹窗与任务栏标准间距 12（`TaskbarMargin=12` / `Metrics_LauncherFrame_Margin=12`）、通用圆角 4/8、菜单最小行高 32、跳转列表 294、通知/日历飞出卡片默认宽度 336（`NotificationCenterFlyoutWidth=360` 扣除 `2×12` 外边距，内层 `312=NotificationCenterFlyoutActualWidth`、分组头 `32`、应用图标 `16`），以及 Start 原版外框 `642×750` / `834×890`（`1600` 阈值、`626×734` / `818×874` 内层表面、`8+25=33px` 外边距、`96×84` 网格、`156×156` 分类卡与 `278px` 账户菜单上限）均已由原版 XBF 验证并接入 | 结合剩余功能工作块核对窗口/文件管理器局部常量，保留并记录宿主适配 |
| A03 | P | 逻辑像素、DPI、窗口和屏幕约束 | 弹窗几何与屏幕可用区裁剪共用 `popupGeometry.js`；补齐 `TaskbarButton`、`TaskbarGlyph`、`AccountAvatar`、`MediaControls`、`MediaCard` 封面、剪贴板图片预览、Start 头像与任务栏预览封面的非零整数 DPR `sourceSize` 守卫；补齐 Login 电源菜单、剪贴板更多菜单、快捷中心底栏/详情页、通知中心与日历月视图方向键/标题、电池进度条、Start 列表/搜索建议/分类折叠箭头/底栏位置栏/`AToolButton`/视图选择器、RTL 顶边对齐任务栏 Search 锚点、锁屏用户切换、`MoreSettingsLink`、`NativeButtonContent` 及 Alt+Tab 卡片的 RTL 镜像，以及 `RunDialog` 窄高屏与多语言按钮宽度自适应 | 下游具体模块的窄屏/多屏与复杂布局细节随各自任务收口，100%/125%/150%/200%、多显示器与 RTL 实机表现待维护者验收 |
| A04 | P | 文字及排版 | 开始搜索和菜单已用系统字体度量；在 `install-fonts.sh`、`nixos-test-state.py`、`install-lib.sh` 与 `install-nixos.sh` 中支持从本地 `./26H2` 自动导入 `Segoe UI`、`Segoe UI Variable`、`Cascadia Mono`/`Cascadia Code` 与 `Consolas` 至 `fonts/windows-modern-26h2` 并在检测到可用时写入 `kdeglobals` 系统默认与等宽字体；移除锁屏 `MediaControls` 硬编码 `"Segoe UI"` 并补齐 `NoPasswordUnlock`/`SearchHome` 的系统默认字体绑定；为锁屏用户切换、无密码登录按钮、快捷中心标题/亮度/蓝牙状态、Start 菜单/字母索引/分组标题与搜索建议/快捷词补齐 `Text.PlainText` 与省略截断，`RunDialog`、`MoreSettingsLink` 与 `SearchHome` 接入系统字号下限扩展以避免辅助大字号裁切 | 各模块局部字重、行高、基线与原生 Kvantum/Plasma 控件排版细节随 03–10 工作块逐项核对，中英文/CJK IME 与辅助缩放待实机验收 |
| A13 | I | 单一主题、深浅色生成架构 | Plasma、Aurorae、Kvantum 和配色采用共享源/生成路径，保留原有安装接口 | 该范围仅为源码统一；色彩语义归 D16/D17，具体控件差距归各自任务 |
| A14 | P | 公共源码及视觉参数的唯一维护来源 | core、modules、platform、packaging 已建立编辑源；七个 applet、窗口、锁屏/登录、应用、配色和安装工具归类；任务栏两入口共用布局正文；原 436 个映射位置已完成唯一编辑源收敛；追加 166 个 Plasma atlas 原生文件与 4 个图标画布助手输出，现有 579 个生成文件、44 个受校验的源码入口、4 个唯一原生 Nix 表达式；开始、搜索、任务视图和任务按钮共用画布规则；SVG 主题别名已建立唯一维护映射；快捷中心普通/分体磁贴、滑块行与 WinUI 滑块槽/手柄状态尺寸、紧凑行与分组边距/间距/图标槽、可折叠设备列表箭头与展开时长、面板内容边距、登录/锁屏共用时钟与头像/凭据字号/焦点底边条/无密码登录按钮宽度圆角边框/底栏状态按钮几何、数字时钟飞出面板卡片与 28/24px 按钮几何、开始菜单弹出菜单与网格行高/大中应用图标/内嵌滚动预留槽、Snap Layouts 两种预览共享参数、Alt+Tab 小圆角参数，以及跨 Digital Clock、开始菜单、快捷设置和锁屏的 WinUI 通用圆角与菜单最小行高已统一；日历紧凑时钟、搜索筛选/分类、托盘隐藏项/快捷设置组、登录用户切换及快捷设置滑块按钮接入同一 ControlCornerRadius；Start 上下文菜单/视图菜单与锁屏电源菜单共用 WinUI 菜单最小行高；任务栏窗口预览关闭按钮与 RunDialog 主操作按钮接入 ControlCornerRadius；Login 与 LockScreen 电源菜单共用 OverlayCornerRadius，150/160px 宿主宽度集中具名管理并保留现值；Start/Search 快捷搜索与 All Apps 分类卡片、Alt+Tab 卡片、Quick Settings MediaCard/Footer 外层表面、任务栏窗口预览悬停卡片及 NotificationHistory 消息卡片共用独立 cardSurfaceRadius（与外层 overlay 圆角分离并保留各自 UI 缩放）；PageHeader、Bluetooth/Network 详情页与 ClipboardPage 操作按钮共用 detailActionButtonHeight，Clipboard 卡片宽度直接读取共享 FluentScrollBar 轨道宽度；Wi-Fi/Bluetooth/设备列表/ListRow/VolumeMixer 共用 detailRowOuterInset，三类详情行、托盘溢出箭头悬停背景及剪贴板历史条目共用 ControlCornerRadius；SearchBoxRoundCornerRadius 按 TaskbarResources.xbf 原始 16px 参数统一进入 controlMetrics；Start/Search 列表、按钮、搜索框、电源菜单选项、分类标题、字母分组标题与字母索引磁贴微交互统一读取 microInteractionDuration；壁纸包 4 个文件经哈希核对无重复；静态核对 source-map 物化、常规/NixOS/组件安装及打包入口；安装包不依赖源码链接 | 冻结架构清单第 5 项已完成；新 clone/安装/打包及后续功能迭代中的非字节重复语义仍待实机验收；参数真实性归 A02/A08 |

<a name="block-02"></a>

## 02 原始图标与光标

优先级：P0。依赖：A01/A02 提供角色证据；不阻塞其他布局开发。规范源码归属：`icons/windows-modern/`、`core/resources/import/`、`core/controls/`、`packaging/`。

依据与实现记录：[资源导入](NATIVE_ASSETS.md)、[资源审查](NATIVE_COVERAGE.md)、[26H2 审计](windows11-26h2-resource-audit.json)、[光标说明](CURSORS.md)。

| ID | 状态 | 任务范围 | 现有实现 / 已知能力 | 剩余工作 / 验收边界 |
| --- | --- | --- | --- | --- | --- |
| A05 | P | 26H2 原始素材、角色及状态 | 已独立复核本地 26300.9974 镜像 7 项输入哈希与 45 项 shell 输出完全一致（38 电池、4 搜索、2 任务视图、1 头像），并在 NixOS 测试事务中接入可逆 `shell-assets` 准备路径；基于 `Taskbar.View.dll`（`AnimatedVisuals.StartLight.cpp`/`StartDark.cpp` 85 帧 Lottie 时间轴）与 265 帧实拍录屏像素测量，在 `StartLogoIcon.qml` 改用单帧限幅 `FrameAnimation`（`dt <= 20ms`，彻底消除弹层建窗吞帧且空闲零唤醒）实现鼠标与 `Meta` 键一致的按压（`1.0 -> 0.80`）、弹簧超调回弹（`0.80 -> 1.042 -> 1.0`，Bezier `[0.085, 0.755, 0.259, 1.0]`）及顺时针依次经过四窗格（`左上 -> 右上 -> 右下 -> 左下`）的深皇家蓝波谷（`#014A8E`/`#003B78`）+ 冰青高光波峰（`#C2F6FF`/`#9EEFFF`）动画；`Client.Core/Icons/WindowsLogo.svg` 为 `12×12` 内联徽章，`StartDocked/PowerOptionsView.xbf` 经 `ShutdownUXViewModel`（`U+EC83`/`U+E708`/`U+E7E8`）分派电源选项，保持 `start-logo.svg` 兼容标注与 `U+E823` 休眠映射不冒充原始静态文件 | 实机核对本地私有部署加载与各状态切换；编译态 Lottie 动态资源不在静态文件导入范围内 |
| A06 | P | 系统控件回退消除 | Start、托盘、时钟铃铛与托盘溢出箭头（`ExpanderArrow`）均已优先解析 `native-assets` 私有角色并在缺失时安全回退；为 Start 右键菜单 Kicker 原生动作（`editApplication`、`manageApplication`、`_kicker_forgetRecentDocuments`、`addToTaskManager`、`_milou_open`、`openNewWindow`、`new-tab`、`krunner`->`plasma-search-symbolic`、`ktip`、`preferences-desktop-theme-global`、`preferences-system-power-management` 等）完善 `Tools.actionIconRole` 映射、支持 `QIcon` 对象动作图标与 `_kicker_recentDocument` 默认文档回退（`application-octet-stream`/`document-open-symbolic`）；补齐任务栏右键菜单“显示面板配置/置顶/置底/防录屏”与托盘隐藏区/亮度/通知/相机/打印/显示/键盘指示器的 Fluent 符号图标，并将字母索引 `recent`/`world` 切换为已验证 `clock-symbolic`/`preferences-desktop-locale`；全仓规范源扫描确认 0 处未映射私有图标角色引用；保留真实平台及第三方身份 | 实机核对动态桌面项、`QIcon::fromTheme` 应用列表与同名多尺寸回退优先级 |
| A07 | P | 系统及应用图标清单 | 基于 26H2 `SegoeIcons.ttf` v1.56 与 `SettingsAppThreshold.pri` 新增远程桌面（`E8AF`）、内存（`EEA0`）、硬件芯片（`E964`）、平板（`E70A`）、传感器温度（`E9CA`）、网络共享（`E968`）、文件关联（`E8E5`）、多磁盘（`EDA2`）、声卡（`E7F5`）、夜间模式（`F08C`）、日夜周期（`lighttable` -> `EC46`）、密码库（`kwallet`/`kwalletmanager` -> `E8D7`）、输入法（`fcitx`/`org.fcitx.fcitx5` -> `E765`）及托盘固定方框输入法指示字形（`中` `E982`、`英` `E983`、`简` `E98A`、`繁` `E88C`、`日` `E985`、`あ` `E986`、`한` `E97D`）、个性化子项（`E771`）、网络代理/连接（`E774`/`E839`）、系统监视器概览仪表（`speedometer` -> `EC4A`）、历史折线图（`office-chart-line` -> `E9D9`）及硬件监控页（`ksysguardd` -> `E950`）原版映射，移除 `E756` 对非符号 `actions/utilities-terminal` 的遮蔽以恢复彩色 `Windows Terminal` 应用图标；将 KDE 系统设置单子项分类 `settings-applications-permissions`（“应用程序权限”，读取 `kcm_kwinxwayland.desktop` 的 `Icon=xorg`）对应的 `icons/windows-modern/apps/xorg.svg` 由旧版灰底 Linux/Materia 图标替换为 Windows 11 Fluent 3D 彩色应用窗口+安全盾牌图标，同步重绘 `actions/view-refresh.svg`（含 17 个语义别名）为连续顺时针圆弧刷新箭头，并为全部缺失 `id="current-color-scheme"` 的主题 SVG 补齐动态配色标记 | 核对系统设置页面内部控件、Sycoca 实际解析路径及共享图标角色消费者 |
| A08 | P | 光学尺寸、状态与命中区 | 托盘已有光学边界补偿与信号组共享画布；移除 `StatusNotifierItem` 与 `BackgroundAppItem` 悬停时的 Breeze 图标增亮（`active: false`），补齐 `BackgroundAppItem` 分数缩放 `roundToIconSize: false`；按 26H2 `SystemTrayResources.xbf` 统一系统托盘全部系统图标光学槽位至 `16` DIP（`TrayMetrics.coreIconSize = 16`、`32×40` 命中胶囊、溢出弹窗 `16px`）：将溢出箭头 `ExpanderArrow`（`width: iconSize`、`verticalCenterOffset: 0`）、输入法方框字形 `StatusNotifierItem`（`languageBoxExtent = height`）、可见面板网络/音量/电池 `PlasmoidItem`（`visibleGlyphSize = height`）及紧凑时钟勿扰/通知铃铛 `CompactRepresentation`（`bellIconSize <= 16`）统一收口为等高无偏移居中对齐，同时完整保留第三方应用 SNI 品牌图标路径（`iconItem`）不变 | 100%/125%/150%/200% 分数缩放下的可见墨迹边界、点击命中与视觉居中待实机验收 |
| A09 | I | 原版光标 | 新增 `core/resources/import/import-cursor-assets.py` 私有导入器，校验 `aero.theme` 并将 26H2 全部 17 项 `Cursors/*.cur/*.ani`（含 `beam_r`/`cross_r`/`aero_pin`/`aero_person` 及 18 帧×50ms 动画）与可选 `ole32.dll` 32 位多 DPI 拖放光标组（`dnd-move`/`copy`/`alias`）由直通 Alpha 预乘转换为 `Windows-Modern-26H2` XCursor 主题（`32/48/64/96/128` 像素对映 KDE `24/36/48/72/96` 名义尺寸，150% 缩放 1:1 命中 `48×48` 原始帧，含 79 项 Wayland/Qt/GTK/X11 别名）；接入 `install.sh`、`install-nixos.sh`、`nixos-test-state.py` 与 `uninstall.sh` 可逆安装并保留 `Bibata-Modern-Ice` 公开回退 | Wayland/XWayland/GTK 跨应用光标切换与 150% 缩放热点表现待实机验收 |

<a name="block-03"></a>

## 03 基础控件与菜单

优先级：P0。依赖：A01–A04、A05–A08；与配色工作块独立推进。规范源码归属：`core/controls/`、`platform/plasma/appearance/atlas/`、`platform/qt/kvantum/`、`modules/desktopmenu/`、`platform/plasma/desktopmenu/`。

依据与实现记录：[公共控件证据](NATIVE_COVERAGE.md#shared-native-widget-geometry)、[UI 参数](windows11-26h2-ui-parameters.json)、[样式规范](STYLE.md)、[弹窗约定](PANEL_UI_CONTRACT.md)。

| ID | 状态 | 任务范围 | 现有实现 / 已知能力 | 剩余工作 / 验收边界 |
| --- | --- | --- | --- | --- | --- |
| A10 | P | 基础控件外观与各状态 | Plasma/Kvantum 已共享滑块与按钮基础几何；`controlMetrics.js` 接入 `21h1_themeresources.xbf` 的 `83ms/167ms/250ms` 动画常量并统一 `FluentSwitch`；补齐 Start `AToolButton` 按压填充与 `0.4` 禁用态及键盘/无障碍守卫、`ViewModeMenu` 按压态与 RTL 锚点、`FlyoutButton` RTL 文本对齐，全量扫描 165 个 Plasma atlas SVG 修正无效 CSS 类 | 继续分渲染器（Plasma KSVG / Kvantum / 原生 Qt）核对复选/单选、进度条、按钮高程边框渐变及焦点环细节，待实机验收 |
| A11 | P | 文本输入、列表、滚动、下拉及标签页 | 修正 `widgets/lineedit.svg` 四处无效小写 `ColorScheme-text` 并对齐 `DefaultTextBoxStyle` `TextControlThemePadding = 10/5/6/6`；`NetworkPage` Wi-Fi 密码框改用原生 `PlasmaComponents3.TextField`（32px 最小高度、2px 焦点底边强调色条与 RTL 内边距镜像）；`FluentScrollBar` 与 Kvantum 统一 `ScrollBarVerticalThumbMinHeight = 30`，对齐 WinUI `16px` 输入轨道、`2px` 外侧边距（含 RTL 镜像）、仅悬停轨道或拖拽时 `2px -> 6px` 展开（`167ms OutCubic`）、`83ms` 透明度过渡与 `1400ms` 闲置自动淡出；`ListRow` 接入 `3×16→10px` 选中竖条与 RTL 镜像，`ClipboardPage` 标签页补齐按压态与 `18→12px` 指示条收缩 | 核对通用 Kvantum/Qt 树视图、可编辑/不可编辑 `QComboBox` 弹层、多行输入框与触控板惯性滚动实机表现 |
| A12 | P | 菜单、弹窗、提示框公共样式 | 共享 FrameSVG 模板与 `9/6/9/8` tooltip padding；裁除 `popup-frame.svg.in` 四角阴影覆盖在圆角内部的实心象限、将内弧向 `1px` 描边下微扩 `0.5px` 消除分数缩放接缝锯齿，并将 `mask-*` 全部内缩 `1px`（保留 `@R@×@R@` 透明定界矩形，使 `KSvg::FrameSvg::alphaMask()` 离散 `QRegion` 完全藏于抗锯齿描边后方）；在 `PopupEffects` 与 `NativeDesktopMenu` 将 `toPolygon()` 圆角模糊掩码内缩置 `1.0` DIP；恢复 Kvantum `popup_blurring=true` 与 `.78` 亚克力透度，置 `shadowless_popup=true`（阻止 `plasma-integration` 为 `PlasmaExtras.Menu`/`QMenu` 附加 `4px` Breeze 矩形 `KWindowShadow`）、`menu_shadow_depth=0`、`tooltip_shadow_depth=0`、`[Menu] frame.expansion=0`，并在合成器 `shouldManageFramelessPopup` 对全部无边框 `PopupMenu`/`DropdownMenu`/`ComboBox`/`Tooltip` 无条件执行 `KWin::Window::setBorderRadius`（`8` DIP / `6` DIP）+ 按需解析 SDF `ThemeShadow` + 内缩 `0.5` DIP 同心圆角 `AcrylicInAppFillColorDefaultBrush`，彻底根除任务栏右键菜单及通用 `QMenu` 矩形阴影与直角模糊溢出；补齐 `menubaritem.svg` 与 `appearance-packages.py` `.ColorScheme-Text` 规则及 RTL 边距镜像 | 核对原生 Qt 应用子菜单阴影/圆角、复选菜单项指示器与异步 tooltip 定位限制；材质算法归 M01–M04 |
| C01 | I | 桌面右键菜单与更多选项 | 基于 26H2 `FileExplorerExtensions.dll` 与 `Microsoft.WindowsTerminal`（`OpenTerminalHere`）对齐完整动词分组与顺序；将“刷新”统一映射至 Segoe Fluent `U+E72C`（`actions/view-refresh-symbolic`，在 `16` DIP 槽内留出 `1px` 边缘抗锯齿余量消除箭头缺口），为 `0 0 16 16` 满铺双色 shell SVG 扩展 `-0.5 -0.5 17 17` 视口边距并在深色模式通过 `shellTwoToneAccent` 抬升至 `SystemAccentColorLight2` 亮度带；在 `PolishRequest`/`Polish` 前置挂载 `DesktopMenuStyle`（`Fusion` 基底 `QProxyStyle`）阻止 Kvantum `BlurHelper` 注入 `14` DIP 内缩直角模糊遮罩，配合 `WA_TranslucentBackground`/`WA_NoSystemBackground`/透明 `Window`&`Base` 调色板、关闭抗锯齿清零 `option->rect.adjusted(-2,-2,2,2)` 及圆角 `KWindowEffects::enableBlurBehind`，彻底消除内缩模糊分界与 `150%` 圆角外侧 `1px` 残留横线；隐藏表层 `F5`/`Ctrl+Shift+D`，支持双色强调图标、多 DPR 禁用态、中英文与 RTL 镜像 | 桌面与文件夹模式、终端启动及多语言/RTL 菜单交互待维护者实机验收；Dolphin 文件菜单归 E04 |

<a name="block-04"></a>

## 04 动态配色与材质

优先级：P0。依赖：A01/A02 的主题角色；D01–D19 和 M01–M04 可按独立根因并行。规范源码归属：`core/palette/`、`core/materials/`、`core/transactions/`、`platform/plasma/appearance/`、`platform/qt/kvantum/`。

依据与实现记录：[动态配色证据](NATIVE_COVERAGE.md#dynamic-accent-source-completion-ledger)、[ICC 研究](windows11-26h2-icc-investigation.md)、[色彩捕获](windows11-26h2-accent-captures.json)、[材质约定](WINDOWS11_FIDELITY.md#native-material-implementation-boundary)。

| ID | 状态 | 任务范围 | 现有实现 / 已知能力 | 剩余工作 / 验收边界 |
| --- | --- | --- | --- | --- | --- |
| D01 | I | 手动预设分派和 48 组色阶 | 已由本地 26300.9974 `System32/uxtheme.dll`（`@0x73E80`）与 `windowsudk.shellcommon.dll`（`@0x5DE680`）1,536 字节 `48×8` `COLORREF` 表逐字节复核全部 48 组预设主色与 288 个派生色阶（共 336 个 RGB 值 0 差异），并导出精确 `6×8` 设置色块网格 `PRESET_SWATCH_GRID` | 实机切换各预设色阶与跨渲染器视觉效果待维护者验收 |
| D02 | I | 自定义饱和色 CIELAB 和近灰 HSL | 基于 26300.9974 `uxtheme.dll`（`0x18003fbd0` IEEE-754 `float64` CIELAB + `.rdata` `@0x18008a3e8` 精确权重对、`0x18004818c`/`0x18004acd8` IEEE-754 `float32` HSL `cvttss2si` 截断及 `0.25 <= L_f32`/`1.0 - double(L_f32) >= 0.25`/`S_f32 >= 0x3e19999a` 分支谓词）对齐 `accent-algorithms.py`；与 `#9F5A8C`、`#808482` 及全部 20 组非回退实机壁纸色阶（140/140 角色）逐字节一致 | 自定义输入在 KDE 深浅色切换与多渲染器下的实机表现待维护者验收 |
| D03 | I | 位图加权统计及多图汇总 | 已有实现，记录的缓冲区案例相符 | 任意真实桌面输入待验收；解码边界归 D06–D12 |
| D04 | I | 自动候选归一化及回退 | 对齐 `shell32.dll` 加权种子 `SHLWAPI` `0..240` HLS 归一化与 `uxtheme.dll`（`0x1800481eb..0x180048213`）`MinColorSaturation = float32(150)/1000.0`（`0x3e19999a`）默认蓝（`#0078D4`）回退阈值；26300.9974 实机 23 组多色相/双色/暗部/高亮粉彩/低彩度灰壁纸 `ComputeImageColorizationColor` ARGB（23/23）与 `UISettings` 七色阶（161/161）全部零误差匹配 | 真实桌面多屏组合壁纸与动态切换实机表现待维护者验收 |
| D05 | I | Colorization strength（Alpha）计算 | 已有基于测量的候选公式，与材质透明度分离；实机 23 组壁纸（`125`、`130`、`132`、`146`、`151`、`175`）全部精确命中 | 更广图片范围待验收 |
| D06 | P | 不透明 BMP/JPEG/PNG/WebP 解码和方向 | 扩展受支持静态格式至 `BMP`、`GIF`、`ICO`（多尺寸静态图标自动选取最大帧）、`JPEG`、`PNG`、`TIFF`、`WEBP` 与 Exif `1..8` 方向转置（`WALLPAPER_ANALYSIS_REVISION = 12`），实机验证 `BMP`/`JPEG`/`GIF`/`PNG` 26300.9974 取色一致 | 16 位整型、`CMYK` 等非 8 位 RGB 变体保持显式失败拒绝，不静默近似 |
| D07 | P | 透明 PNG | 未标记及 RGB ICC 标记的透明 PNG（含 `alpha-png-zero-red` 实机 `#AF0076CE` 与 `DecodeAlphaProfile` 边缘/渐变样本）已由预乘路径逐字节复现；GrayAlpha/tRNS 共用同一采样点转换路径 | ICC 标记 `GrayAlpha` 仍属基于已测灰度与 RGB-Alpha 合成的共享实现，尚无独立原生缓存样本 |
| D08 | P | 透明非 PNG 和未审查像素格式 | 经 26300.9974 实机捕获（`alpha-tiff-rgba` 与 `format-ico-png` 均输出 `#AFD24444`）证实 `CWallpaperRenderer` 将含 Alpha 的 `TIFF`/`ICO` 按直通 RGB 不透明位图转码并已在解码器对齐；动图及 `CMYK`/`16-bit` 明确拒绝 | 未经实机测量的透明 `WebP`/透明 `GIF` 继续显式报错拒绝，不作未验证外推 |
| D09 | I | 已审查 RGB matrix/TRC ICC | 独立表生成及测量控制的全域证据 | 仅此输入范围；其他 profile 归 D11/D12 |
| D10 | I | 已审查 D50 Gray8 monitor ICC | 独立网格和两组 gamma 原版数据，已扩展复用同分支 `scnr`/`prtr` D50 `GRAYXYZ ` `kTRC` | 扩展 sampled/v4 曲线与非 `mntr` 类属静态分支对齐，实机待验收 |
| D11 | I | Forward RGB LUT ICC | 在 `wallpaper-icc.py` 独立还原 `icm32.dll` 前向 `RGB -> XYZ` CLUT 归一化（`0x180012f5c` 输入预缩放、`0x18000f680`/`0x180010296` 2 的幂与通用/非对称三维四面体插值、`0x180018f84` `mft1` 8 位输出曲线扩展及 ICC v4 `mAB ` `A-CLUT-B`）；两组 26300.9974 实测 `mft2` 控制网格（`357FDE14...`、`9A868B64...`）共 196,608 项及全域 RGB8 重放零差异，无嵌入或拟合查找表 | 非对称多维网格与真实带 LUT 壁纸在目标桌面会话中待维护者实机验收 |
| D12 | P | 其他 ICC 家族与组合 | 对齐 `icm32.dll`（`0x18001263c`、`0x1800130ec`）的 `mntr`/`scnr`/`spac`/`prtr` 标签校验与相对色度 `A2B1 -> A2B0` 优先于 matrix/TRC 分派；修正 `capture-windows-26h2-suite.ps1` 合成 LUT 设备类（`scnr`）与只读色阶记录 | `Lab ` PCS（依赖 `icm32.dll` `@0x1800408b0` 433 项二进制表）、`CMYK` 四维网格、`link`、`D2B*` 浮点 `mpet` 及含矩阵/M 曲线的 `mAB ` 保持显式失败关闭（零静默近似） |
| D13 | I | 原生壁纸发现、事件和缓存失效 | Plasma 静态/幻灯片/定时壁纸适配、WallpaperAccentSource 与事件/缓存路径已有 | 仅计现有托盘宿主中的路径；多屏、活动、分辨率、文件替换待验收。生命周期耦合归 V08 |
| D14 | I | 强调色选择所有权及原始 RGB 持久化 | 原生选择优先级、待同步状态、事务写入和手动重算已有 | 旧状态无原始输入时保留；竞争/切换待验收 |
| D15 | I | Windows 风格颜色选择界面和交互 | 新增 `ConfigColors.qml`（系统托盘/快捷设置配置“颜色”页及快捷设置深色模式磁贴右键入口）与 `switch-mode.sh --status-json`/`--reset-native-accent`/`--transparency on\|off`：支持浅色/深色切换、交互式“透明效果”材质总开关、自动壁纸取色、`6×8` 48 色原版色块网格、`ColorButton` + `#RRGGBB` 自定义输入、7 色阶预览，以及 KDE `kcm_colors` 原生强调色覆盖检测与一键恢复“使用当前配色方案” | KDE 原生 `kcm_colors` 保持独立系统模块边界；实机交互与模式联动待维护者验收 |
| D16 | I | 深浅色七色阶发布、主填充及链接角色 | 生成的配色及 Kvantum 使用对应模式色阶 | 该范围仅为发布路径；独立角色归 D17 |
| D17 | P | 独立选择背景、按压/悬停与 on-accent 角色 | `Win11Palette` 与 `colorType.js` 补齐 `90%/80%` 强调色悬停/按压合成（`AccentFillColorSecondary`/`Tertiary`）、禁用态填充与 `TextOnAccentFillColorDisabled`，统一 `FlyoutButton`、日历今日/当前年月圆标与 Search 筛选胶囊的悬停/按压/对比字色；将深色模式 `highlight_text` 对齐为 `#FFFFFF`（保留实心强调按钮独立 `button_accent_text` 对比色），修复 `系统设置`/`系统监视器`/`Discover` 侧边栏半透明选中行黑字黑图标低对比问题，并为登录/锁屏输入框补齐 `#0078D4` 文本选中背景与 `#FFFFFF` 选中文本 | 需继续分渲染器核对通用 Qt 文本框与列表选中表现 |
| D18 | P | 现有应用实时刷新 | 已有版本匹配 Qt6 Kvantum 1.1.9 路径 | 其余渲染器/版本刷新、开着的应用刷新与实际进程行为未证实 |
| D19 | I | 强调色与安装、模式切换集成 | 初始化和同步路径存在 | 完整安装、升级和动态切换待业主验收 |
| D20 | P | 配色/材质的计算、宿主控制、渲染和事务边界 | `core/palette/accent-algorithms.py` 独立持有预设/CIELAB/HSL 色阶、对比色、手动批次比对及壁纸解码/ICC 预变换/加权取色算法；`core/palette/accent-renderers.py` 独立持有 KDE `.colors` 渲染、Kvantum 强调色绑定与 `live-reload.json` 回执发布；`core/transactions/theme-files.py` 独立持有文件归属验证、原子替换与回滚；`platform/plasma/appearance/appearance-host.py` 独立持有 KDE 配置读取、模式/渲染器判别与实时壁纸 D-Bus 快照校验，`accent-control.py`、`window-frames.py`、`appearance-packages.py` 与 `sync-accent.py` 全部改为 `importlib` 显式模块接口并保留原有命名导出及锁/版本缓存/回滚契约；非 Kvantum 控件样式或无用户目录 Kvantum 时正常同步 KDE `.colors`、Plasma 调色板、Aurorae 标题栏及弹窗透明选择器，Kvantum 本地资源不完整或外链时仍严格拒绝 | 冻结架构清单第 8 项已完成（架构改革 8/8 全部收口）；后续随 D17/M02 等功能还原演进并待维护者实机验收多渲染器与异常竞争场景 |
| M01 | I | Acrylic 临时表面 | 在 `kwin_effect_windowsmodern_corners`（链位 `75`）严格对齐 `KWin::OffscreenData::paint` 逐窗口 `deviceRegion` 硬件裁剪，执行感知 sRGB `D2D1_BLEND_MODE_LUMINOSITY`（`ClipColor(B + (targetLum - Lum(B)))`）+ DWM scRGB 线性光着色混合 + WinUI 单色噪点颗粒：任务栏在常规桌面（`!screenTransformed`）直接采样实时 `BlurEffect` 模糊 `renderTarget`（`Win+Tab` `Overview` `screenTransformed` 期间平滑回退 `kTaskbarBlurRadius=20` 宽模糊桌面壁纸纹理），并在 `kAcrylicLuminosityFragmentShader` 通过 `u_acrylicBaseVeil` 对 `panel-frames.py` `0.72` SVG 基底（深色 `#1C1C1C`、浅色 `#F3F3F3`）执行代数反混色补偿（彻底根除此前 `0.45` SVG 叠乘导致的 `83.5%` 双重压暗、两侧材质微弱而仅中部花瓣透出及 `QuickSceneEffect` 切场闪蓝），精确对齐 26H2 `TaskbarResources.xbf`（深色 `#202020` `0.74/0.90` + `0.018` 噪点、浅色 `#F3F3F3` `0.72/0.90` + `0.014` 噪点、强调色 `0.80/0.80`）；飞出面板、菜单与多卡 `Toast`（`WindowForceBlurRole` 保持淡入淡出全程模糊）按扫描带连通分量独立绘制 `AcrylicInAppFillColorDefaultBrush`，严格遵循 `transparency-off` 与 `blurEnabled` 回退 | NVIDIA Wayland `150%` 及多 DPI/多显示器实机亚克力观感待维护者验收 |
| M02 | I | Mica 长期窗口表面 | 在 `kwin_effect_windowsmodern_corners` 基于 `kdeglobals` 与 `plasma-org.kde.plasma.desktop-appletsrc` 事件驱动按需解码并经 3 遍滑动箱式模糊生成 `256×160`（`160 KB` 显存）桌面壁纸 `GLTexture`，在活动窗口 Aurorae 标题栏及半透明外框实时按屏幕空间 UV 采样渲染 26H2 双层 `Mica`（`LuminosityBlend` + 深色 `#202020` `0.80` / 浅色 `#F3F3F3` `0.50` `TintOpacity`），保护不透明客户端 `contentsRect` 内容与标题栏文字/关闭红底零污染，失焦窗口 `120ms` 平滑回退中性底色；插件未启用时保留 `window-frames.py` 静态壁纸均值回退与事务保护 | Kvantum 应用内部主内容区按 WinUI 规范保持不透明底色（`translucent_windows=false`），多屏桌面壁纸切换与实机视觉表现待维护者验收 |
| M03 | I | 透明度切换及事务同步 | 现有共享锁、检查式写入、回滚、solid 选择和偏好保存路径 | 仅指源码事务路径；异常终止和实机合成验收另记 |
| M04 | I | Smoke 模态遮罩与其他表面材质分派 | 针对无内置 `dialogparent` 环境，在 `kwin_effect_windowsmodern_corners` 监听 `windowModalityChanged`/`minimizedChanged` 并仅当 KWin 自带脚本化 `dialogparentEnabled=false` 时对可见 `isModal()` 对话框父窗口施加 `120ms` 平滑过渡的 `SmokeFillColorDefault = #4D000000`（`0.302` Alpha）变暗遮罩（避免与 KWin 6.8 默认 `dialogparent` 叠加变暗）；临时飞出面板与上下文菜单严格遵循 `DialogShowingWithoutSmokeLayer` 不加全局遮罩，分体卡片统一遵循 `transparency-off` 回退，高对比度配色保持原样 | 第三方 Qt/GTK 模态对话框父子关系与实机变暗过渡待维护者验收 |

<a name="block-05"></a>

## 05 任务栏与系统托盘

优先级：P1。依赖：A03/A08/A10/A12；配色与材质由 04 统一。规范源码归属：`modules/taskbar/`、`modules/systemtray/`、`modules/taskview/`、`modules/showdesktop/`、`platform/plasma/taskbar/`、`platform/plasma/systemtray/`。

依据与实现记录：[面板约定](PANEL_UI_CONTRACT.md#taskbar)、[视觉规范](WINDOWS11_FIDELITY.md#tray-geometry-and-current-plasma-compatibility)、[托盘架构](PLASMA_SYSTEMTRAY_ARCHITECTURE.md)。

| ID | 状态 | 任务范围 | 现有实现 / 已知能力 | 剩余工作 / 验收边界 |
| --- | --- | --- | --- | --- | --- |
| T01 | P | 任务栏布局和定位 | 默认靠左布局（移除左侧弹性占位符，仅保留右侧 `spacerRight`）、48px 高度、`30px` 共享图标画布与 `TaskbarConstants.xbf` 参数（`MediumTaskbarButtonExtent=44`、`TaskbarButtonHitTestableMargin=2/4/2/4`）已核实；按确认布局默认靠左固定 `徽标`（绑定 `Alt+F1`）、`搜索`（纯图标模式）、`文件`（Dolphin）、`应用商店`（Discover）、`终端`（Konsole）；补齐 `publishIconGeometries` 销毁期空值守卫与 `Plasmoid.containment` 空屏安全回退 | 对比极端窄屏任务栏溢出弹层（`OverflowToggleButton` 宿主差异）、多显示器独立任务栏配置与用户自定义布局实机表现 |
| T02 | P | 任务按钮及原生窗口动作 | Icon Tasks 已有任务模型、固定/启动、预览和关闭路径；按 26H2 `TaskListButtonResources.xbf` 统一非活动运行窗口与最小化窗口的短胶囊指示条（`normal-center` 与 `minimized-center` 共用 4 单位短胶囊，与活动窗口 10 单位强调色胶囊区分），新增多窗口分组层叠背板（`MultiWindowElement`）、任务按钮按压缩放回弹及 `Ctrl+Shift+Left/Right` 边界与 RTL 顺序修正 | 核对多屏/多条带溢出、拖拽重排及 `Win+1..9` 实机交互 |
| T03 | P | 任务栏右键菜单和跳转列表 | 按 26H2 `JumpViewUI/RefreshedStyles.xbf`（`TaskbarJumpListFrameWidth = 294 @5862`）对齐 `ContextMenu.qml` 294px 最小宽度，配合 Kvantum `shadowless_popup=true` 与合成器 `shouldManageFramelessPopup`（`setBorderRadius(8.0)` + 解析 SDF `ThemeShadow`）彻底消除任务栏右键 `PlasmaExtras.Menu` 外围矩形阴影与直角模糊溢出；修复 MPRIS 播放/暂停实时状态绑定，补齐面板编辑/窗口置顶/置底/防录屏 Fluent 图标，并移除重复的第三方 `Mission Center`，统一由 KDE 原生 `org.kde.plasma-systemmonitor` 承载任务管理器（含 `Ctrl+Shift+Esc` 与任务栏右键入口） | 原生 `PlasmaExtras.Menu`（`QMenu`）承载跳转列表，与原版独立 XAML 固定图标列存在宿主差异；各应用动作与键盘导航待实机验收 |
| T04 | P | 托盘状态、隐藏区及原生应用图标 | 保留真实状态模型、5 列隐藏网格、用户固定/隐藏偏好；修复 Qt 6 `ScrollView` 下 `HiddenItemsView` 因兄弟 `HoverHandler` 抢占默认子项导致 `GridView` 视口退化为 `0×0`（空白溢出框）的缺陷，并在 `overflowOpen` 时抑制溢出箭头 `"关闭弹窗"` 悬停提示框遮挡；修复 `Page.qml` `Kirigami.WheelHandler` 目标类型与 `VolumeSlider` 空音频接收器绑定；扩展 `WindowsTray::systemOrder` 与 `BaseRole::NativeCapture` 隐私指示器顺序 | 核对真实第三方 SNI 图标出现/消失、USB/蓝牙动态插拔与高分屏实机表现 |
| T05 | P | 系统状态组的布局和交互 | 网络/音量/电池共用连续悬停圆角底板并补齐按压/展开态过渡动画；按 `150%` 实机像素间距将面板可见态系统单元节距扩至 `28` DIP（图标间距对齐 `16..18px`）、按实时电量文本度量 `batteryPercentMetrics`，并将系统状态组首尾边距统一对称收口为 `7` DIP、时钟 `leadingInset` 对齐 `5` DIP（整体左移 `3` DIP 使 `中 -> Wi-Fi` 与 `94% -> 时钟` 对称匹配原版 `~27..28px`）；`PlasmoidItem` 补齐电池与网络多状态单行提示 | 多显示器、真实充电/省电切换、音频静音与网络断线实机验收 |
| T06 | I | 启动器、任务视图、搜索按钮与显示桌面入口 | Start 绑定 `Alt+F1` 并接入单帧限幅 `FrameAnimation` 驱动的 `StartLogoIcon.qml`，使鼠标点击与 `Meta` 键一致触发 26H2 `AnimatedVisuals.StartDark`/`StartLight` 按压（`1.0 -> 0.80`）、弹簧超调回弹（`0.80 -> 1.042 -> 1.0`）及顺时针依次扫过四窗格的深皇家蓝+冰青高光波（收起态打开预留 `16ms` 首帧提交防吞帧）；Search 修复纯图标模式隐藏 `SearchBox` 未继承深色面板 `Kirigami.Theme` 误选浅色图标的问题；Task View 使用双色原版资源调用 KWin Overview；Show Desktop 修复外域 `i18ndc` 导致悬停英文 `"Show desktop"` 的问题并补齐 RTL 屏幕边缘镜像命中、按压/悬停管道色阶与无障碍勾选状态 | 不同面板方向、缩放比例与组合布局待维护者实机验收；弹层内部行为归 S/W |
| T07 | P | 任务预览和 tooltip 生命周期 | 共享启动器单行名称与窗口缩略图浮层（`12px` `ToolTipMargin`、`32px` 独立关闭区、16px 窗口图标关闭整数吸附）；补齐预览收起与 `ToolTipWindowMouseArea` 销毁时自动清除 `KWin.HighlightWindow` 预览高亮及多处空父项守卫 | 核对多窗口超宽横向滚动、指针快速穿越、PipeWire 首帧延迟与关闭动画实机表现 |

<a name="block-06"></a>

## 06 开始菜单与搜索

优先级：P1。依赖：A01/A02/A04/A08、A11/A12；T06 为入口。规范源码归属：`modules/startmenu/`、`modules/search/`。

依据与实现记录：[面板约定](PANEL_UI_CONTRACT.md#start-and-search)、[Start 参数证据](NATIVE_COVERAGE.md#shared-control-evidence-and-credential-hosts)、[视觉规范](WINDOWS11_FIDELITY.md#start-and-search-use-distinct-widths-at-the-same-height)。

| ID | 状态 | 任务范围 | 现有实现 / 已知能力 | 剩余工作 / 验收边界 |
| --- | --- | --- | --- | --- | --- |
| S01 | I | 开始菜单整体布局 | 按 26H2 `StartResources.xbf`（`Metrics_SmallStartWidth/MaxHeight = 642×750`、`Metrics_LargeStartWidth/MaxHeight = 834×890`、`Metrics_LargeStartScreenWidthThreshold = 1600`、`PinnedListItemWidth/Height = 96×84`）与 `StartCP3SearchBoxMargin = 33` 对齐 `popupPosition.js` 与 `MenuRepresentation.qml`（扣除 8px KSVG 外框后内层 `626×734` / `818×874`、`margin = 25` 即 `8+25=33px` 外边距，精确生成 `576 = 6×96` 小号与 `768 = 8×96` 大号内容列、`56+8=64px` 底栏及全空分区提示） | 多显示器、极端窄高屏裁剪与 100%/125%/150%/200% 实机排版待维护者验收 |
| S02 | P | 固定、推荐、全部应用和分类 | 补齐大号 Start 8 列固定/网格视图（`>= 768px`）与 3 列首页推荐流、小号 6 列固定与 2 列推荐流；按 `StartResources.xbf` 与 `TileStyles.xbf` 对齐 `156×156` 分类卡片（`AllAppsCategoryCardWidth/Height = 156`）与 `40px` 列表行/分组头高度（`Metrics_AllAppsGridItem/Header_Height_Stack = 40`），保留 `>= 3` 应用建类阈值与真实 Kicker 模型，不添加假服务 | KDE Kicker `FavoritesModel` 为扁平收藏列表，不支持原版固定区自定义应用文件夹合并（All Apps Category 视图独立提供分类文件夹）；拖拽重排与各视图切换待实机验收 |
| S03 | I | 字母索引、分类切换和键盘 | 保留 ICU 拼音/假名/谚文与 `#`/`world` 分组；补齐 `AllAppsPage` 分类卡片网格与分类展开网格的键盘方向键导航（`keyNavigationEnabled`），按 26H2 原版行为移除多应用分类文件夹左上角多余的返回按钮（通过点击外部或 `Escape` 关闭）；修复 `AlphabeticalAppsView` 与 `LetterIndex` 的 RTL 左右方向键镜像，补齐 `LetterIndex` `Home`/`End` 跳转、`StartMenuBackground` 圆角卡片表面、`clock-symbolic`/`preferences-desktop-locale` 图标及 `OpenKeySpline`/`CloseKeySpline` 曲线 | 读屏器播报与多语种输入环境下实机交互待维护者验收 |
| S04 | P | 搜索首页、结果及页面几何 | 核实 26300.9974 `SearchUx.UI.dll`（`@0x180b65070`）与 `SearchUx.Core.dll`（`@0x1800ab450`）`WideAtStartupDelta = 440`（`WideAtStartupDeltaMinWidthThreshold = 1024`，叠于 `334px` 基础分栏得 `774px` 小号搜索外框，大屏 `>= 1600px` 对应 `1008px` 外框），与 `popupPosition.js` 的 `758×734` / `992×874` 内层尺寸完全吻合；`SearchHome` 统一接入 `StartScrollBar`，`SearchPage` 补齐筛选胶囊 RTL 排布、`24px` 非整数缩放结果图标与 150ms 防闪烁无结果提示（`wmStartSearchNoResults`） | 150% 缩放下与原版同比例截图及 KWin 合成器定位仍待维护者实机验收；素材归 A05，入口/状态协议归 V07/V08 |
| S05 | I | 搜索真实功能和输入 | 复用 Kicker/Milou 本地应用、文件、系统设置、电源动作、计算器与单位换算及 `SearchHome` 本地建议/快捷搜索/常用应用（无在线推广）；为 `StartSearchField` 新增尾随清除按钮（`wmStartSearchClearButton`，动态扩展 `trailingInset` 并支持 RTL 镜像与清除后保焦），保留 CJK IME 预编辑临时显影与完整键盘导航 | 不同输入法框架（Fcitx5/IBus）与本地索引实机响应待维护者验收 |
| S06 | I | 账号、电源和上下文菜单 | 按 `TileStyles.xbf`（`Metrics_AccountBadgeMenuFlyout_MaxWidth = 278`）、`UserTileView.xbf` 与 `PowerOptionsView.xbf` 对齐底栏弹层宽度上限与菜单职责分离：账户菜单承载账户设置、锁定、注销与切换用户，电源菜单承载睡眠（遵循 `showSleepButton`）、休眠、关机、重启（遵循 `showRestartButton`）及无可用电源项提示（`ShutdownNoChoicesTextBlock`）；`ContextMenu` 补齐多 Activity `subActions` 子菜单展开、勾选项显示，以及 Kicker 应用编辑/卸载/清除最近文件/固定任务栏动作图标映射与最近文件条目 MIME/应用图标渲染 | 真实会话锁定、切换用户、睡眠/休眠与多 Activity 收藏待维护者实机验收；系统认证归 L01/L02 |
| S07 | P | 开始/搜索动效和自身状态 | 任务栏 Start 按钮接入 `FrameAnimation`（`dt <= 20ms` 防吞帧）复现 `AnimatedVisuals::StartDark`/`StartLight` 按压回弹与四窗格顺时针高光波（鼠标点击与 `Meta` 键一致，展开前预留 `16ms` 首帧）；内部子页与弹层（`RecommendedPage`、`AllAppsPage` 分类浮层、`LetterIndex`）接入 `StartResources.xbf` 的 `OpenKeySpline = 0,0 0,1` / `CloseKeySpline = 1,0 1,1` 并遵循系统减弱动画门控；补齐任务栏 Search 打开时点击 Start 原地切换回 Start 首页、点击任务栏 Search 图标/胶囊或 `Win+S` 对称收起、点击任务栏完整搜索框保持焦点等状态机切换 | 外层 `PlasmaCore.Dialog` 打开/收起位移动画受 KWin/Plasma 宿主控制，与原版 `StartSlideDistance` 的实机观感及焦点恢复待维护者验收；跨弹窗关系归 Q15 |

<a name="block-07"></a>

## 07 快捷中心与通知中心

优先级：P1。依赖：A01–A04/A08/A10–A12、T05；M01 负责材质。规范源码归属：`modules/quicksettings/`、`modules/clipboard/`、`modules/calendar/`、`modules/notifications/`、`platform/plasma/popup/`。

依据与实现记录：[快捷中心约定](PANEL_UI_CONTRACT.md#quick-settings)、[通知日历约定](PANEL_UI_CONTRACT.md#calendar-and-notifications)、[原版参数](windows11-26h2-ui-parameters.json)、[托盘实现](../plasma/applets/org.kde.windowsmodern.systemtray)。

| ID | 状态 | 任务范围 | 现有实现 / 已知能力 | 剩余工作 / 验收边界 |
| --- | --- | --- | --- | --- | --- |
| Q01 | I | Win+A 面板布局及底栏 | 按 `controlcenterstyles.xbf` 对齐 `376px` 分页卡片、`328px` 内容组、`24px` 边距、`400px` 二级详情页最小高度与 `48px` 底栏；补齐 `ActionPanel` `Plasmoid.containment` 空屏安全回退与 `Footer` RTL 子项镜像，电池按 `hasBattery` 条件展示并由设置齿轮接入真实系统设置/快捷菜单 | 不同缩放、多屏工作区与历史底栏反馈待维护者实机复验 |
| Q02 | I | 快捷开关、分页、重排 | 保持三列网格、行吸附滚动、条件分页圆点/翻页箭头、拖拽边缘自动滚屏及 `quickSettingsOrder` 隐藏槽位持久化；为 `Tile`/`SplitTile` 补齐键盘菜单键（`Key_Menu`）右键入口，并为 `Page`/`DetailPage` 补齐 `Alt+Left`（RTL `Alt+Right`）/ `Back` 返回快捷键 | 触控屏与多页拖拽实机体验待维护者验收 |
| Q03 | P | 亮度与音量主滑块 | 共享 `27px` 对称端槽、`4px` 轨道与 `18px` 外手柄（`12/14/10px` WinUI 内核态）、120 角度/40px 滚轮聚合、键盘静音及 `F4C3` 原版声音输出角色 | 多外接显示器场景下 PowerDevil 仅暴露不透明显示标识，仍需原生连接器映射方可消歧（当前按约定禁用主轨并引导进入详情页） |
| Q04 | I | Wi-Fi/网络详情 | 复用 `PlasmaNM` 真实扫描与连接模型、单卡片互斥展开（`NetworkSelection`）、WEP/WPA/SAE 密钥校验与显隐切换、连接中进度条；新增 `Activating -> Deactivated` 非主动断开时的连接失败状态反馈（`Can't connect to this network`）及详情页 RTL 继承 | 真实企业级 802.1X、热点切换与弱信号失败场景待维护者实机验收 |
| Q05 | I | 蓝牙详情 | 复用 `BluezQt` 与 `SharedDevicesStateProxyModel`，单连接设备显示 `friendlyName`/多设备显示数量，详情页支持开关切换、添加设备向导、分组列表（补齐 `PlainText`/省略截断与 RTL 边距）、连接/断开及失败状态提示 | 真实蓝牙耳机/外设配对、重连与动态改名待维护者实机复验 |
| Q06 | I | 音频详情和混音 | 保留输入/输出设备折叠路由（首选设备缺失但存在真实设备时保持可选）；为 `VolumeMixerSection` 新增应用图标点击/键盘独立静音切换（`wmVolumeMixerAppMuteButton`）与静音视觉反馈，并为 `InputDeviceSection` 新增麦克风输入音量与静音滑块 | 多声卡/蓝牙音频热插拔与应用流动态增减待维护者实机验收 |
| Q07 | I | 电池与电源模式详情 | `Footer` 电池入口、`BatterySaverToggle` 先前电源模式记忆恢复及 `BatteryPage` 真实 `BatteryControlModel`/`PowerProfilesControl`/`InhibitionControl` 联动完备；修复无电池台式机从节能磁贴右键进入时的动态标题（`Power Mode`）与隐藏空电池块，补齐电量进度条 RTL 镜像 | 笔记本充放电剩余时间、多电池健康度与 `power-profiles-daemon` 实机切换待维护者验收 |
| Q08 | P | 媒体卡片 | 接入 MPRIS、`178px` 高度预算、`12px` 卡片间距、应用来源识别与 `Previous`/`Next` `250ms` 连发；为 `MediaCard` 封面补齐非零整数 DPR `sourceSize` 守卫与圆角 `OpacityMask` 裁切 | 短屏紧凑桌面下媒体卡片与磁贴分页共存预算及媒体时间进度呈现仍待原版实机对比确认 |
| Q09 | I | Win+V 剪贴板 | 复用真实 Klipper 历史（`moveToTop` 保留完整 MIME）、多类型文本/图片预览（补齐非零整数 DPR `sourceSize` 与 RTL 对齐）、固定/删除、保护已固定项的条件 `Clear all`、隔离加载的 `EmojiPicker`（新增 `wmEmojiSearchClear` 清除按钮与表情/颜文字/符号网格方向键及回车选取），并补齐剪贴板列表 `Up`/`Down` 键盘导航与 `Delete` 键删除 | Wayland 下跨应用粘贴、大图历史与 Fcitx5 联动待维护者实机验收 |
| Q10 | P | Win+K 投屏 | `ActionPanel` 在检测到 `org.gnome.NetworkDisplays` 时显示 `Cast` 磁贴（补齐悬停提示），并在 `windows-shortcuts.py` 中仅当桌面存在 `org.gnome.NetworkDisplays.desktop` 且 `Meta+K` 未被占用时条件绑定/备份恢复 `Win+K`，不制造虚假入口 | KDE Plasma 6 无内置原生快捷中心 Miracast 子页，当前委托独立 `NetworkDisplays` 窗口处理设备发现与连接，保留宿主边界说明 |
| Q11 | I | 其余快捷开关及条件可用性 | 逐项核查全部 10 个快捷磁贴（网络、蓝牙、飞行模式、节能、夜间模式、深色模式、麦克风静音、移动热点、投屏、辅助功能）：均绑定真实系统后端并按硬件/服务可用性条件显隐，排除未接通 Wayland 原生服务的 `TouchpadToggle` 占位实现，补齐 `Cast`/`Accessibility` 提示文本 | 各硬件开关在不同内核/驱动环境下的可用性待维护者实机验收 |
| Q12 | P | Win+N 通知/日历整体几何 | 按 26H2 `Styles.Win11.xbf`（`NotificationCenterFlyoutWidth = 360`、`NotificationCenterFlyoutMargin = 12,8,12,0`、`NotificationCenterFlyoutActualWidth = 312`）对齐 `336px` 飞出卡片宽度（内层 `312px`）；修复子级面板组件 `Plasmoid.screenGeometry` 返回 `0×0` 误触发 `720` DIP 回退（将通知区死锁在 `278` DIP 的根因），改为由 `popupPanelWindow.screen` / `panelContainment.screenGeometry` 读取真实屏幕尺寸，使无通知、单条通知、多条通知、分组展开及日历展开/折叠态均按真实内容高度紧贴伸缩并仅在触达屏幕可用工作区上限时启用 `FluentScrollBar` | 无通知/单条/多条/分组展开与日历折叠联动高度在 `2560×1600@150%` 及短屏环境待维护者实机复核 |
| Q13 | I | 通知内容、历史、toast 和勿扰 | 共享 `NotificationManager` 历史与传输进度（`Clear all` 不取消运行中任务）；同时保留应用分组头与单条通知卡片各自的悬停 `···` 与 `×` 按钮（静息隐藏、各自独立悬停响应）：分组头 `···` 菜单提供“关闭应用全部通知 / 转到通知设置 / 设为高优先级（或移除优先级）”并通过 `DelegateModel` 接入真实分组置顶排序（持久化至 `highPriorityApplications` 并在 `ToastManager` 支持勿扰期高优先级横幅突破），单条通知 `···`/右键菜单仅在文本截断或已展开时条件显示“展开/折叠通知”；修复 `model.image` 非空但无像素时的 `48px` 左侧空白缩进；点击“转到通知设置”时单次调用 `KCMLauncher.openSystemSettings`（保住 Wayland `XDG_ACTIVATION_TOKEN` 前台激活）并通过 `closeFlyoutForExternalWindow()` 不回抢面板焦点、固定 `toastDialog.flags` 不重建 Wayland 表面，彻底解决通知设置失焦垫底难以关闭的问题；支持 `1..3` 张堆叠 Toast 独立 `8px` 圆角 Acrylic | 真实应用通知动作、高优先级分组置顶、右键通知设置跳转关闭与勿扰规则实机交互待维护者验收 |
| Q14 | I | 日历与时钟 | 对齐 Windows 11 26H2 原版日历布局与区域规则：新增 `lunarCalendar.js`（1900–2100 农历朔望闰月、二十四节气与传统节日，在 `zh_CN`/`zh_TW` 区域自动启用并支持 `alternateCalendar` 配置），保留可点击回到今日的顶部日期标题栏（含农历副标题）、折叠/展开箭头、月/年/十年三级原位缩放、双行公历+农历/节气/节日单元格、鼠标滚轮与触控板翻页及底栏专注时段（Focus），移除原版日历飞出面板不存在的 `32px` 顶部秒表大时钟、`TimeZoneView`、`DayAgenda` 日程列表、`Wk` 周数列与事件圆点 | 触控板手势、公历/农历节气对照与跨日午夜刷新待维护者实机验收 |
| Q15 | I | 跨弹窗互斥、焦点和独立开关 | 同面板 `PanelPopupHost` 统一持有 `PanelPopupController` 与 `PopupEffects`，保持 `tray`/`clock` 互斥、`start` 同焦点组独立共存及 `180ms` 外部失焦收起与 `pin` 保持打开；修复 `Win+V` 剪贴板通过 `Esc`、关闭按钮、条目选取或二次按 `Win+V` 关闭时未调用 `restoreShellPopupFocus()` 的焦点组断链问题 | 多面板、多显示器点击切换与焦点恢复实机表现待维护者验收 |

<a name="block-08"></a>

## 08 窗口管理与动画

优先级：P1。依赖：A03/A08/A10/A12、M02；与 Shell 组件并行。规范源码归属：`modules/windowmanager/`、`modules/run/`、`platform/plasma/shortcuts/`。

依据与实现记录：[窗口视觉规范](WINDOWS11_FIDELITY.md#native-material-implementation-boundary)、[应用标题栏](APP_WINDOW_CHROME.md)、[样式规范](STYLE.md#alt-tab-window-switcher)。

| ID | 状态 | 任务范围 | 现有实现 / 已知能力 | 剩余工作 / 验收边界 |
| --- | --- | --- | --- | --- |
| W01 | P | 窗口装饰和标题栏 | Aurorae 深浅色共享源码（`30px` 标题栏高、`46×30px` 最小化/最大化/关闭命中区、`1px` 边框、`12px` 阴影外边距、活动/非活动文字与底色区分及 `#C42B1C` 关闭悬停）已统一由 `window-frames.py` 生成 | 活动/非活动切换、双击最大化、标题栏右键菜单及 150% 分数缩放边缘表现待维护者实机验收 |
| W02 | I | 窗口圆角和阴影 | 新增 `modules/windowmanager/roundedcorners/`（`kwin_effect_windowsmodern_corners`，遵循 GPL-3.0-or-later 适配参考 `matinlotfali/KDE-Rounded-Corners` 并保留完整版权与来源声明）：在 KWin 6.8 `OffscreenEffect` 合成器层以单位分解（`innerMask + borderBand + (1 - shapeMask) == 1`）统一普通窗口（SSD）、自绘窗口（CSD）与无边框窗口的四角 SDF 抗锯齿圆角（普通/对话框/CSD/无边框 `8` DIP，工具窗口 `4` DIP，旋转无关导数 `dot(dPosY, dUvY) < 0` 适配 `90°/270°` 竖屏与 `100%/125%/150%/200%` DPI）、消除 Aurorae 顶角二次抗锯齿缺口的 `1` DIP 描边（深色 `#3F3F3F`/`#2A2A2A`、浅色 `#E5E5E5`/`#D5D5D5` 及动态强调色边框）及零接缝 `auroraeShadowFalloff` 活动/非活动高程阴影（`0.28`/`0.16`，重塑 SSD 方底角阴影、保留 CSD 外扩阴影、为无阴影无边框窗口及 Kvantum/桌面 `QMenu`/`QToolTip` 补绘解析 SDF `ThemeShadow` 并同步 `setBorderRadius` 裁除直角模糊漏边）；最大化、全屏（自动 `unredirect` 且 `blocksDirectScanout()==false` 保全直通扫描）及贴边分屏/Snap Layouts 自动收平为 `0` DIP 并支持 `120ms` 过渡；纳入命令式与声明式 NixOS/HM 构建恢复链路及 Aurorae 安全回退 | NixOS 26.11 / Plasma & KWin 6.8.3 / NVIDIA Wayland 实机编译部署、普通/CSD/无边框窗口四角描边与阴影、最大化/全屏直通扫描/分屏过渡、XWayland/多屏多 DPI（`100%/125%/150%/200%`）及卸载回退待维护者实机验收 |
| W03 | P | Alt+Tab 切换器 | KWin `TabBoxSwitcher` 居中浮层支持等高按窗口宽高比自适应卡片、自动换行居中、中键/悬停关闭按钮（补齐按压深红反馈）、软件渲染无遮罩降级及多屏当前屏幕定位；补齐 `SwitcherView` 图标 `roundToIconSize: false` 及 RTL 行内卡片排布与左右方向键镜像 | 多显示器焦点屏切换、大量窗口滚动及快速连按 `Alt+Tab` 实机表现待维护者验收 |
| W04 | P | Win+Tab 任务视图及虚拟桌面 | `Task View` 任务栏按钮（优先加载 26H2 双色调原始素材）与 `windows-shortcuts.py` 统一将 `Win+Tab` 绑定至 KWin 原生 `Overview`（保留真实窗口堆叠、搜索与虚拟桌面增删切换后端）；针对 KWin 6.8 `OverviewEffect`（`QuickSceneEffect`）直接通过 QML `WindowThumbnail` 渲染 Dock 表面而不经过 `Effect::drawWindow` 的合成机制，将 `panel-background.svg` 校准为 `0.72` 并在常规桌面由 `u_acrylicBaseVeil` 代数反混色、在 `screenTransformed` 过渡帧无缝切换宽模糊壁纸基底，消除进出 `Win+Tab` 时的任务栏闪蓝/闪透 | 原生 KWin Overview 顶部虚拟桌面条与 26H2 底部桌面缩略条存在宿主布局差异，进出 `Win+Tab` 零闪烁表现待维护者实机确认 |
| W05 | P | Snap Layouts 布局选择和贴靠 | 拖至顶边 `SnapBar`（`72×44` 六布局自适应窄屏缩放）与可选 Konsole 最大化按钮悬停 `CaptionSnapPicker` 共用 `layouts.js` 整数像素无隙网格与 `minSize`/`maxSize` 校验，补齐 `90ms` 悬停微交互过渡（受 `shortDuration > 0` 门控） | 通用 Aurorae 窗口最大化按钮悬停未受 KWin 暴露独立脚本钩子，实机拖拽与多屏跨屏释放待维护者验收 |
| W06 | P | Snap Assist、持久贴靠组与后续填充 | 新增 `SnapAssistPicker.qml` 与 `layouts.js` 剩余槽位/占用检测（`sameCellGeometry`、`remainingLayoutCells`）：在拖顶或标题栏贴靠完成后自动跳过已占用槽位，在下一个空槽中心展示当前桌面候选窗口缩略图选择器（`KWin.WindowThumbnail`、`roundToIconSize: false`、软件渲染降级、不抢占已贴靠窗口 Wayland 焦点），支持 2/3/4 分区顺序连续填充并在激活其他窗口、移动/关闭已贴靠窗口或切屏/切桌面时自动收起 | KWin 脚本层不提供跨任意 3/4 分区的任务栏持久贴靠组集合或联动分割线拖拽（KWin 自定义平铺树为桌面全局而非成对窗口组），已在 `APP_WINDOW_CHROME.md` 记录合成器边界并待实机验收 |
| W07 | P | 窗口生命周期和系统动效 | 完成 26H2（`21h1_themeresources.xbf` `167/333/500ms`、`SystemTrayResources` `300ms`、`LockApp` `100/200/400/750/0ms`）与全仓 KWin/Plasma/QML 动效盘点并归档至 `WINDOWS11_FIDELITY.md`；补齐锁屏 `MainBlock` `errorPulse`、`SnapBar`/`CaptionSnapPicker`/`SnapAssistPicker` 等全部 QML 微交互对系统减弱动画（`Kirigami.Units.shortDuration <= 0`）的零时长门控 | KWin 原生打开/关闭/最小化/最大化曲线与 26H2 DWM 体感对比待维护者实机验收 |
| W08 | P | OSD 与全局快捷键 | `osd/contents/code/main.js` 将音量、亮度、麦克风、键盘布局等原生 OSD 统一重定位至当前工作区底部居中（底边上 `12px`，防重入且多屏安全）；`windows-shortcuts.py` 完整覆盖 `Win+Up/Down`（`snapkeys`）、`Win+Tab`、`Win+R`、`Win+M`、`Win+Home`、`Win+A/N`、`Win+V`、`Win+K`（条件绑定）、`Win+PrtSc`/`Alt+PrtSc` 与 `Ctrl+Shift+Esc`，冲突检测与备份恢复齐备 | OSD 内部条目仍复用 Plasma 原生 OSD 内容布局（未重写独立 QML OSD 服务），实机按键无冲突表现待维护者验收 |
| W09 | I | Win+R 运行窗口 | `RunDialog.qml` 接入真实命令执行、多屏工作区居中、窄高屏与大字号自适应、IME 组合态保护及 RTL 镜像；新增 `Up`/`Down` 历史命令回溯（保存未提交草稿并去重持久化至 `runCommandHistory`）、`Cancel` 按钮（`wmRunCancelButton`）与关闭后 `restoreShellPopupFocus()` 焦点归还，无托盘或卸载托盘时由 `ShellShortcutRouter` / `run-release` 平滑回退原生 KRunner | Wayland 多显示器定位、权限拦截提示与实际应用启动待维护者实机验收 |

<a name="block-09"></a>

## 09 锁屏、登录及启动外观

优先级：P1。依赖：A01–A04/A05–A12、M01；不改变认证或电源后端。规范源码归属：`modules/lockscreen/`、`modules/login/`、`modules/boot/`、`core/animations/`、`core/logic/`。

依据与实现记录：[样式规范](STYLE.md)、[登录原版参数与部署](NATIVE_COVERAGE.md#shared-control-evidence-and-credential-hosts)、[项目安装说明](../README.md#optional-boot-and-login-appearance)。

| ID | 状态 | 任务范围 | 现有实现 / 已知能力 | 剩余工作 / 验收边界 |
| --- | --- | --- | --- | --- |
| L01 | P | Win+L 锁屏及凭据页 | 保持 `kscreenlocker` 真实 PAM 认证、指纹/智能卡提示、`ScreenMonitor` 6.8 多屏指针跟随、`MediaControls`、`NoPasswordUnlock`；对齐 `320×36` 密码凭据框、`28px DemiBold` 用户名及 `40×40`（`20px` 图标、`24px` 边距）底栏状态按钮；按 26H2 原版补齐凭据界面右下角**网络**（`LockNetworkFlyout.qml`：实时 `PlasmaNM` 连接状态卡片 + 硬件 Wi-Fi 与飞行模式快捷磁贴，严格遵守 PAM 锁屏安全边界不打开会话内设置或密钥编辑窗）、**辅助功能**（`LockAccessibilityFlyout.qml`：屏幕键盘、高对比度主题与大号文本 `1.18×` WinUI 开关）及**电源**（睡眠/休眠/关机/重启）二级面板、三弹层互斥展开、底栏按钮激活高亮及 `Escape`/外部点击二级收起并自动归还密码框焦点 | 默认头像仍为 Fluent 兼容轮廓（见 A05），`kscreenlocker` 安全沙箱不允许未解锁添加新加密 Wi-Fi 配置，PAM 解锁与三组二级面板待维护者实机验收 |
| L02 | P | 系统登录管理器 | 独立可选 Plasma Login Manager greeter 具备受校验的 `greeter-native-assets.py` / `greeter-colors.py` 私有素材与深色方案同步、`SignInWelcome` 欢迎过渡及会话/键盘/网络/电池/电源底栏；为 `Login.qml` 新增按住显示密码按钮（同步 `GreeterState.showPassword`）与空密码框方向键切用户的 RTL 镜像，为 `WinUserSwitcher` 补齐 `Tab`/`Up`/`Down`/`Enter` 键盘切换与无障碍属性，并暂停隐藏态 `WinClock` `1Hz` 计时器 | NixOS 常规安装默认不替换系统登录管理器，可选构建部署与多用户/多会话切换待维护者单独确认并实机验收 |
| L03 | P | 启动、注销、休眠恢复和 Splash | 对齐 26H2 `segoen_slboot.ttf`（`U+E100..U+E176`）：KSplash（`Splash.qml`，`38%` 高度处圆角外廓四窗格 `#0078D4` 徽标 + `72%` 高度处 `42px` 无级伸缩圆弧）与登录欢迎页共用 `SignInProgress.qml` 单轮廓伸缩圆弧（`2000ms` 周期，仅在可见时运行且不阻塞会话就绪），Plymouth 可选主题（`windows-modern.script` + `boot-frames.py`）共用相同 `120px` 圆角外廓徽标与单轮廓圆弧帧序列并在关机态隐藏启动徽标仅展示真实系统状态文本 | Plymouth 不通过 `GetMode` 区分独立重启标识，LUKS 解锁提示与真实冷启动/注销/休眠恢复帧过渡待维护者实机验收 |
| L04 | P | 壁纸、声音及其模式适配 | 完成本地 26H2 `Web/`（22 套壁纸包）与 `Media/`（70 个 WAV）逐项盘点并记录于 `WINDOWS11_FIDELITY.md`：`Windows-modern` 同时封装浅色 `img0.jpg` 与深色 `img19.jpg`（含校准强调色元数据），由 Plasma `org.kde.image` 随深浅色自动切换且桌面保持 `preserveAspectFit` 不裁切原图，锁屏独立配置 `img100.jpg`；18 个核心系统音效映射为 20 个 Freedesktop 事件并刻意排除 52 个闹钟/铃声/语音及默认静音窗口音效，保留用户静音偏好与第三方应用音效 | `Windows Background.wav`（滑块提示）与 `Windows Unlock.wav` 未纳入当前固定私有 `runtime` 清单，如需增补待维护者更新私有资源索引后实机验收 |

<a name="block-10"></a>

## 10 文件管理器与终端

优先级：P2。依赖：A03/A08/A10–A12、W01/W02/W05；保留原生应用后端。规范源码归属：`modules/explorer/`、`modules/terminal/`、`modules/browser/`、`platform/qt/konsole/`、`nix/`。

依据与实现记录：[应用布局实现及边界](APP_WINDOW_CHROME.md)、[样式规范](STYLE.md)、[Dolphin 补丁](../app-decorations/dolphin)、[Konsole 插件适配器](../platform/qt/konsole)。

| ID | 状态 | 任务范围 | 现有实现 / 已知能力 | 剩余工作 / 验收边界 |
| --- | --- | --- | --- | --- |
| E01 | P | Konsole 集成标题栏 | 按维护者确认默认保留原版 `Konsole` 布局行为（`install-nixos.sh` 默认 `with_konsole=0`，升级时自动清理隔离启动器与 `TerminalApplication`/`TerminalService` 覆盖并恢复原版状态；`platform/qt/konsole` 仅作为显式 `--with-konsole` 可选实现保留） | 默认保持原版 `Konsole` 布局、彩色 `utilities-terminal.svg` 图标与零侵入升级恢复待维护者实机验收 |
| E02 | P | 终端内容、配色及交互外观 | 按维护者确认默认保留原版 `Konsole` 布局与会话外观（`install-nixos.sh`/`packaging/install-apps.sh` 默认不注入 `app-appearance.py apply`，并在检测到历史备份 `app-appearance.json` 时自动执行 `restore` 恢复原版 `konsoleui.rc`/`sessionui.rc` 与配置；移除 `actions/utilities-terminal` 符号覆盖使 `org.kde.konsole.desktop` 统一显示彩色 `>_` 图标） | 默认保持原版 `Konsole` 会话布局与统一彩色图标待维护者实机验收 |
| E03 | P | Dolphin 基础外观和局部布局 | 按维护者确认默认保留原版 `Dolphin` 布局行为（`install-nixos.sh` 默认 `with_dolphin=0`，升级时自动执行 `app-appearance.py restore` 恢复原版 `dolphinui.rc` 并清理历史 `org.freedesktop.FileManager1.service` 覆盖；仅通过 Kvantum、配色与 `windows-modern` 图标提供无侵入视觉一致性） | 默认保持原版 `Dolphin` 工具栏/侧栏布局与 150% 缩放表现待维护者实机验收 |
| E04 | P | Dolphin Explorer 结构和菜单缺口 | 按维护者确认默认保留原版 `Dolphin` 行为，不默认挂载 `Windows Modern Explorer` 隔离启动器并在升级时自动清理遗留 `windowsmodern-dolphin.desktop`（`modules/explorer/patches/` 与 `nix/dolphin-chrome.nix` 仅保留给显式 `--with-dolphin` 可选构建） | 默认原版 `Dolphin` 与任务栏“文件”固定入口联动待维护者实机验收 |
| E05 | P | 其他 KDE/Qt 应用窗口的一致性 | 完成全仓通用 Qt/KIO 控件与日常应用消费者清单盘点并记录于 `APP_WINDOW_CHROME.md`：覆盖 Kvantum + `WindowsModern{Light,Dark}.colors` + `windows-modern` 图标下的通用对话框（`KFileWidget`/`KIO::RenameDialog`/`KPropertiesDialog`/`QMenu`）、`Dolphin`、`Konsole`、`KWrite`/`Kate`、`Haruna`、`Spectacle`；同步将可选 `Firefox` `userChrome.css` 最大化/还原图标升级为 Windows 11 `rx=1.5` 圆角几何并补齐按压态；明确列出 `System Settings`/`System Monitor`/`Discover`（仅覆盖图标与配色，不重建内部 Kirigami 页面）及 GTK4 应用边界 | 各日常 Qt 应用在深浅色切换、手动/自动强调色刷新及 150% 分数缩放下的实机表现待维护者验收 |

<a name="block-11"></a>

## 11 安装、兼容性与性能

优先级：P2（稳定性问题即时处理）。依赖：贯穿所有工作块，不等待视觉完成才处理回归。规范源码归属：`packaging/`、`platform/nixos/`、`nix/`、`scripts/materialize-modules.py` 及顶层安装/恢复入口。

依据与实现记录：[安装说明](../README.md#nixos)、[开发流程](CONTRIBUTING.md)、[发布和打包](RELEASE.md)、[NixOS 入口](../install-nixos.sh)。

| ID | 状态 | 任务范围 | 现有实现 / 已知能力 | 剩余工作 / 验收边界 |
| --- | --- | --- | --- | --- |
| V01 | I | NixOS 安装、增量更新及回滚源码路径 | 同时提供命令式（`./install.sh` / `./install-nixos.sh` `1/2/3` 数字菜单、可逆快照备份恢复，并以内容寻址文件名 `kwin_effect_windowsmodern_corners_<token16>.so` + `org.kde.KWin /Effects` `loadedEffects` 实时校验绕过长驻 `kwin_wayland` `QLibraryStore` 同名路径缓存、无需注销即刻热加载新版 C++ 合成器插件）与参考 `catppuccin/nix` 设计的声明式部署接口（`flake.nix`、`nix/options.nix`、`nix/packages.nix`、`nix/nixos-module.nix`、`nix/hm-module.nix`：暴露 `nixosModules.windows-modern`、`homeModules.windows-modern`、`overlays.default` 及独立包输出），100% 复用 `materialize-modules.py`、`appearance-packages.py`、C++/KWin6 插件配方与本地私有 `./26H2` 导入器，支持动态/手动强调色、可写 Kvantum/Aurorae 运行时目标、NixOS/HM 世代升级回滚及与 `install-nixos.sh` 快照的互斥保护；默认锁定保留原版 Dolphin 与 Konsole 布局（`apps.{konsole,dolphin}.enable = false`） | 命令式三选项菜单与声明式 Flake / NixOS / Home Manager 模块在目标机器上的构建切换、升级回滚待维护者实机验收 |
| V02 | P | 其他 Plasma 6 环境及 ABI 兼容 | `install.sh` / `uninstall.sh` 分阶段批处理（失败组件拒绝重置面板布局并提示 `--restore`）、独立 Home Manager `QT_PLUGIN_PATH` 注入、`qt-plugin-dir.sh` 插件目录探测、Fedora `fix-dolphin-statusbar.sh` 补丁预检及 Konsole/Dolphin/Kvantum 显式上游版本门控均已核查 | 不同发行版 Qt/Plasma 次版本升级、X11 会话与缺省可选依赖的真实安装恢复待维护者验收 |
| V03 | I | 完整私有包与公开包边界 | 已有资源 pin、成员/哈希检查、私有包与公开包区分、失败不发布的源码路径 | 维护者实际打包及安装验收另记；体积不是完整性依据 |
| V04 | P | 全局源码与静态检查覆盖 | 完成全仓 `materialize-modules.py --check`（`628` 生成文件 + `48` 源码入口零漂移）、`verify-svg-aliases.py --check`（`741` 组 canonical SVG / `2,788` 语义别名 / `4,995` 主题 SVG）、`icon-coverage.py`（0 断链、0 未映射源码引用）、`check-startmenu-keys.py`、`install-translations.py --check`（10 语言 `4,306` 条译文）、`popup-frames.py --check`、`panel-frames.py --check`、Python `ast.parse`、JSON/XML/SVG 解析、全部 9 个 Nix 表达式 `nix-instantiate --parse`、Qt `check-qml-syntax.sh`（`267` 个 QML + 新增 JS 模块 `qmlcachegen --only-bytecode`）及修改 C++23 单元（`cornersshader`、`cornerseffect`、`plugin`、`moc_cornerseffect`、`menulayout`）针对 KWin `6.8.3`/Qt6/KF6 的 `g++ -fsyntax-only -std=c++23 -fPIC -Wall -Wextra -Werror` 零告警核验（按规范仅执行静态检查，未运行构建、自动化测试或 CI） | 新批次 C++ 插件与 Flake 派生实机编译构建、单元套件复跑、CI 执行与实机集成测试留待维护者批准后运行 |
| V05 | P | 无障碍、语言与输入兼容 | 全仓主要组件已补齐 `Accessible.role`/`name`/`onPressAction`、键盘方向键/菜单键/`Alt+Left` 导航、`Text.PlainText` 防注入、IME `inputMethodComposing` 提交/取消保护、RTL `LayoutMirroring` 镜像，以及覆盖 `zh_CN`/`zh_TW`/`ja`/`ko`/`de`/`fr`/`es`/`ru`/`pt_BR`/`it` 共 10 种主流系统语言的微软官方术语翻译目录、`metadata.json` 多语言名称、`lockText.js` 10 语言回退与安装脚本终端语言自动识别进度条 | 屏幕阅读器（Orca）、Fcitx5 候选窗跟随、阿拉伯/希伯来 RTL 会话及触控板/触摸屏手势待维护者实机验收 |
| V06 | P | 运行性能、资源开销与长时稳定性 | 完成全仓第二轮性能、解码尺寸、信号解绑、软件渲染与 GPU 显存审计：为 `Splash.qml` `wallpaperImage` 补齐 `<= 960×600` 预降采样 `sourceSize`（避免 `FastBlur` 前解码完整 4K/8K 壁纸，全仓 `11/11` `Image` 均受尺寸上限约束）；修复 KWin `osd/contents/code/main.js` 在 `windowRemoved` 时未断开 `frameGeometryChanged`/`outputChanged` 的信号累积问题；为 `AccountAvatar`、`DefaultAccountPortrait`、`MediaCard`、`MenuRepresentation` 补齐 `GraphicsInfo.api !== GraphicsInfo.Software` 门控；`StartLogoIcon` `FrameAnimation` 仅在过渡期运行（静息零唤醒）；`kwin_effect_windowsmodern_corners` 采用 `256×160`（`160 KB`）事件驱动壁纸缓存、`128px` 量化复用 FBO、局部脏区裁剪与析构器显式 GL 资源释放 | 目标机器（NixOS `2560×1600@150%`）冷启动耗时、内存/CPU/GPU 占用与长时睡眠唤醒稳定性由维护者实机记录验收 |
| V07 | P | 模块间显式数据和动作接口 | 原生模型、路由及信号已有；PinnedPage/AllAppsPage/AlphabeticalAppsView/RecommendedPage/SearchPage 与 ListItemDelegate 全部通过显式属性、回调与激活/右键信号与宿主通信，CompactRepresentation/MenuRepresentation 显式传递按钮锚点与 Kicker 模型，SearchPage 显式接收 searching、appLookup、favoritesModel 与 appsModel；SystemTrayState 通过 reconcileHostExpansion 输入及 hostExpansionRequested 信号同步宿主，ExpandedRepresentation、HiddenItemsView、PlasmoidPopupsContainer、ExpanderArrow、CurrentItemHighLight、ItemLoader、AbstractItem、PlasmoidItem、BackgroundAppItem 均显式接收 trayRoot/trayState/popupDialog/preloadHost；Icon Tasks 的 LayoutMetrics.js、TaskList、Task、GroupDialog、ContextMenu、ToolTipDelegate、ToolTipInstance、ToolTipWindowMouseArea、MouseHandler、AudioStream、PulseAudio、PlayerController 及懒加载角标/进度/缩略图覆盖层全部使用显式宿主输入；LockScreen/MainBlock/MediaControls 与 Login 移除跨文件隐式外层 ID 访问 | 冻结架构清单第 6 项已完成；Start/clock 同面板可选能力宿主生命周期归 V08，跨模块完整交互链路与编译期 QML 绑定行为待维护者实机验收 |
| V08 | P | 全局能力与可选组件生命周期 | Corona 所有的 ShellAppearanceMonitor 与 ShellShortcutRouter 由任一已加载原生壳插件（System Tray、Icon Tasks、Desktop Context Menu）通过跨插件安全的 QObject/QMetaObject 接口初始化，无托盘冷启动仍可启动壁纸/配色监听并接管已迁移的 Win+R/V 原生回退，独立卸载托盘同步释放 Win+R/V；每个面板 Containment 通过 PanelPopupHost（`windowsModernPanelPopups`）独立持有 PanelPopupController 与 PopupEffects，Start/clock/tray 共用同面板焦点组与 split blur 且不依赖托盘存活；Start/clock/tray/taskbar 在移除（含 undo 期）或跨面板迁移时自动收起弹窗并跳过已标记销毁的实例 | 冻结架构清单第 7 项已完成；多屏、动态重建、会话退出、混合包与 ABI 实机生命周期待维护者验收，不增加常驻服务 |


## 架构与耦合复核（2026-11-27）

审查基线 f54fb1f2f7ab。通过 Git tree 递归取得选定目录的完整文件清单（响应均未截断），对关键入口、路由、模型、状态、资源生成、安装、应用桥接和静态检查进行源码审查。本节只记录直接确认的关系与待处理问题，不推断已经发生的运行故障。

| 目录 | Git blob 条目 | 范围 |
| --- | ---: | --- |
| plasma/ | 509 | 其中 QML/JS/C++/头文件 283 个 |
| scripts/ | 109 | 生成、资源、配色、安装及开发工具 |
| app-decorations/ | 12 | 应用与渲染器适配 |
| nix/ | 4 | 版本匹配的构建定义 |
| tests/ | 109 | 现有验证场景；本次未执行 |
| docs/ | 31 | 技术文档与参考数据 |

上述条目数不含其他顶层目录、第三方子模块内部文件及私有原版资源。目录和哈希核对不等于逐文件语义审查。结论：项目已有组件分离、部分公共资源与接口；尚未彻底解耦。

### 功能模块归类复核（2026-11-27）

基于 testing 提交 `01ad5c1f`，递归检查完整 Git tree 与
`core/source-map.json`。确认 19 个功能模块目录、233 个模块源码、配置及资源文件。
其中 230 个由 source-map 的 tree/file 映射直接收录，另外 3 个任务栏布局
模板/正文由两条 rendered 规则消费。没有未归属的模块源码、配置或资源，也没有重复
的生成输出目标。

原生宿主与功能源码所有权已明确：System Tray 组合 systemtray、
quicksettings、clipboard、run；Digital Clock 组合 calendar、notifications；
Start 组合 startmenu 与 search/startmenu 页面，Search 另有独立任务栏 applet。
Search 使用 Start 所有的模型辅助函数和原生动作。Calendar 使用
notifications 所有的提示图标策略。NotificationHistory 当前复用
Calendar 目录中的 Win11Palette/FlyoutButton，这两项已识别为公共控件归属，
留待既有的「公共控件归类」处理。详细边界记录在
[功能模块目录说明](../modules/README.md)。

结论：八项冻结清单中的「功能模块归类」完成。此结论只表示源码所有者、
宿主组合和已知跨模块依赖已经归类，不代表 V07 模块接口、V08 生命周期、
A14 公共源码或第二项公共控件归类完成。未修改运行时代码，未运行构建、
自动化测试、CI、打包或实机验收。

### 公共控件归类首轮复核（2026-11-27）

基于 testing 提交 `ac25c680`，确认 `Win11Palette.qml` 与
`FlyoutButton.qml` 同时服务 Calendar 和 Notifications。此前两者
位于 `modules/calendar/ui`，造成 Notifications 依赖 Calendar 功能目录。
现将两份源码原样迁入 `core/controls`，Git blob SHA 保持不变；
`core/source-map.json` 继续将它们生成到 Digital Clock 原有的
`contents/ui` 路径，因此 QML 类型名称、相对导入和运行时包布局不变。
Calendar 与 Notifications 仍共享同一原生通知模型和弹窗宿主。

模块源码由 233 降为 231，公共控件源码增加 2；模块目录的 228 个
直接映射源与 3 个布局渲染输入均保持唯一输出。此轮只处理已确认的
跨功能共享控件，不代表公共控件全量归类或 A10–A12 视觉验收完成。
未修改控件属性、尺寸、颜色、状态或交互；未运行构建、测试、CI、
打包或实机验收。

### 公共控件归类后续复核（2026-11-27）

继续复核 Login 与 LockScreen 两个独立宿主。确认 `WinAvatar.qml` 与
`AccountAvatar.qml` 的图片裁切、圆形遮罩和默认头像回退实现一致，差异仅为
默认尺寸；当前所有调用方均显式传入尺寸，两个宿主的默认值也均为 160。
现由 `core/controls/AccountAvatar.qml` 作为唯一编辑源，source-map 将它分别
生成到原有 `WinAvatar.qml` 与 `AccountAvatar.qml` 路径，保留原 QML 类型名、
包路径、布局输入和资源解析位置。

Login 与 LockScreen 的 `VirtualKeyboardButton.qml` 使用同一
`KWinVirtualKeyboard` 状态和切换动作，差异在不可用时的呈现及标签。
现统一到 `core/controls/VirtualKeyboardButton.qml`，通过
`lockScreenPresentation` 保留 Login 隐藏不可用入口、LockScreen 保留禁用的
Accessibility 入口；继续使用原 `Loader` 隔离可选键盘模块，并保留
`LockText.tr` 中文回退。没有增加服务或后端。

本轮删除 4 份模块内重复实现，新增 2 个 core 唯一编辑源。当前 19 个功能模块
含 227 个源码、配置和资源文件，224 个直接 tree/file 映射，另有 3 个布局
渲染输入。source-map 输出目标唯一。结合既有共享控件映射和模块宿主关系复核，
未发现其他已确认的跨模块控件遗漏。冻结架构清单第 2 项「公共控件归类」完成。
A14 仍为 P，其余公共视觉参数和语义角色统一属于既有独立工作，不在本项结项范围内。

仅做源码和映射静态审查，未运行构建、自动化测试、CI、打包或实机验收。

### 部署副本清理复核（2026-11-27）

基于 testing 提交 `6d7eb215`，重新核对完整 Git tree、`core/source-map.json`、
所有源映射目标、安装入口和归档验证路径。当前映射包含 37 个目录映射、
185 个文件映射和 2 个布局渲染规则，共 613 个部署输出：569 个生成文件、
44 个受校验的相对源码入口。所有输出目标唯一；583 个 core/modules/platform/
packaging 文件均已映射或属于明确的文档元数据豁免，没有未归属源码。

原生输出目录中仍由 Git 跟踪的 105 个文件，分为 44 个映射源码链接和
61 个独立文件。44 个链接均为 Git symlink 条目，逐一核对其 Blob 内容与
source-map 计算出的相对目标一致。569 个生成输出没有被 Git 跟踪的实体副本。
剩余 61 个文件由 4 个保持原生路径的 Nix 表达式、12 个 applet 构建说明/
开发脚本/测试/预览文件，以及 45 个资源采集、研究、Store 发布和开发辅助文件
组成；均不属于重复部署实现。4 个 Nix 表达式保留原路径，以维持相对路径、
构建身份和调用方式。未发现重复的源码代码文件或重复输出目标。

安装链路复核：常规 `install.sh` 在调用组件脚本前执行 `--prepare`；
NixOS 安装入口先准备并在构建后复核；完整包从同一 Git commit 归档，
再将生成输出写为真实文件；owner 包验证拒绝源码软链接。卸载入口使用
稳定源码链接和原生路径，不依赖重新生成文件。

另补齐 materializer 的文件级输出检查：目录映射继续递归拒绝未映射文件；
对独立文件映射的父目录，使用 Git 跟踪清单保留已跟踪的开发文件，并拒绝
未跟踪的多余文件或未声明软链接。检查只报告，不自动删除；归档临时目录
不受此工作区检查影响。这样旧分支留下的 ignored 文件副本不会静默混入
下一次安装或打包。

冻结架构清单第 3 项「部署副本清理」完成。图标主题中同内容的 SVG 命名别名
留在既有第 4 项「SVG 资源统一管理」处理，本项不擅自改动资源语义。
仅进行源码、映射、Git 文件身份和调用链静态审查，未运行构建、测试、CI、
打包或实机验收。

### SVG 资源统一管理复核（2026-11-27）

基于 testing 提交 `50c80309`，逐项盘点完整 Git tree 中的 5,172 个 SVG。
其中 `icons/windows-modern` 有 4,991 个 SVG，识别出 740 组完全相同的
Git blob 内容，涉及 3,524 个文件路径；为每组指定一个 canonical SVG，
其余 2,784 个路径登记为语义别名。1,020 个 Windows 原始资源映射目标中，
存在对应路径的组优先使用原始资源映射目标；其他组使用稳定的通用名称。
保留全部原有 KDE 图标名称和文件路径，不删除图标、不改变 `index.theme`
目录声明，也不改变图标主题 ID。

新增 `icons/windows-modern-aliases.json`，记录 canonical、别名路径和
Git blob SHA-1；新增 `scripts/verify-svg-aliases.py`。`--check` 检查
所有 canonical/alias 文件字节、映射哈希和未登记的重复组；`--sync`
仅从 canonical 同步别名文件并更新哈希，发现新增重复组或组关系变化时停止，
不自动重命名或删除资源。常规图标安装、NixOS 源码安装和完整包制作均执行
只读检查。完整 owner 包保留别名清单与只读检查器；独立图标组件包只包含实际主题资源，全部原有 SVG 文件与名称均保留。

资源所有权明确为：`icons/windows-modern` 管理可安装图标主题；
`platform/plasma/appearance/atlas` 管理 Plasma 桌面主题 atlas，165 个 SVG
由现有源映射与帧生成器维护；Windows 原始素材由 `core/resources/import`
管理，293 个资源映射覆盖 1,020 个语义输出目标，导入器使用内容哈希与硬链接
复用相同输出；`core/resources` 和 `modules/*` 保留各自唯一的共享/功能资源。
其余 16 个 SVG 没有发现跨目录的完全重复内容。

atlas 中 2 组重复文件属于既有 `core/materials/popup-frame.svg.in` 与
`core/materials/popup-frames.py` 的弹窗帧生成结果；另 1 组属于
`modules/taskbar/design/panel-frames.py` 的面板帧生成结果。它们不是独立编辑源。全仓库没有发现需要再迁移的
跨模块重复 SVG 实现。冻结架构清单第 4 项「SVG 资源统一管理」完成。

仅进行 Git 文件身份、源映射、资源生成器和安装/打包消费者静态审查；
未运行构建、自动化测试、CI、打包或实机验收。

### 公共视觉参数统一进展（2026-11-28）

基于 testing 提交 `bc7a7725`，复核快捷中心普通与分体磁贴的等价尺寸公式，
将按钮高度基值、UI 缩放、标题行数及高度、间距、圆角、主图标及标题字号归入
现有 `core/design/panel/trayMetrics.js`。面板、底栏与独立媒体卡片共用水平内容
边距基值；主面板滑块与公共 Slider 共用行高和图标基值。保留各消费者的
取整、最小值、原生 frameInset 扣除、字体度量和窄屏约束。磁贴实际高度
继续在未指定高度时才读取宽度，避免增加布局绑定依赖。

登录与锁屏共用 `core/design/lockMetrics.js` 的头像上限、时钟字号、
时钟垂直位置及凭据遮罩透明度；保留两个宿主的不同头像比例约束、
文本框高度、字体来源、账户切换布局及各自的原生认证流程。

Digital Clock 的日历/通知卡片共用圆角和边框宽度，日历导航按钮与公共 FlyoutButton 共用按钮尺寸和圆角，统一来源为 `core/design/clockMetrics.js`。颜色仍由 `Win11Palette.qml` 管理，几何参数不并入配色层。

开始菜单原 `theme.js` 同时保存颜色/透明度 token 与菜单几何。现将菜单行高及字体扩展、图标尺寸、行圆角、背景圆角/边框、内边距、文本/图标间距、弹出边界与锚点距离、右键菜单宽度/分隔线约束、视图菜单约束及电源菜单宽度约束集中到 `modules/startmenu/ui/code/startMenuMetrics.js`。ContextMenu、PowerOption、ShutdownMenu、StartMenuBackground 和 ViewModeMenu 使用该来源；`theme.js` 继续负责颜色和透明度。原数值、取整、字体度量、弹出定位和窗口约束保持不变。SearchBox 与 StartSearchField 语义不同，未强行合并。测试补充共享参数和边界断言，未运行。

Snap Layouts 的拖顶栏与标题栏预览共用布局表，但原先各自维护相同的 10px 图间距和 1px 描边。现将基础图间距、栏/标题栏尺寸基准、各自的单元格内间距与圆角、共同描边宽度及标题栏预览宽高比收敛到既有 `layouts.js`。保留两种预览不同的圆角和单元格间距、栏的自适应缩放、标题栏的固定间距与屏幕约束。测试补充参数基线断言，未运行。

Alt+Tab 卡片的关闭按钮和预览遮罩原先分别重复计算相同的 4×UI scale 圆角。现共用 `smallCornerRadius`，卡片大圆角保持独立。测试增加关闭按钮圆角与共享参数的一致性断言，未运行。

26H2 的 WinUI 通用资源确认 `ControlCornerRadius=4`、`OverlayCornerRadius=8` 和 `MenuFlyoutThemeMinHeight=32`。现由 `core/design/controlMetrics.js` 唯一维护，并通过 source-map 输出到 Start、Quick Settings、Login 和 LockScreen 包。开始菜单的行圆角/弹出面板圆角、锁屏电源菜单圆角、快捷设置的 ListRow、MoreSettingsLink、FooterButton、FluentSwitch，以及锁屏 StatusIconButton 均读取共享圆角来源；FluentPowerMenuItem 使用共享的 32px 最小行高。保持各控件的边距、尺寸、焦点边框和状态逻辑独立。测试补充跨包参数一致性断言，未运行。

Digital Clock 的通知/日历飞出卡片圆角与按钮圆角原先保存在 `clockMetrics.js`。现分别引用同一 OverlayCornerRadius 和 ControlCornerRadius，`controlMetrics.js` 同时映射到 Digital Clock 的 code 目录。卡片边框宽度与按钮尺寸仍由 clockMetrics 单独管理。 CalendarView 的月份标题按钮也读取 ControlCornerRadius，日历日期圆形标记与紧凑任务栏悬停面保持各自几何。

Clipboard 页签、Start 字母索引磁贴、系统位置快捷按钮和 SearchHome 应用磁贴也使用通用 4px 控件圆角，现改为读取同一参数。Clipboard 历史卡片 6px、SearchHome 非磁贴入口 5px 及圆形快捷搜索 chip 保留各自几何，不合并。AllAppsPage 分类标签、AlphabeticalAppsView 分组标题和 Start 视图切换按钮也接入 ControlCornerRadius；Kirigami 动态 smallSpacing 圆角保持独立。Quick Settings 的 NetworkPage/BluetoothPage 设备行和 MediaCard 传输按钮也使用该参数；DeviceRow 卡片及媒体封面保留独立圆角。Quick Settings 磁贴圆角的缩放基数也改为读取 ControlCornerRadius，拖放焦点框复用同一缩放函数；VolumeMixerSection 设备行接入共享圆角。

继续审查 Clipboard、Run、ShowDesktop 与其他渲染器：Clipboard 历史项圆角 6px、通知卡片圆角 8px 属于不同表面，不合并；RunDialog 保留独立窗口尺寸；ShowDesktop 的面板边距已由 `PanelMargins.qml` 单独维护。Aurorae 窗口装饰、Plasma 九宫格弹窗与 Kvantum 控件各有独立渲染坐标和资源生成器，数值相同不构成相同角色，本轮不跨渲染器强行合并。

所有修改
只收敛现有参数，不改变原值和缩放公式。`clockMetrics.js` 通过 source-map 生成一个包内 JS 资源，不增加第三方依赖，
不改变深浅色、尺寸、状态或动画算法。此轮未确认其他模块的全部视觉参数，
冻结清单第 5 项及 A14 仍为部分完成；原版数值证据归 A02/A08 等既有任务。
仅做完整变更差异及引用路径静态审查，未运行构建、测试、CI 或实机验收。

### 公共视觉参数统一完成复核（2026-11-28）

基于 testing 提交 `e113e4c5`，对 `core/` 与 19 个模块下的全部 QML/JS 视觉参数消费者进行全量复核，补齐剩余同语义参数的唯一维护来源：

1. **开始菜单与搜索**：`AllAppsPage` 分类标签、`AlphabeticalAppsView` 分组标题与 `LetterIndex` 字母磁贴的悬停/按压/选中颜色过渡统一接入 `ControlMetrics.microInteractionDuration`（90ms，保留 `Kirigami.Units.shortDuration > 0` 门控；弹层与分类展开容器动画仍保留 `shortDuration`）。`PinnedPage`、`AlphabeticalAppsView`、`AllAppsPage`、`SearchHome`、`SearchPage` 共用的 84px 网格单元高度（`PinnedListItemHeight`）、32/24px 网格与列表应用图标槽（`AllAppsIconSize_Large` / `AllAppsIconSize_Medium`）及 18px 内嵌滚动预留宽度收敛至 `modules/startmenu/ui/code/startMenuMetrics.js`；分类展开面板的 84px 顶部框体偏移、Recommended 的 28px 图标与 SearchHome 顶栏磁贴 100px 单元高度因语义角色不同保持独立。
2. **快捷中心、系统托盘与剪贴板**：`PageHeader` 详情动作按钮与 `ClipboardPage` 清空按钮接入 `TrayMetrics.detailActionButtonHeight`（30px），剪贴板列表卡片宽度直接读取共享 `FluentScrollBar` 轨道宽度；`Footer` 无原生边框内缩时的外层底角回退半径改为 `ControlMetrics.cardSurfaceRadius * uiScale`，与快捷设置主卡和媒体卡片保持同一表面语义；`ListRow` 默认外边距与 `VolumeMixerSection` 行外边距统一读取 `TrayMetrics.detailRowOuterInset`（8px），`ListRow`、`SectionHeader`、`VolumePage`、`VolumeMixerSection`、`BatteryPage` 的紧凑行内边距（10px）、间距（8px）与前导图标槽（20px），`InputDeviceSection`/`OutputDeviceSection` 的折叠箭头尺寸及旋转/展开时长，以及 `Slider` 的 WinUI 32px 槽高、18px 外手柄和 12/14/10px 内手柄状态尺寸统一归入 `core/design/panel/trayMetrics.js`。`MediaCard` 封面 4px 圆角保持独立。
3. **登录与锁屏**：`MainBlock` 错误提示、`NoPasswordUnlock` 登录按钮文字、`LockScreenUi` 账户切换名称与 `WinStyle.userSwitcherNamePixelSize` 统一读取 `LockMetrics.credentialFontSize`（14px）；两套宿主的无密码 Sign in 按钮宽度（144px）及默认/焦点描边宽度（1/2px）、文本框焦点底边指示条几何（2px 内缩/2px 高度/1px 圆角）、底栏 32px 状态按钮（16px 图标）及 16px 底栏外边距/8px 间距统一归入 `core/design/lockMetrics.js`。两宿主各自的视口缩放公式、输入框高度（30/42px）和电源菜单宿主宽度（150/160px）保持独立。
4. **数字时钟与通知中心**：`NotificationHistory` 勿扰按钮与 `CalendarView` 顶栏高度基线统一读取 `ClockMetrics.flyoutButtonExtent`（28px）；`ExpandedRepresentation` 日历折叠按钮与 `NotificationHistory` 分组展开/关闭按钮统一读取 `ClockMetrics.compactActionButtonExtent`（24px）。

所有改动均复用既有 `core/source-map.json` 生成路径，未新增跨包运行时依赖或额外生成副本，未跨 Aurorae、Plasma 九宫格 SVG、Kvantum 独立渲染器强行合并同数值参数；顺带修正 `scripts/materialize-modules.py` 父目录同级检查中 `relative` 字符串与 `expected`（`Path` 键）类型不一致导致的误判。结论：冻结架构清单第 5 项「公共视觉参数统一」完成。因新 clone/安装/打包及 26H2 原版参数真实性核验仍属既有实机验收与 A02/A08 范围，总账 A14 保持 `P`。仅执行源码、映射与完整差异静态审查，未运行构建、自动化测试、CI、打包或实机验收。

### 模块接口解耦完成复核（2026-11-28）

基于 testing 提交 `56fd0d8b`，对 `core/` 与 19 个功能模块的全部 182 个规范 QML 源码进行跨文件隐式 ID、父链假设与状态所有权静态排查，收敛剩余隐式接口：

1. **开始菜单与搜索**：`SearchPage` 新增显式 `appLookup`、`favoritesModel`、`appsModel` 输入，移除对 `rootItem`、`kicker`、`sortedAppsModel` 的跨文件访问；`PinnedPage` 新增 `applicationActivated` 与 `appContextMenuRequested` 信号并补齐 `favoritesList.activateRow`（仅在 `trigger` 返回成功时通知宿主关闭）；`AlphabeticalAppsView`、`AllAppsPage` 分类网格与 `MenuRepresentation` 首页最近项网格统一接入显式 `contextHandler`；`ListItemDelegate` 移除对 `root`、`kicker`、`sharedContextMenu` 的回退查找并改为发出 `activated` 信号；`main.qml` → `CompactRepresentation` → `MenuRepresentation` 显式传递 `anchorButton`、`launcherApplet`、`launcherRootModel` 与 `launcherFavorites`。
2. **任务栏（Icon Tasks）**：`main.qml` 显式暴露 `windowViewAvailable`、`mpris2Source`、`virtualDesktopInfo`、`activityInfo`、`busyIndicatorComponent`、两套 `ToolTipDelegate`、`scheduleGeometryPublish` 及 `startTaskDrag`/`stopTaskDrag`；`Task` 接收显式 `hostTaskList` 并通过 `tasksRoot` 访问宿主能力，不再直接解析 `effectWatcher`、`taskInitComponent`、`dragHelper`、`busyIndicator` 或假设 `parent.animationsRunning`；`ContextMenu`、`ToolTipDelegate`、`ToolTipInstance`、`ToolTipWindowMouseArea`、`PulseAudio`、`PlayerController`、`MouseHandler` 改为显式输入并消除 `pragma ComponentBehavior: Bound` 下的外层自由 ID 引用；`TaskProgressOverlay`、`TaskBadgeOverlay`、`GroupExpanderOverlay`、`PipeWireThumbnail` 补齐 `Bound` 与 `required` 属性，并通过 `Loader.setSource` 保留按需懒加载与可选模块隔离。
3. **系统托盘与快捷中心宿主**：`ExpandedRepresentation`、`HiddenItemsView`、`PlasmoidPopupsContainer`、`ExpanderArrow`、`CurrentItemHighLight`、`ItemLoader`、`AbstractItem`、`PlasmoidItem`、`BackgroundAppItem` 统一补齐 `pragma ComponentBehavior: Bound` 及显式 `trayRoot`、`trayState`、`popupDialog`、`preloadHost`、`popupContentItem`、`overflowGridView` 与系统组边距输入，消除对 `root`、`systemTrayState`、`dialog`、`expandedRepresentation`、`preloadedStorage` 及 `parent.GridView.view` 的隐式外层依赖。
4. **锁屏与登录**：`LockScreen` 向 `LockScreenUi` 显式传入 `lockScreenHost`，`MainBlock` 暴露 `clearPassword`/`pulseError` 方法取代跨两层连接外层 `root`，`MediaControls` 通过 `interactionStarted` 信号通知宿主停止淡出计时器；`Login` 密码框 Esc 直接恢复自身焦点，不再跨文件引用 `mainStack`。

所有真实 KDE 模型、服务后端与包边界保持唯一，未新增后台进程或兼容包装层，`core/source-map.json` 生成目标数量不变。结论：冻结架构清单第 6 项「模块接口解耦」完成；总账 V07 保持 `P`，待维护者完成构建与实机交互验收。仅执行源码、作用域引用与完整差异静态审查，未运行构建、自动化测试、CI、打包或实机验收。

### 全局功能生命周期分离完成复核（2026-11-28）

基于 testing 提交 `eefee7ac`，对 Corona 全局能力、面板级弹窗协调/模糊宿主及可选组件移除/重建/卸载回退路径完成解耦与收口：

1. **无系统托盘冷启动与跨插件安全单例**：`ShellAppearanceMonitor` 与 `ShellShortcutRouter` 标记为 `Q_DECL_HIDDEN`，完全移除 `shellshortcutrouter` 对 `systemtray.h` 的头文件依赖，改由 `Corona` 直接子对象名称查找（`findChild<QObject *>`）配合 `QMetaObject::invokeMethod` 槽调用跨独立 `.so` 插件共享同一会话实例，消除 `RTLD_LOCAL` 下 `staticMetaObject` 地址不等导致的重复注册风险。`System Tray`、`Icon Tasks`（`Backend`）与 `Desktop Context Menu`（`NativeDesktopMenu`）任一原生插件加载即可幂等启动 `ShellAppearanceMonitor` 与 `ShellShortcutRouter`；`Icon Tasks` 同步转发 `Kirigami.Theme` 调色板变化至同一 350ms 防抖同步器。冷启动无就绪托盘时，`ShellShortcutRouter` 通过 `KGlobalAccel::globalShortcut` 仅认领已存在的 `Win+R`/`Win+V` 迁移绑定并走原生 KRunner/Klipper 回退，不抢占新装无托盘环境的原生绑定，也不会重复注册全局动作。
2. **面板级稳定弹窗协调与 Split Blur 宿主**：新增 `platform/plasma/popup/panelpopuphost.{h,cpp}`（`PanelPopupHost`），由 `Corona` 级管理器自动为所有现有及新增 `Panel`/`CustomPanel` Containment 挂载隐藏内部动作 `windowsModernPanelPopups`，将 `PanelPopupController` 与 `PopupEffects` 的所有权从托盘实例上移至面板 Containment。`core/logic/panelCapabilities.js` 新增 `findPanelCapability` 优先解析同面板 `windowsModernPanelPopups`（保留旧 applet 列表回退），`Start` 与 `Digital Clock` 监听 `Plasmoid.containment` 的 `internalActionsChanged`/`appletsChanged` 事件驱动刷新，无需轮询；`System Tray` 自身也将 `prepareShellPopup`、`restoreShellPopupFocus`、`setNotificationPopupSlide`、`setSplitPopupBlur` 与 `popupBlurPreferencesChanged` 委托至同一面板 `PanelPopupHost`（独立预览无面板时回退本地宿主），保证有无托盘或次屏纯 QML 面板均具备一致的焦点组与分体圆角模糊能力。
3. **组件移除、Undo 恢复、跨面板迁移与卸载回退**：针对 Plasma 6 移除组件时的延迟销毁（`Applet::destroyed()` undo 期），`ShellShortcutRouter::target()` 与 `Icon Tasks` `Backend` 快捷键分发跳过 `destroyed()` 实例，Undo 恢复后无需重建即可自动恢复路由；面板销毁时 `PanelPopupHost` 主动收起同面板弹窗；`Start`、`Digital Clock`、`System Tray` 与 `Icon Tasks` 在 `destroyedChanged`/`containmentChanged` 时立即关闭已打开弹窗或分组浮层，且 `Start` 在 `destroyed` 期间禁用 `windowsModernSearch` 动作使同面板 `Search` 立即清空镜像状态。同时为 `windows-shortcuts.py` 补齐与 `run-release` 对称的 `clipboard-release` 并接入 `uninstall.sh systray`，避免单独卸载托盘组件时遗留空的 `Win+V` 绑定；顺带补齐 `systemtray` 与 `icontasks` `CMakeLists.txt` 中 `controlMetrics.js` 的 QRC 资源登记。

未新增任何常驻进程、后台服务或轮询定时器，`nix/test-runtime.nix` 构建配方保持原样，`core/source-map.json` 增加 22 个原生编译目录生成目标（共 645 个输出）。结论：冻结架构清单第 7 项「全局功能生命周期分离」完成；总账 V08 保持 `P`，待维护者完成编译与多屏/重建/会话实机验收。仅执行源码、映射、CMake QRC 清单与完整差异静态审查，未运行构建、自动化测试、CI、打包或实机验收。

### 配色与材质内部解耦完成复核（2026-11-28）

基于 testing 提交 `9d33a9b3`，完成配色算法、渲染绑定、桌面宿主发现与文件事务的职责分离，并明确非 Kvantum 场景的支持边界：

1. **算法、渲染与刷新回执职责拆分**：新增 `core/palette/accent-algorithms.py` 独立承载 48 组预设色阶、饱和自定义 CIELAB / 近灰精确有理数 HSL 分支、对比前景色、手动捕获报告比对，以及受界静态壁纸解码、`wallpaper-icc.py` 采样前固定点预变换、WIC 候选双线性重采样、加权 RGB 种子提取与自动色阶归一化（无 KDE、Kvantum 或事务依赖）；新增 `core/palette/accent-renderers.py` 独立承载 KDE `.colors` 角色渲染、Kvantum `.kvconfig`/`.svg` 行级强调色绑定生成与校验，以及内容寻址 `live-reload.json` 刷新回执发布；`core/palette/sync-accent.py` 收敛为轻量 CLI 协调器与兼容导出门面，完整保留原有函数名、内部测试符号及命令行参数。
2. **桌面宿主控制接口解耦（消除跨入口 `runpy` 字典调用）**：新增 `platform/plasma/appearance/appearance-host.py` 统一持有 KDE 配置读取、当前主题模式/渲染器判别、实时壁纸 D-Bus 桥接快照（含符号链接 `source_path` 与文件指纹校验）及调色板通知；`accent-control.py`、`window-frames.py`、`appearance-packages.py`、`sync-accent.py` 与 `accent-algorithms.py` 全部通过 `importlib` 显式加载相邻模块，彻底移除外观管线内部相互执行脚本的 `runpy.run_path` 调用，`window-frames.py` 不再加载 `accent-control.py` 或 `sync-accent.py`。
3. **非 Kvantum 场景支持边界规定与落实**：在共享全局主题（`org.kde.windowsmodern.dark`）及 `WindowsModernDark`/`WindowsModernLight` 配色下，若 Qt `widgetStyle` 非 Kvantum（如 Breeze/Fusion）或系统未安装用户级 `~/.config/Kvantum/Windows-modern` 目录，`accent-control.py` 与 `switch-mode.sh` 正常完成 KDE `.colors` 方案写入、`plasma-apply-colorscheme` 应用、在位角色核验与 `[WindowsModernAccent]` 状态持久化，不发送多余 Kvantum `StyleChanged` 广播；`window-frames.py` 与 `switch-mode.sh` 在 Aurorae `windows-modern-{dark,light}-aurorae` 激活时独立更新标题栏静态壁纸 tint 与 Plasma 弹窗/面板透明选择器；当用户实际启用 Kvantum 或存在本地 `~/.config/Kvantum/Windows-modern` 目录时，继续执行完整的模式/主题匹配检查、双模式 `.kvconfig`/`.svg` 原子写入、`live-reload.json` 回执发布，并在本地 Kvantum/Aurorae 目录不完整、被外部修改或含符号链接时严格拒绝写入并回滚。

Windows 取色/色阶算术、ICC 查表重放、`WALLPAPER_ANALYSIS_REVISION=11` 与 `MATERIAL_SAMPLE_REVISION=1` 缓存契约、`windows-modern-appearance.lock` 排他锁及 `core/transactions/theme-files.py` 原子替换/逆序回滚保持完全不变。`core/source-map.json` 新增 3 个源码相对链接映射（共 648 个输出：601 个生成文件、47 个源码链接），`appearance-packages.py`、`verify-owner-bundle.py`、`verify-integration-bundle.py` 与 `verify-all.sh` 同步纳入全部新增模块，并补充模块接口与非 Kvantum 边界单测断言。结论：冻结架构清单第 8 项「配色与材质内部解耦」完成，维护者确认的 **8/8 项架构改革任务全部完成**；总账 D20 保持 `P`，后续随 D17/M02 等功能还原推进并由维护者执行实机验收。仅执行源码、映射、模块导入图与完整差异静态审查，未运行构建、自动化测试、CI、打包或实机验收。

### 已具备的合理边界（保留）

| 层 | 源码依据与结论 |
| --- | --- |
| 组件与平台 | plasma/applets 下 7 个独立 applet，托盘/任务管理器/桌面菜单各有 CMake 目标；KWin scripts 与 switcher 独立。保持 Qt/KDE 的必要 ABI 依赖。分包不等于所有能力运行时独立 |
| 外观生成 | scripts/theme/appearance-packages.py 的 desktoptheme、aurorae、lookfeel、color_schemes、kvantum、materialize 与 palette.json/模板：已有单一深浅源码及输出边界，A13 保持 I |
| 真实后端 | FlyoutRouter.qml、components/、lib/、SystemTrayState.qml；NetworkPage/PlasmaNM、BluetoothPage/BluezQt、volume/VolumeModels.qml；Start/Kicker、Search/Milou、Icon Tasks/TasksModel、clock 原生通知模型。保留真实模型和动作，不重写后端 |
| 原版素材 | scripts/native_assets_input.py、native_assets_index.py、native_pe_resources.py、native_pri_resources.py、两个导入器与 native-assets-map.json：输入、解析、验证及角色映射已有分层，不复制导入器 |
| 窗口与应用 | Konsole captionsnapbridge.cpp、chromeshadow.cpp，KWin Snap Layouts 使用短时受校验请求；nix/konsole-chrome.nix、dolphin-chrome.nix 版本门控和隔离应用。保留原生窗口管理、会话与文件操作 |
| 安装与回滚 | install-nixos.sh、scripts/nixos-test-state.py、nix/test-runtime.nix；常规安装使用 install-lib.sh/config-backup.sh；两者共用 appearance-packages.py。保持独立 ABI、备份与安装边界 |

### 已确认的耦合与处理方案

| 任务 | 直接源码证据 | 影响与处理 |
| --- | --- | --- |
| A14 公共源 | Plasma 283 个代码文件按 Git blob SHA 分组，18 组共 45 份完全相同；verify-all.sh L271–313 有 29 对比较（含 2 对 SVG）。Start CompactRepresentation、Search/Task View TaskbarButton、Icon Tasks Task.qml 原先分别写入 30px 画布逻辑，第八批统一到 core/design/taskbarGeometry.js | 图标画布复用现有生成/安装路径，保持四个独立包完整；继续统一其他同语义参数，不能仅凭相同数值合并不同角色 |
| V07 隐式依赖 | 第七批消除 AllAppsPage/SearchPage 对外层 root 的直接访问，通过 applicationActivated 信号和 searching 输入连接 MenuRepresentation；SystemTrayState 通过明确的展开输入和信号连接 tray main.qml。第八批将 LayoutMetrics.js 的 tasks/taskFrame 依赖改为宿主提供的实时几何与配置属性；TaskList、Task、GroupDialog、MouseHandler、AudioStream 使用显式输入，动态创建者传递相应对象 | 保留原有应用激活条件、搜索筛选可见性、托盘展开同步及任务栏几何公式；继续核对其他隐式依赖，不以文件行数认定问题 |
| V08 弹窗 | Start MenuRepresentation.qml、clock main/CompactRepresentation.qml 共用 panelCapabilities.js 查找同面板协调器，协调与 split blur 独立选择；协调器更换时关闭已映射 popup | PanelPopupController 持有面板弹窗注册与焦点计时器，PopupEffects 持有模糊设置观察和 KWin 效果接口；托盘仍为面板能力入口。tray/clock 互斥、Start 独立及外部焦点关闭规则保持，关闭回调中替换注册项不再破坏遍历；仍需明确稳定宿主及验证重建/缺失回退 |
| V08 全局事件和快捷键 | platform/plasma/appearance/shellappearancemonitor.cpp 将既有 WallpaperAccentSource、配置/文件观察及防抖执行集中到 Corona；platform/plasma/shortcuts/shellshortcutrouter.cpp 持有 Win+R/V QAction 并通过 QPointer 跟踪就绪表示 | 已分离单个 tray 的对象生命周期与重复执行，保留原 D-Bus 路径、动作 ID、350ms 防抖及退出码 75 的三次重试。当前会话移除 tray 后仍有监听和原生回退路径，但未加载托盘二进制的冷启动未解决；多屏、注销、卸载及事务退出待验收 |
| V08 可选组件 | Start 根对象持有打开及状态动作，Search 监听同面板候选的 internalActionsChanged、destroyedChanged 及打开动作的 enabledChanged，点击时同步重查，状态与打开动作来自同一就绪提供者；clock 独立查找协调与模糊能力 | 保留共用 Start 真实模型、编辑器与原动作 ID，无就绪 Start 时清空镜像状态并警告返回；需实机验证任意启动顺序、重建/移除、跨面板及新旧包，clock 的独立宿主仍未解决 |
| D20 外观管线 | sync-accent.py 仍负责色阶/解码、scheme/SVG 绑定及刷新回执，通用文件事务已提取至 core/transactions/theme-files.py，原四个函数名继续由同步入口提供；accent-control.py/window-frames.py 仍经 runpy 访问同步入口；switch-mode.sh 要求对应 Kvantum/KDE scheme 并统一调度 | 复用现有算法，但逐步明确计算、宿主控制、渲染输出与事务接口；保持缓存、原子性、锁和回滚。非 Kvantum 边界需要规定；当前完整主题安装的明确限制不等同于已发生的 bug |
| V04 静态覆盖 | verify-all.sh 有副本比较但也运行测试；static-check.yml 含格式检查、QML parser、部分 qmllint、图标审查和 Konsole 语义检查，不覆盖全部 native applet 类型检查 | 按改动核查实际消费者、资源和包边界，复用已有静态机制。未经授权不改动 CI。未执行工具的检查不能标为通过 |

18 个相同代码组及份数：滚动条 3、colorType 3、dateformat 3、popupGeometry 3、Search/Task View Glyph 2、SearchGlyph 2、TaskbarButton 2、默认头像 3、NativeGlyph 4、BatteryGlyph 3、batteryState 3、BatteryStatusIcon 2、FluentPowerMenuItem 2、NetworkStatusIcon 2、SignInProgress 2、StatusIconButton 2、lockMetrics 2、lockText 2。共 27 个额外位置，不代表全部重复逻辑或无用文件。保留锁屏、登录前及独立 applet 必需的部署副本；不跨包创建不安全链接，不增加强制运行时依赖。

### 批次与架构验收

1. A14 与 A01–A12 同步推进。先确认原版参数和角色，再统一真正共用的逻辑；每处修改明确编辑源、消费者和所有安装路径。生成产物必须仍然自包含。
2. V07 随各页面实际修改处理，接口可读、状态所有权明确；不为了零依赖或拆短文件而重构。
3. V08 随 Q15、D13、W09、Q09 处理。先确认既有协调接口、生命周期与回退，再决定是否调整宿主；避免重复注册、额外进程和轮询。
4. D20 随 D17/M01/M02 等实际功能工作收敛。不可改变已经验证的原版算术、事务和版本缓存；同一 renderer 文件的必要同步不能硬拆。
5. V04 记录受影响文件和相关静态核验，缺工具/版本匹配时据实记录；所有实机行为由维护者验收。

架构完成要求是职责明确、单一所有权、必要依赖显式、可选模块边界可验证、修改不产生无关模块回归。并不要求完全零依赖。已有 KDE 后端、共享窗口协调、深浅生成和同一事务的同步均应保留。

## 实机验收登记

下列矩阵由维护者执行，属于独立验收门槛。记录版本/提交、原版参考和 KDE 版本、分辨率、逻辑缩放、深浅模式、语言、壁纸/强调色、透明度、输入方式、截图或观察结果。不使用不同放大倍数的截图直接比较物理像素。优先 150% 的目标设备，再覆盖 100/125/200%、窄屏和多显示器，保留其他实际受支持配置。

| 工作块 | 必须覆盖的场景 |
| --- | --- |
| 01–03 | 同一缩放下的坐标、文字、边距、可见图形、实际点击区域、控件各状态、滚动、RTL/IME、深浅切换 |
| 04 | 手动/自动强调色、已测 ICC/格式及未知输入、壁纸变更、模式切换、透明开关、已打开应用、窗口活动状态、事务竞争 |
| 05–07 | 任务/托盘状态、实际设备热插拔、Win+A/N/V/K、Start/Search、弹窗互斥和独立关系、通知与媒体、日历时区、键盘/鼠标/触控板 |
| 08 | Win+Tab、Alt+Tab、Snap、Win+R、OSD、各窗口生命周期、最大化/贴靠/多屏、动效及无障碍 |
| 09 | Win+L、凭据与错误、会话切换、可选系统登录/启动、恢复和安全解锁提示；使用现有安全测试流程 |
| 10 | Dolphin/终端真实导航和会话、标签、多窗口、各布局及最小窗口、撤销可选定制 |
| 11 | 安装、增量升级、备份回滚、卸载、ABI、不同版本、长期稳定性及性能；可选组件缺失/重建、主面板变化与全局事件/快捷键生命周期；记录实际测量 |

按任务编号追加真实结果：提交 / 环境 / 任务 ID / 状态 / 证据或缺口。当前没有本基线的 Pass 或 Fail 记录。失败时保留现象与复现条件，关联原编号，并重新打开对应源码任务。若实现更新影响已通过的场景，重置受影响的验收记录，不沿用旧通过结果。

## 文档职责与维护规则

- 本文件：唯一任务状态和进度总账；工作编号、统计、待解决差距与验收记录统一更新。每个开发批次关联任务 ID，记录修改、来源、静态审查结果及遗留项。只影响本账的整理工作不增加源码完成数量。
- [WINDOWS11_FIDELITY.md](WINDOWS11_FIDELITY.md)：视觉和功能目标、原版对比要求及历史研究。[PANEL_UI_CONTRACT.md](PANEL_UI_CONTRACT.md)：现有面板布局/交互合同；暂定参数不是原版确认值。[STYLE.md](STYLE.md)：组件实现与历史技术说明。旧研究步骤不代表当前任务状态。
- [NATIVE_COVERAGE.md](NATIVE_COVERAGE.md)、[NATIVE_ASSETS.md](NATIVE_ASSETS.md)、[原始布局/参数 JSON](windows11-26h2-ui-parameters.json)、[ICC 研究](windows11-26h2-icc-investigation.md)：原版证据、来源、适配差异和详细诊断；不得据旧章节推翻当前已记录的实现状态。
- [APP_WINDOW_CHROME.md](APP_WINDOW_CHROME.md)：应用窗口定制边界与运行方式。[CONTRIBUTING.md](CONTRIBUTING.md)、[AGENTS.md](../AGENTS.md)：开发、静态检查、分支及维护者验收规则。
- 发现文档冲突时核对当前源码及原版证据，在同一批修正总账与受影响的技术文档；不删除有价值的历史观测。任何拟增加或排除的目标功能都须明确记录并获维护者确认。

### 基线变更记录

- 2026-11-27：将原 12 项 Phase A、19 项动态配色记录纳入统一工作块，保留编号/状态（动态配色新增 D01–D19 编号）；其他工作块从已有技术和验收文档补充。未修改桌面运行时代码；总账加入现有开发文件打包排除清单，避免混入安装包。未将历史测试当作本基线实机通过结果。

- 2026-11-27 架构复核：检查重点源码、目录及同 SHA 文件，增加 A14/D20/V07/V08；根据 ActionPanel 与既有静态检查范围将 Q11/V04 调为 P，细化历史反馈的源码事实。仅改总账和开发指引；无运行时代码修改，未运行构建、自动化测试、CI 或实机检查。

- 2026-11-27 模块迁移首批：基于 745749c71a6d，建立 20 个公共编辑源、71 个模块专属源文件，对应 120 个原生镜像文件；原生文件 Git blob SHA 完全不变。覆盖五个纯 QML 包，拆出搜索及通知专属页面。新增源码物化入口，复用现有静态检查，打包排除仅开发使用的 core/modules 和生成器。所有功能完成度不变；未运行构建、测试、CI 或桌面验收。

- 2026-11-27 模块迁移第二批：基于 f0049a8b2c5b9，归类七个 applet、各功能模块、公共配色/材质、原始资源导入、平台适配和安装工具。公共头像及许可统一，两种任务栏入口共用一个布局正文；现有控件创建/配置、屏幕选择及原生 ID 保留。映射检查增加权限位、唯一输出及未映射源检查，写入使用单文件原子替换，NixOS 源码安装在桌面变更前执行一致性检查。源文件仍以原生镜像供旧工具消费；尚未实现源树无跟踪镜像、所有接口解耦、配色内部拆分或完整 SVG/资源所有权。功能完成度不变，未运行构建、自动化测试、CI 或实机验收。

- 2026-11-27 模块迁移第三批：基于 828baf15840f，删除 91 个受版本控制的原生部署副本，其唯一编辑源保留；其余 345 个映射输出暂保留跟踪。统一生成器增加 --prepare 与指定提交 ZIP 追加模式，现有 NixOS/常规安装、打包、QML 解析、图标覆盖、健康检查、原生编译入口、QML 测试入口接入生成流程。原生插件 ID、相对导入、真实功能保持不变；源码 checkout 直接调用底层工具前须先生成，旧输出有漂移时拒绝继续。未运行构建、测试、CI 或实机验收，安装包生成路径尚未实机验证。功能完成度不变。

- 2026-11-27 模块迁移第四批：基于 7ba4d6b0474b，取消 241 个额外部署文件的 Git 跟踪，累计 332/436 个生成输出（76.1%）；保留唯一编辑源。全部已映射 Plasma 原生源码均通过映射生成；补充独立 applet、锁屏、greeter 安装与开发入口的准备步骤，Store 元数据读写及 PLM 补丁更新指向规范源。保留 104 个其他原生镜像和现有静态工作流，未改动 UI/运行时功能。未执行构建、测试、CI 或实机验收；完整新 clone、安装包与独立底层工具调用仍需验证。

- 2026-11-27 模块迁移第五批：基于 a36ccf49a7d1，取消 50 个额外部署文件跟踪，累计 382/436（87.6%），保留 54 个镜像（7 个 Konsole 原生文件、4 个 Nix 表达式、43 个启动/恢复/配色/资源/打包工具与配置）。窗口装饰默认再生成写入规范源；应用配置、Plymouth 和 Dolphin 独立入口使用规范源，安装 ZIP 仍用原生布局；常规卸载使用明确的三个自有 KWin 脚本 ID，greeter 补丁恢复不要求生成整个工作树。主安装器先准备组件脚本，依赖安装与恢复入口保留；直接运行低层生成工具或组件脚本前须 --prepare。NixOS 主构建表达式保持原样，避免纯架构整理改变插件构建身份。未修改原版算法或 UI；未执行构建、测试、CI、打包或实机验收。待收敛启动、恢复和独立命令的兼容路径及模块间实际接口。

- 2026-11-27 模块迁移第六批：基于 51eceacce414，完成已盘点的 436 个部署位置的重复编辑源清理（382 个按需生成、43 个源码相对链接、11 个保留原生唯一源码），映射降为 425 个输出，未保留受 Git 跟踪的实体镜像实现。保留现有 Nix 构建身份与 Konsole 独立静态检查路径，删除相应 11 个重复模块/平台文件。源映射只允许明确声明的 scripts/ 相对链接，拒绝错误目标；完整 ZIP 排除源码链接并按归档提交恢复真实文件，现有归档验证拒绝脚本符号链接。该指标不等于项目架构或功能完成度。未运行构建、测试、CI、打包或实机验收；后续处理公共视觉规范、实际依赖接口及全局能力归属。

- 2026-11-27 模块迁移第七批：基于 7ed76dee5ab6，Plasma atlas 的 166 个原生文件整体迁入 platform/plasma/appearance/atlas，原路径只由源映射生成；更新默认再生成路径与健康检查提示，保留显式目录参数及旧部署布局。AllAppsPage/SearchPage 的宿主关闭动作改为信号，SearchPage 显式接收模式；托盘的展开状态改由宿主传值及接收信号，保留原有同步与激活条件。V07、A14 仍为 P；V08/D20 未改动。未运行构建、测试、CI、打包或实机验收；继续核对任务栏几何、全局能力归属和配色职责，未增加功能完成数。

- 2026-11-27 模块迁移第八批：基于 2809c1fcec2d，任务栏 LayoutMetrics.js 接收显式几何/配置输入，TaskList、Task、GroupDialog 共享宿主实时绑定，窗口组创建、拖放和音频状态不再依赖原有的隐式几何/宿主 ID；音频模型尚未加载时忽略音量滚轮操作。30 逻辑像素画布及 4 像素总内缩由 core/design/taskbarGeometry.js 统一供四个 applet 使用，保持各自资源独立，补充 Icon Tasks CMake 注册。未改动现有尺寸、任务模型、动画或已加载音频行为。A14/V07 保持 P，V08/D20 未改动，源码完成任务数不变。未运行构建、自动化测试、CI、打包或实机验收。

- 2026-11-27 模块迁移第九批：基于 d97590a192ad，新增 Corona 所有的外观监听器与快捷键路由器，将每个 tray 的配置/文件观察、350ms 防抖和同步执行收敛为单一会话控制器，保留原算法、事务锁、D-Bus 路径和退出码 75 重试上限；全局动作保留原组件名和 ID，路由到就绪主屏或次屏托盘，无就绪托盘时走原生 Klipper/KRunner 路径。用 QPointer 区分重建前后的 UI 表示。Start/clock 共享面板能力查询并在协调器替换时关闭旧弹窗；窗口组显式传递父模型索引，修正第八批创建期间依赖宿主尚未赋值的风险。映射增加 6 个输出。未解决不加载托盘二进制的冷启动、稳定弹窗/模糊宿主及 Search 生命周期，V08、V07、A14、D20 保持 P，功能完成任务数不变。未执行构建、自动化测试、CI、打包或实机验收；环境无 Qt/KF6 开发头文件和 QML 检查工具。

- 2026-11-27 模块迁移第十批：基于 f6b495b63de9，提取 platform/plasma/popup/panelpopupcontroller.{cpp,h} 和 platform/plasma/appearance/popupeffects.{cpp,h}，不依赖托盘模型。保留面板级焦点策略、180ms 外部失焦防抖、KWin 原生效果、模糊偏好通知和原 QML 接口。关闭时遍历 QPointer 快照并跳过已替换的注册项，避免同步 QML 回调使迭代器失效；不改变逻辑像素、圆角、模糊区域或动作身份。原生输出增加 4 个，仍由原 CMake 目标编译。V08/A14 保持 P，功能完成任务数不变；独立面板宿主、冷启动和多屏/重建验收尚未解决。仅做源码及映射静态审查，未执行构建、自动化测试、CI 或实机验收。

- 2026-11-27 模块迁移第十一批：基于 5838d900603f，Start 的两个原生 Search 动作迁至 PlasmoidItem 根对象，使用框架表示属性追踪实际弹窗；搜索入口监视候选的原生动作列表与就绪状态，不轮询，点击同步解析同一提供者的动作，保留原动作名称、真实搜索模型、锚点及交互。将 owned_file、atomic_write、restore_pending、write_pending 原样迁入 core/transactions/theme-files.py，经同步入口提供原命名接口；新增 1 个受源映射校验的相对链接，安装外观包复制实体文件，现有完整包校验和外观静态入口包含此依赖。保持既有锁、文件模式、竞争检查、回滚顺序、色阶、ICC 与材质算法。V08/D20/A14 仍 P，功能完成任务数不变；托盘无加载冷启动、独立弹窗宿主、渲染职责及实机生命周期仍待处理。未运行构建、自动化测试、CI、打包或实机验收。

- 2026-11-27 功能模块归类复核：基于 01ad5c1f，完整核对 19 个模块目录及 233 个模块源码、配置及资源文件，确认 source-map 已覆盖 230 个直接映射源和 3 个布局渲染输入，未发现未归属模块源或重复输出目标。明确 System Tray、Digital Clock、Start 三个共享宿主的功能所有权和跨模块接口；将 NotificationHistory 复用的两个 Calendar 控件列入既有公共控件归类范围。八项冻结清单第 1 项完成；V07/V08/A14 及第 2 项不因此结项。仅更新架构文档，未修改运行时代码，未运行构建、测试、CI、打包或实机验收。

- 2026-11-28 公共视觉参数统一批次：基于 73277b54dbc4，日历紧凑时钟悬停、搜索筛选与分类标题、托盘隐藏图标与快捷设置组、登录用户切换列表，以及快捷设置滑块的图标/详情操作按钮改为读取 `core/design/controlMetrics.js` 的 `ControlCornerRadius`。保留通知/媒体/剪贴板卡片、任务预览卡片及其他专用表面几何。共享指标源与现有 source-map 输出不变，未新增部署副本。仅做源码和提交 diff 静态审查，未运行构建、测试、CI、打包或实机验收；A14 仍为 P。

- 2026-11-28 任务栏预览控件参数收敛：基于 4b7c17e94953，任务栏窗口预览关闭按钮的交互背景改为读取公共 `ControlCornerRadius`，并将 `controlMetrics.js` 映射到 Icon Tasks 的唯一生成目录。保留预览卡片自身圆角和关闭按钮的红色悬停/按压状态。更新 A14 记录；未运行构建、测试、CI、打包或实机验收。

- 2026-11-28 WinUI 菜单行高统一：基于 08673f168c25，Start ContextMenu 与 ViewModeMenu 的 32px 最小行高改为读取 `ControlMetrics.menuItemMinimumHeight`，与锁屏/登录 `FluentPowerMenuItem` 共用 `MenuFlyoutThemeMinHeight`。补充两个菜单消费者的一致性断言，并更新 core 所有权说明。未改变菜单宽度、文本高度扩展、分隔线、内边距、键盘导航或弹出定位；未运行测试、构建、CI 或实机验收。

- 2026-11-28 登录按钮圆角归一：基于 24284e2ff305，Login 与 LockScreen 的无密码 Sign in 按钮将相同的 6px 圆角收敛到 `core/design/lockMetrics.js`，由 WinStyle 和 NoPasswordUnlock 分别消费。保留两个宿主不同的按钮高度、宽度、字体及状态反馈；补充共享参数断言。未运行构建、测试、CI、打包或实机验收。

- 2026-11-28 登录与锁屏电源菜单半径统一：基于 80acbf25612f，LockScreen 原生电源菜单从独立 6px 圆角改为读取 `LockMetrics.menuRadius`，与 Login 电源菜单共用 26H2 `OverlayCornerRadius=8`。依据 `CommonStyles.xbf` 中 `DefaultMenuFlyoutPresenterStyle` 对该资源的实际引用。菜单内容、尺寸、锚点和交互不变；未运行构建、测试、CI、打包或实机验收。

- 2026-11-28 A14 部署与资源审计：检查 testing 的 5,851 个跟踪文件及精确 SHA 重复组，未发现 icons/Plasma SVG atlas 之外的重复 QML、JS、Python 或 C++ 文件。壁纸包共 4 个文件，哈希无重复。静态核对 `materialize-modules.py`、普通安装、NixOS 安装、独立组件安装及完整 ZIP 生成入口，均有对应的源码准备/映射检查或归档物化步骤。发现 3 组 Plasma SVG atlas 文件跨 solid/translucent 目录字节相同，留在既有 SVG 资源统一工作块，本项不修改。未执行新 clone、安装、打包、构建或测试。

- 2026-11-28 Start/Search 卡片参数统一：基于 dc477f735d9e，SearchHome 快捷搜索容器、All Apps 分类卡片和分类展开面板共用 `ControlMetrics.cardSurfaceRadius`。该 8px 参数保留现有显示，不与数值相同但语义不同的 `OverlayCornerRadius` 混用。为三类消费者增加对象标识与 QML 一致性断言；source-map 已有的 Start package 输出覆盖 SearchHome 子树，无需新增映射或部署副本。未运行测试、构建、CI、打包或实机验收。

- 2026-11-28 Start 控件圆角统一：基于 628c51e70641，Start 列表项悬停背景、焦点边框及 AToolButton 从依赖 `Kirigami.Units.smallSpacing` 改为读取 `ControlMetrics.controlCornerRadius`，避免控件圆角随 KDE 间距设置漂移。保留列表高度、内边距、焦点状态和拖放指示线；增加 QML 断言覆盖三个圆角消费者。未运行测试、构建、CI、打包或实机验收。

- 2026-11-28 Alt+Tab 公共圆角接入：基于 82d9d50aac78，窗口切换器卡片半径改为 `ControlMetrics.cardSurfaceRadius`，关闭按钮与预览遮罩的小圆角改为 `ControlMetrics.controlCornerRadius`，继续乘以原有 `unit`，不改变现有 UI/DPI 缩放关系。将公共指标映射到 Alt+Tab 唯一包路径，并补充对应参数断言。未改变卡片尺寸、排布、焦点环宽度或缩略图行为；未运行测试、构建、CI、打包或实机验收。

- 2026-11-28 RunDialog 按钮圆角统一：基于 f67285c1101c，RunDialog 的标准 Run 操作按钮从独立 5px 圆角改为读取 WinUI `ControlCornerRadius`（4px）。该 Run 模块由现有 source-map 物化到 System Tray 包，复用已部署的 `controlMetrics.js`，无需新增生成副本。保留按钮尺寸、边框、悬停/按压状态及命令执行逻辑；增加 QML 参数断言。未运行测试、构建、CI、打包或实机验收。

- 2026-11-28 Quick Settings 媒体卡片圆角统一：基于 4aef4a00071e，MediaCard 外层卡片从独立 `8 * uiScale` 改为 `ControlMetrics.cardSurfaceRadius * uiScale`，与 Start/Search/Alt+Tab 卡片共用语义参数。保留 UI scale 乘数和内部传输按钮/封面 artwork 的独立圆角；增加 100% 与 125% UI scale 参数断言。无需新增 source-map 输出；未运行测试、构建、CI、打包或实机验收。

- 2026-11-28 Quick Settings 详情页按钮高度统一：基于 583e347427e9，将 Bluetooth 与 Network 详情页的 Connect/Disconnect/Cancel/Next 及密码显隐操作按钮统一读取 `TrayMetrics.detailActionButtonHeight`（30 logical px）。同步统一 Network 展开态中为按钮预留的同高布局槽；Bluetooth 分组标题高度、设备列表行高及其他非操作布局保持独立。新增 trayMetrics 参数断言；未运行测试、构建、CI、打包或实机验收。

- 2026-11-28 Quick Settings 详情页行布局参数统一：基于 28ec2fc59a4f，将 Wi-Fi、Bluetooth 与安全移除设备列表的 8px 行外边距收敛到 `detailRowOuterInset`；Wi-Fi/Bluetooth 行内 12px 内容边距与图标文本间距分别收敛到 `detailContentInset` 和 `detailRowSpacing`。保留 section header、ListView 行高、Network 展开动画和设备操作布局。扩展 trayMetrics 参数断言；未运行测试、构建、CI、打包或实机验收。

- 2026-11-28 Quick Settings 设备列表图标槽统一：基于 768335d5171b，将 Bluetooth、Network 与 Device Notifier 设备列表的 24px 前导图标槽收敛到 `detailRowIconExtent`。保留图标源、绘制边界、文字布局及各列表自身行高；扩展 trayMetrics 参数断言。未运行测试、构建、CI、打包或实机验收。

- 2026-11-28 Digital Clock 通知卡片语义拆分：基于 04090e995d40，NotificationHistory 内部消息卡片从复用外层 `ClockMetrics.flyoutCardRadius` 改为读取公共 `ControlMetrics.cardSurfaceRadius`。外层通知/日历飞出面板继续使用 overlay 半径；两者当前均为 8px，视觉数值不变，但语义来源分离。复用 Digital Clock 已有的 controlMetrics 生成输出，无新增部署副本。未运行测试、构建、CI、打包或实机验收。

- 2026-11-28 Search 列表控件圆角统一：基于 d88cb0977670，SearchHome 建议列表按钮、Top Apps 磁贴及 SearchPage 结果悬停背景统一读取 `ControlMetrics.controlCornerRadius`，消除建议项 5px 与其余列表控件的分叉，并移除对 KDE `smallSpacing` 的视觉依赖。保留 Top Apps 磁贴尺寸、建议行高度、搜索结果布局和交互；为 SearchHome 两类按钮增加参数断言。未运行测试、构建、CI、打包或实机验收。


- 2026-11-28 Login/LockScreen 公共几何参数收敛：基于 33842d43894e，将两处时钟的行距比例及电源菜单内边距移入 `core/design/lockMetrics.js`；登录与锁屏菜单宽度改为具名宿主参数，保留当前 150/160 逻辑像素，未在缺少 26H2 模板证据时强行统一数值。两个菜单继续共用现有 OverlayCornerRadius 和菜单项组件。移除 `WinStyle.powerMenuItemHeight=36` 未使用参数。更新布局参数断言与核心所有权说明；未运行构建、测试、CI、打包或实机验收，A14 仍为 P。

- 2026-11-28 公共交互参数与详情行圆角收敛：基于 8132062808a7，Start/Search 的悬停颜色、焦点/拖动透明度过渡统一读取 `ControlMetrics.microInteractionDuration`（保留现有 90ms，不宣称为原生 XAML 参数）。Quick Settings 的 Device Notifier 行卡片改用 `ControlMetrics.controlCornerRadius`，与 Wi-Fi/Bluetooth 详情行保持同一圆角语义，保留行高、内边距、展开状态和设备动作。新增设备行圆角参数断言；复用现有 source-map，无新增部署副本。未运行构建、测试、CI、打包或实机验收，A14 仍为 P。


- 2026-11-28 System Tray 溢出箭头圆角统一：基于 1943f0f55d15，隐藏图标溢出箭头的悬停/展开背景从独立 4px 改为读取 `ControlMetrics.controlCornerRadius`。与托盘普通图标悬停控件使用同一 WinUI 控件圆角；保留背景颜色、可见状态、点击行为和旋转动画。复用现有 source-map 输出，无新增部署副本。静态核对完成，未运行构建、测试、CI、打包或实机验收，A14 仍为 P。


- 2026-11-28 剪贴板与任务栏预览卡片参数收敛：基于 48d8469730a5，剪贴板历史可交互条目圆角改为读取 `ControlMetrics.controlCornerRadius`，与系统详情列表控件共用标准控件半径；任务栏窗口预览整卡悬停表面改为读取 `ControlMetrics.cardSurfaceRadius`，与其他卡片表面共用独立卡片半径。保留卡片尺寸、边框、选择状态、缩略图和悬停反馈；为剪贴板条目增加参数断言。两个宿主均已有 controlMetrics 生成路径，无新增部署副本。未运行构建、测试、CI、打包或实机验收，A14 仍为 P。


- 2026-11-28 Windows Taskbar Search 圆角参数归一：基于 a251f246463f，依据 Windows 11 26H2 `TaskbarResources.xbf` 的 `SearchBoxRoundCornerRadius=16`，新增 `ControlMetrics.searchBoxCornerRadius`，Search applet 的 SearchBox 改为读取共享参数并保留高度约束下的 `min(height / 2, token)` 行为。将 controlMetrics.js 加入 Search applet 唯一生成输出，并把原测试中的字面值断言改为共享参数断言。未触碰 shy-taskbar 的独立 30px 资源参数；未运行构建、测试、CI、打包或实机验收，A14 仍为 P。


- 2026-11-28 Start 电源菜单微交互参数收敛：基于 testing 基线 `a4952d69`，`PowerOption.qml` 的悬停/焦点透明度过渡由独立 80ms 改为读取 `core/design/controlMetrics.js` 的 `microInteractionDuration`（90ms），与 Start 列表、按钮及关闭菜单的同类短时反馈统一。仅调整同语义状态过渡，不改菜单行高、圆角、颜色、可见条件、键盘导航或动作；现有 source-map 已输出 `controlMetrics.js` 到 Start 包，无新增映射或部署副本。完成源码引用、路径与变更差异静态审查；未运行构建、测试、CI、打包或实机验收，第 5 项与 A14 仍为部分完成。


- 2026-11-28 Start 搜索框微交互参数收敛：`modules/search/startmenu/components/StartSearchField.qml` 的悬停背景与焦点边框动画统一读取 `ControlMetrics.microInteractionDuration`（90ms），并保留 `Kirigami.Units.shortDuration > 0` 的动画关闭门控。两种状态反馈与 Start 列表、按钮、电源菜单选项使用同一项目级微交互参数；未改搜索框高度、胶囊圆角、内边距、颜色、RTL、键盘输入或搜索行为。现有 source-map 已输出 `controlMetrics.js` 到 Start 包，无新增映射或部署副本。完成导入路径与变更差异静态审查；未运行构建、测试、CI、打包或实机验收，A14 仍为 P。


- 2026-11-28 公共视觉参数统一收口与复核：基于 testing 基线 `e113e4c5`，完成全仓 QML/JS 剩余同语义视觉参数收敛。Start/Search 的分类标签、字母分组标题及字母索引磁贴交互过渡统一读取 `ControlMetrics.microInteractionDuration`（保留动画关闭门控），网格单元高度（84px）、大/中应用图标槽（32/24px）与内嵌滚动条预留槽（18px）集中至 `startMenuMetrics.js`；Quick Settings/Clipboard 的 `PageHeader` 与清空按钮接入 `detailActionButtonHeight`，剪贴板卡片宽度直接绑定 `FluentScrollBar` 宽度，`Footer` 底角回退半径接入 `cardSurfaceRadius * uiScale`，`ListRow`/`SectionHeader`/`VolumePage`/`VolumeMixerSection`/`BatteryPage` 紧凑行参数、音量设备折叠区箭头/动画参数及 WinUI `Slider` 槽高/内外手柄状态尺寸归入 `trayMetrics.js`；Login/LockScreen 的凭据与列表 14px 字号、无密码登录按钮宽度与描边、焦点底边指示条、32px 底栏状态按钮与 16px 底栏边距归入 `lockMetrics.js`；Digital Clock/Notifications 的 28px/24px 飞出操作按钮尺寸归入 `clockMetrics.js`。同步补充静态测试断言并更新 `core/README.md`，同时修正 `scripts/materialize-modules.py` 父目录检查的 `Path`/字符串键比较缺陷。复用现有 `source-map.json`，无新增部署副本，保留全部独立视觉角色、宿主缩放公式与独立渲染器边界。冻结架构清单第 5 项「公共视觉参数统一」完成；A14 保持 P（新 clone/安装/打包及原版参数真实性待维护者验收），未运行构建、自动化测试、CI、打包或实机验收。

- 2026-11-28 模块接口解耦收口与复核：基于 testing 基线 `56fd0d8b`，完成全仓 182 个规范 QML 文件的跨组件隐式 ID 与父链耦合清理。Start/Search 的 `SearchPage`、`PinnedPage`、`AlphabeticalAppsView`、`AllAppsPage`、`ListItemDelegate`、`CompactRepresentation` 与 `MenuRepresentation` 全部改为显式属性、回调与信号通信；Icon Tasks 的 `Task`、`ContextMenu`、`ToolTipDelegate`、`ToolTipInstance`、`ToolTipWindowMouseArea`、`PulseAudio`、`PlayerController`、`MouseHandler` 及四个懒加载覆盖层（`TaskProgressOverlay`、`TaskBadgeOverlay`、`GroupExpanderOverlay`、`PipeWireThumbnail`）统一通过 `tasksRoot`/`hostDelegate`/`setSource` 接收显式输入并补齐 `Bound` 作用域约束；System Tray 的 `ExpandedRepresentation`、`HiddenItemsView`、`PlasmoidPopupsContainer`、`ExpanderArrow`、`CurrentItemHighLight`、`ItemLoader`、`AbstractItem`、`PlasmoidItem`、`BackgroundAppItem` 统一显式接收 `trayRoot`/`trayState`/`popupDialog`/`preloadHost`；LockScreen（`LockScreenUi`、`MainBlock`、`MediaControls`）与 Login（`Login.qml`）移除跨文件外层 ID 引用。补充 `PinnedPage` 独立作用域测试断言并更新 `modules/README.md`。保持真实 KDE 模型唯一且无新增生成副本；冻结架构清单第 6 项「模块接口解耦」完成，V07 保持 P（待实机验收），未运行构建、自动化测试、CI、打包或实机验收。

- 2026-11-28 全局功能生命周期分离收口与复核：基于 testing 基线 `eefee7ac`，消除全局外观监听、Win+R/V 路由、同面板弹窗协调及分体模糊对系统托盘二进制存活的耦合。`ShellAppearanceMonitor` 与 `ShellShortcutRouter` 改为 `Q_DECL_HIDDEN` 并通过 `QObject` 子对象名 + `QMetaObject` 槽跨插件调用，由 `System Tray`、`Icon Tasks`、`Desktop Context Menu` 任一已加载插件幂等初始化；冷启动无托盘时认领已迁移的 `Win+R`/`Win+V` 绑定走原生 KRunner/Klipper 回退，单独卸载托盘时新增 `clipboard-release` 与既有 `run-release` 同步归还原生绑定。新增 `PanelPopupHost` 将 `PanelPopupController` 与 `PopupEffects` 挂载到每个 `Panel`/`CustomPanel` Containment 的 `windowsModernPanelPopups` 内部动作，`Start`、`Digital Clock` 与 `System Tray` 共享面板级宿主并在组件移除（含 Plasma undo 期）、恢复或跨面板移动时自动收起弹窗、跳过 `destroyed()` 实例。补齐 `systemtray`/`icontasks` 的 `controlMetrics.js` CMake QRC 注册及面板能力/剪贴板释放测试断言，更新 `core`/`modules`/`platform` 文档。未新增常驻进程或轮询，Nix 构建配方不变；冻结架构清单第 7 项「全局功能生命周期分离」完成，V08 保持 P（待实机验收），未运行构建、自动化测试、CI、打包或实机验收。

- 2026-11-28 配色与材质内部解耦收口与复核：基于 testing 基线 `9d33a9b3`，新增 `core/palette/accent-algorithms.py`（纯色阶/对比色/批次比对/壁纸解码与加权取色算法）、`core/palette/accent-renderers.py`（KDE `.colors` 渲染、Kvantum 强调色绑定与 `live-reload.json` 刷新回执）及 `platform/plasma/appearance/appearance-host.py`（KDE 会话配置读取、模式/渲染器判别与实时壁纸 D-Bus 快照校验），`sync-accent.py` 保留原有 CLI 与兼容导出门面，`accent-control.py`、`window-frames.py`、`appearance-packages.py` 全部改为 `importlib` 显式模块加载，消除外观管线内部 `runpy` 字典调用。明确并落实非 Kvantum 边界：非 Kvantum `widgetStyle` 或缺失用户目录 `~/.config/Kvantum/Windows-modern` 时正常同步 KDE `.colors`、`[WindowsModernAccent]`、Plasma 调色板、Aurorae 窗口装饰 tint 与 Plasma 透明选择器，启用 Kvantum 或存在本地 Kvantum 资源时维持严格完整性与回滚保护。保留全部原版取色算术、ICC 重放、锁与缓存版本，同步更新 `source-map.json`（新增 3 个源码相对链接，共 648 个输出）、外观包脚本清单、归档校验器、测试断言与文档。冻结架构清单第 8 项「配色与材质内部解耦」完成（架构改革 8/8 全部收口），D20 保持 P（待功能演进与实机验收），未运行构建、自动化测试、CI、打包或实机验收。

- 2026-11-28 工作块 01（全局视觉规范、PRI/Photon 证据、RTL/DPI 与系统排版）推进与复核：基于 testing 基线 `38c39f1e`，将本地私有 `26H2/` 解包目录加入 `.gitignore` 与 `verify-owner-bundle.py` 开发排除清单，并为总账 11 个工作块补齐规范源码目录归属。只读复核 `26300.9974` 的 19 个原始布局来源与 1,481 个有效 XBF，证实 `StartMenuExperienceHost` + `StartDocked.dll` 原生 XAML 持有 Start 主外框、固定网格、全部应用与电源菜单，而 `MicrosoftWindows.Client.Photon` 的 `Windows.Shell.StartMenu` wsxpack 仅承载嵌入的 Recommended 推荐流；扩充并逐字节核验 `windows11-26h2-ui-parameters.json` 至 22 个 XBF 来源（补齐 `21h1_themeresources` 字号/控件/滚动条/菜单/动画时长、`StartDocked\TileStyles`、`TaskbarSearchPageThemeResources`、`Styles.Win11`、`JumpViewUI\RefreshedStyles` 与 `LockApp\StandardStyles`）。修复 `MediaControls` 硬编码 `"Segoe UI"` 字体及 `NoPasswordUnlock`/`SearchHome` 字体绑定；补齐 `TaskbarButton`、`TaskbarGlyph`、`AccountAvatar`、`MediaControls`、Start 头像与预览封面的非零整数 DPR `sourceSize` 守卫；补齐 Login 电源菜单、剪贴板动作菜单、Start/Search 列表/建议/折叠箭头/底栏位置栏/`AToolButton`/视图选择器、RTL 顶边任务栏 Search 锚点、锁屏用户切换、`MoreSettingsLink`、`NativeButtonContent` 与 Alt+Tab 的 RTL 镜像，以及多处 `Text.PlainText`/省略截断与 `RunDialog`/`MoreSettingsLink`/`SearchHome` 的系统字号扩展。A01–A04 保持 P（待下游消费者细节收口与实机验收），未运行构建、自动化测试、CI、打包或实机验收。

- 2026-11-28 工作块 02–06（原始图标/原版光标、基础控件/桌面右键菜单、动态配色/材质、任务栏/系统托盘、开始菜单/搜索）依次推进与提交（`03ad323`、`74c2db1`、`ef88d75`、`ef0cfdc`、`64eee79`）：完成 26H2 原版光标导入器（`A09` `P→I`）、桌面右键菜单完整动词顺序与双色强调图标/终端启动（`C01` `P→I`）、`uxtheme.dll`/`windowsudk.shellcommon.dll` 48 组 336 色阶逐字节复核与 `ConfigColors.qml` 颜色设置界面（`D01`/`D15` `P→I`、`M04` `U→P`）、任务栏启动器/搜索/任务视图/显示桌面入口及跳转列表 294px/捕获隐私指示器/预览高亮收口（`T06` `P→I`），以及 Start/Search `642×750` 与 `834×890` 原版 CP3 几何、8 列网格、搜索清除按钮、账户/电源菜单分离与 `OpenKeySpline`/`CloseKeySpline` 曲线对齐（`S01`/`S03`/`S05`/`S06` `P→I`）。仅做源码、26H2 只读解析与完整差异静态审查，未运行构建、自动化测试、CI、打包或实机验收。

- 2026-11-28 工作块 07（快捷中心、剪贴板、通知中心与日历 `Q01`–`Q15`）推进与复核：基于 testing 基线 `64eee79e`，按 26H2 `ActionCenter/Styling/Styles.Win11.xbf` 与 `styles.xbf`（`NotificationCenterFlyoutWidth = 360`、`NotificationCenterFlyoutMargin = 12,8,12,0`、`NotificationCenterFlyoutActualWidth = 312`、`GroupHeaderMinHeight = 32`、`AppLogoIconSize = 16`）将通知/日历飞出卡片默认宽度由 `320` 对齐为 `336px`（内层 `312px`），补齐通知分组头 `32px` 最小高度、`16px` 非整数缩放应用图标、内联回复框 `32px` 最小高度与勿扰横幅 RTL 对齐；补齐 `CalendarView` 月视图左右方向键与月份标题 RTL 镜像及 `CalendarGrid`/`CalendarZoomGrid` 减弱动画无闪烁守卫；补齐 `ActionPanel` 空屏守卫、`Tile`/`SplitTile` 键盘菜单键入口、`Page`/`DetailPage` `Alt+Left`（RTL `Alt+Right`）/ `Back` 返回快捷键、`Footer` RTL 继承、`NetworkPage` 非主动断开连接失败反馈（`Can't connect to this network`）、`BluetoothPage` 分组头截断与 RTL、`VolumeMixerSection` 单应用图标点击/键盘静音切换、`InputDeviceSection` 麦克风音量/静音滑块、`BatteryPage` 无电池台式机动态标题（`Power Mode`）与电量条 RTL、`MediaCard` 封面圆角遮罩与 DPR `sourceSize`、`ClipboardPage` 上下方向键/`Delete` 键与图片预览 DPR `sourceSize`、`EmojiPicker` 清除搜索按钮与网格键盘导航、`windows-shortcuts.py` 检测到 `org.gnome.NetworkDisplays` 时的条件 `Win+K` 绑定/备份恢复，以及 `Win+V` 关闭时的 `restoreShellPopupFocus()` 焦点组恢复。`Q01`/`Q02`/`Q04`–`Q07`/`Q09`/`Q11`/`Q13`–`Q15` 由 `P` 更新为 `I`（已实现 32/94 = 34.0%），`Q03`/`Q08`/`Q10`/`Q12` 因宿主边界与实机比例复核要求保持 `P`；未运行构建、自动化测试、CI、打包或实机验收。

- 2026-11-28 工作块 08–11（窗口管理/Snap Assist/Run、锁屏/登录/壁纸音效、Dolphin Explorer/应用一致性、静态与隔离编译覆盖）推进与提交（`867f003`、`72f9a37`、`1070542`）：完成 `SnapAssistPicker` 后续槽位填充、`RunDialog` 历史回溯与 `Cancel`（`W09` `P→I`）、锁屏休眠项与登录密码显隐/键盘切用户、26H2 壁纸与 18 项系统音效盘点、Dolphin `26.08.3` 标题栏置顶标签条与精简右键菜单补丁（`E04` `explorer-chrome.patch` + `compact-contextmenu.patch` + `nix/dolphin-chrome.nix`）、一键 `./26H2` 自动素材导入与 `install.sh auto --full` 通道，并通过 `nix/test-runtime.nix` 完成全部 C++/Qt6/KF6 原生插件及隔离 Konsole/Dolphin/Kvantum 构建验证。

- 2026-11-29 工作块 04（动态配色与 ICC `D02`/`D04`/`D06`–`D08`/`D11`/`D12`/`M02`）及 `S04` 全面收口与本地验证：基于维护者提供的 26300.9974 实机采集报告与本地 `26H2` 系统二进制（`uxtheme.dll`、`shell32.dll`、`icm32.dll`、`mscms.dll`、`SearchUx.{Core,UI}.dll`），在 `core/palette/accent-algorithms.py` 对齐 `uxtheme.dll` IEEE-754 `float64` CIELAB（`.rdata` `@0x18008a3e8` 权重对）与 `float32` HSL `cvttss2si` 截断分支及 `float32(150)/1000.0` 自动取色饱和度回退边界（实机 23/23 壁纸 `ComputeImageColorizationColor` ARGB 与 161/161 `UISettings` 色阶全部零差异匹配）；扩展壁纸静态容器至 `BMP`/`GIF`/`ICO`（多尺寸最大帧）/`JPEG`/`PNG`/`TIFF`/`WEBP` 并对齐 `TIFF`/`ICO` 直通 RGB 不透明转码（`WALLPAPER_ANALYSIS_REVISION = 12`）；在 `core/palette/wallpaper-icc.py` 独立还原 `icm32.dll` 前向 `RGB -> XYZ` CLUT 归一化（`mft2`、`mft1` 与 ICC v4 `mAB ` `A-CLUT-B`，实测 `357FDE14...` 与 `9A868B64...` 共 196,608 个网格项及全域 RGB8 重放零差异），对齐 `mntr`/`scnr`/`spac`/`prtr` 标签校验与 `A2B1 -> A2B0` 优先级并保持 `Lab ` PCS、`CMYK`、`link`、`D2B*` 显式失败关闭；核实 `SearchUx.{Core,UI}.dll` `WideAtStartupDelta = 440`（`334 + 440 = 774px` 外框 -> `758px` 内层）并记录 `S04`/`M02` 边界；修复 `scripts/capture-windows-26h2-suite.ps1` 合成 LUT 设备类与只读色阶输出。`D02`/`D04` 由 `P` 更新为 `I`，`D11` 由 `O` 更新为 `I`，`D08`/`D12` 由 `O` 更新为 `P`，全表 94 项任务首次实现未完成项与待盘点项双清零（`I = 36`、`P = 58`、`O = 0`、`U = 0`），通过本地 Python/QML 单元套件与 `nix/test-runtime.nix` `--full` 构建复核，交付维护者实机验收（`Pass = 0` 保持不变）。

- 2026-11-29 实机首轮反馈 7 项视觉、交互与 GPU 材质专项修复（`A04`/`A05`/`A06`/`A08`/`A12`/`C01`/`M01`/`M02`/`T04`/`T05`/`T06`/`S06`/`S07`/`E01`/`E02`/`V01`/`V04`）：基于维护者 `2560×1600@150%` 实机对比截图完成集中根因修复与全量验证：（1）修复系统托盘溢出弹窗空白（将 `HiddenItemsView` 中兄弟 `HoverHandler` 移入 `GridView` 使 Qt 6 `ScrollView` 正确绑定非零视口，并在 `overflowOpen` 时抑制 `"关闭弹窗"` 提示框遮挡），将溢出图标尺寸由 `24` 对齐为 `16`、独立托盘项命中胶囊对齐为 `32×40`、输入法单字标签光学字号收敛至 `10..13px` 并修正紧凑时钟绑定环与铃铛间距；（2）新增 `StartLogoIcon.qml` 矢量四窗格按压内缩、弹簧回弹与对角青色微光扫掠动画，并为 `Meta` 徽标键触发预留 `55ms` 按压前导帧；（3）为 Start 右键菜单补齐 Kicker 动作图标映射（`Tools.actionIconRole`）与最近文件图标渲染；（4）以 `DesktopMenuStyle`（`QProxyStyle`）+ `WA_TranslucentBackground` + `NoDropShadowWindowHint` + `8px` 圆角 KWin 背景模糊取代桌面右键菜单 `QMenu::setStyleSheet`，消除圆角外方角漏底、无图标子菜单截断/冗余左槽、冗余表层快捷键（`F5`/`Ctrl+Shift+D`）与粗三角箭头；（5）修复 Konsole `26.08` 缺失/隐藏右上角控件时 `windowsmodernchrome` 未挂载的回退问题，对齐 Windows Terminal `#202020`/`#0C0C0C` 一体化标签栏、`[ + | v ]` 分隔线与 `#333333` 细边框，禁用左侧蓝色语义提示竖条，支持从 `./26H2` 自动导入 `Cascadia Mono`/`Segoe UI` 并在 NixOS 默认启用可逆 `windows-modern-konsole` 路由；（6）全面启用默认 GPU Acrylic/Mica 透明模糊材质（启用桌面主题 `[ContrastEffect]`，下调弹窗/任务栏/分离卡片/Kvantum 菜单不透明度并为 Start/Search、托盘溢出弹窗与桌面右键菜单接入 `8px` 圆角 KWin 模糊，`install-lib.sh`/`install-nixos.sh` 默认开启 `blurEnabled`/`contrastEnabled`，保留 `transparency-off` 不透明回退）；同时修复无头 QML 测试暴露的 `MenuRepresentation` `Timer` 默认属性、`PinnedPage` 独立作用域配置、`Slider` 焦点释放与 `RunDialog` 隐藏态几何同步细节。通过 `verify-all.sh`、全部 Python 单测、`100%`/`150%` 全套 QML 测试、`test_contextmenu` C++ 单测、`icon-coverage.py`（0 未解析）与 `nix/test-runtime.nix` 全量编译构建，总账计数保持 `I = 36`、`P = 58`、`O = 0`、`U = 0`（`Pass = 0` 待维护者实机复验）。

- 2026-11-29 收尾打磨、全局体验审查与精细化修复（`A06`/`A08`/`A12`/`C01`/`M01`/`T03`/`T04`/`S03`/`E03`/`V01`/`V06`）：以 Windows 11 26H2 Build 26300.9974 开启显卡驱动后的系统材质与交互为唯一基准，结合会话运行日志完成全量同源根因收口：（1）**材质、圆角与边框统一**：移除 `MenuRepresentation.qml` 中 `dialogBlurSurface.visible: false` 以防止 16ms 后主动关闭 Start/Search KWin 背景模糊，并为 Start/Search、`Win+A` 快捷设置、托盘溢出弹窗与通知中心补齐首帧同步 `applySplitBlur()` + `0.5px` 内缩圆角 `QRegion`；裁除 `popup-frame.svg.in` 四角阴影矩形覆盖在圆角透明区内的 `8×8`/`4×4` 象限并对齐径向渐变停靠点，消除 Toast、左键预览与弹窗四角深色块；清除 Kvantum `Windows-modern.svg.in` 中 `menu-shadow-*` 与 `tooltip-shadow-*` 残留的 `2px` 直角 `${control_surface}` 底色并将 `[ToolTip] frame.expansion` 置 `0`，彻底消除 `QMenu`/`QToolTip` 直角漏边；在 `DesktopMenuLayout`/`NativeDesktopMenu` 构造与构建期递归预置 `WA_TranslucentBackground` + 8-bit Alpha `QSurfaceFormat`，消除桌面右键主/子菜单 Wayland 四角黑底；`Win+A` 磁贴在开启 Acrylic 时切换为 WinUI 半透明叠层，Start 多应用文件夹与字母索引升级为 `StartMenuBackground` 圆角阴影浮层；（2）**多应用文件夹行为对齐**：移除 `AllAppsPage.qml` 多应用分类文件夹左上角原版不存在的 `wmStartCategoryBack` 返回按钮及占位项，同步更新静态测试契约；（3）**缺失图标与光学比例补全**：修正 Start 右键菜单 `krunner`->`plasma-search-symbolic` 等角色名、支持 `QIcon` 动作对象并为无图标/未知 MIME 最近文件补齐 `application-octet-stream`/`document-open-symbolic` 回退；补齐任务栏右键菜单“显示面板配置/置顶/置底/防录屏”、字母索引 `clock-symbolic`/`preferences-desktop-locale` 与托盘隐藏区/亮度/通知/相机/打印/显示/键盘指示器的 Fluent 符号图标，并将托盘展开箭头收敛至 26H2 `12px`；（4）**任务管理器、资源管理器与终端稳定接管**：在 `Backend::resolveSystemMonitorService` 优先解析 `io.missioncenter.MissionCenter`，在 NixOS 运行时新增注入 `missioncenter-magpie` `PATH` 与 `/run/opengl-driver/lib` 的 `windows-modern-missioncenter` 包装器并规范化 `kvantummanager.desktop`/隐藏重复 `org.kde.plasma-systemmonitor.desktop`，解决任务管理器首开报错与二次打开回退旧版；在 `dolphin-chrome.nix` 内置编译 `dolphinui.rc`、暂存 `org.freedesktop.FileManager1.service` 并在 `app-appearance.py` 自动升级未修改的原版 KXMLGUI 文件；（5）**全局细节与性能清理**：修复 `snaplayouts` 窗口移动信号未解绑的闭包泄漏与日志刷屏、`CompactRepresentation` `panelHeight` 绑定环、`Page.qml` `WheelHandler` 目标类型、`configTimeZones` 空 `footer`、锁屏/登录 `Menu` `LayoutMirroring` 告警、`Task.qml` 拖拽空 MIME 告警、`icontasks` 双插件 ID 判断及 `folder-open-recent.svg` 重复渐变 ID。按维护者指令仅执行确定性物化与完整 Diff 静态审查，未主动运行构建、自动化测试或 CI；总账计数保持 `I = 36`、`P = 58`、`O = 0`、`U = 0`（`Pass = 0` 待维护者实机验收）。

- 2026-11-29 实机二轮验收反馈 8 项一比一精修与全量构建测试验证（`A05`/`A07`/`A08`/`C01`/`M01`/`T06`/`S03`/`S07`/`Q04`/`E01`/`E03`/`V04`）：基于维护者提交 `cfd406c` 后的 7 张 `150%` 实机截图逐像素分析并收口：（1）**桌面右键菜单内缩模糊块与圆角外横线**：在 `NativeDesktopMenu::eventFilter` 的 `PolishRequest`/`Polish` 阶段前置挂载 `DesktopMenuStyle`，阻止 Kvantum `Style::polish` 安装 `14` DIP（`21` 物理像素）内缩 `BlurHelper` 事件过滤器覆盖完整 `8px` 圆角模糊掩码；同时设置 `WA_NoSystemBackground`、透明 `QPalette::Window`/`Base` 并在 `PE_PanelMenu` 关闭抗锯齿清零 `option->rect.adjusted(-2,-2,2,2)`，消除 `150%` 分数缩放底边半像素残留横线；（2）**系统托盘 1:1 光学尺寸校准**：按 `150%` 实机墨迹框将展开箭头 `ExpanderArrow` 调整至 `0.9375 × iconSize`（`15px` -> `17×9` 物理像素）、输入法 CJK 标签 `StatusNotifierItem` 调整至 `18px`（`23×23` 物理像素）、面板可见态网络/音量/电池及紧凑时钟勿扰铃铛调整至 `18px`（保持 `TrayMetrics.coreIconSize = 16`）；（3）**通知与日历中心模糊持久化**：在 `PopupEffects` 新增 `m_trackedWindows` 窗口事件过滤器（`Show`/`Resize`/`Expose`/`PlatformSurface`/`Hide`）及 `0ms`/`32ms` 二次重申，防止 `libplasma` `DialogPrivate::updateTheme()` 清空 `NoBackground` 分体弹窗的 KWin `BlurBehind`；（4）**快捷设置切换防闪白与 Wi-Fi 预热**：弹窗隐藏时保留 `splitAcrylic` 状态并在 `Tile.qml`/`SplitTile.qml` 切换 `acrylic` 时抑制 `ColorAnimation`，消除托盘区与时间区来回切换时的亮灰插值闪白；在 `PlasmoidPopupsContainer` 常驻热 `sharedNetworkModel` 并于打开 `Win+A` 时预触发 `6s` 节流扫描，配合 `NetworkPage` `750ms`/`2200ms` 重试实现点开 Wi-Fi 即时出列表；（5）**Konsole 像素级 1:1 对齐 Windows Terminal**：在 `windowsmodernchrome.cpp` 对齐 `40` DIP 顶栏（`#343434`/`#262626` `1px` 外框 + `39px` `#2E2E2E` 顶栏、`7px` 顶距 + `32px` 标签高、`8px` 首标签左边距），将右上角控制按钮（`46×34` 顶对齐）直接挂载至 `m_tabs` 消除 Kvantum 色块与顶部缝隙，新增 `TabBarLeftStyle` 使标签文字紧随 `16×16` 图标左对齐、`NativeTabGlyphs` 使关闭按钮垂直居中于 `32px` 标签带、`ActiveTabFilletOverlay` 绘制 `#0C0C0C` 底部无缝桥接与 `4px` 外扩凹圆角及非激活标签分隔竖线，并实现最多 `240` DIP 动态等宽标签与 `[ + | ⌄ ]` 分体圆角；（6）**系统设置 3 个缺失图标**：在 `native-assets-map.json` 补齐 `KDE 密码库`（`kwalletmanager` -> `E8D7`）、`日夜周期`（`lighttable` -> `EC46`）、`输入法`（`fcitx`/`org.fcitx.fcitx5` -> `E765`）；（7）**Windows 徽标键原版动效与多应用文件夹焦点**：以渲染线程 `ScaleAnimator` 复现 `Taskbar.View.dll` `AnimatedVisuals::StartDark` 曲线（`1.0 -> 0.84 -> 1.032 -> 1.0`，快点连续排队与 `Qt.callLater` 零延迟开合），并补齐 `AllAppsPage` 分类文件夹打开后的即时焦点与 `Escape` 返回；（8）**图 7 窗口材质核实与 Dolphin 布局升级**：核实原版 26H2 资源管理器仅顶栏使用云母且失焦窗口一律回退中性纯色（按原版保持不变），并在 `app-appearance.py` 扩充 Dolphin 26.08 原版默认动作集合以自动升级旧版 `dolphinui.rc`。通过全部 Python 单测（207 项）、`100%`/`150%` 双缩放 10 套无头 QML 测试、26H2 素材提取校验与 `nix/test-runtime.nix` 全量隔离编译，总账计数保持 `I = 36`、`P = 58`、`O = 0`、`U = 0`（`Pass = 0` 待维护者实机验收）。

- 2026-11-29 实机三轮反馈暨正式版前 10 项全量收口（`A05`/`A07`/`A12`/`D15`/`D17`/`M01`/`T01`/`T03`/`T05`/`T06`/`S03`/`S07`/`Q04`/`L01`/`L03`/`E01`–`E04`/`V01`/`V04`/`V05`）：按维护者确认方案与 10 张 `150%` 实机截图完成集中收口与验证：（1）**默认保留原版文件夹（Dolphin）与终端（Konsole）布局**：`install-nixos.sh` 默认 `with_konsole=0`、`with_dolphin=0`，升级时自动恢复 `app-appearance.py restore` 并清理历史隔离启动器、`TerminalApplication`/`TerminalService` 与 `FileManager1` D-Bus 覆盖；同时从 `native-assets-map.json` 移除非 `-symbolic` `actions/utilities-terminal`，使 `Konsole` 在开始菜单与任务栏统一显示彩色 `>_` 图标；（2）**任务管理器去重与系统监视器图标/对比度修复**：移除第三方 `Mission Center`，统一保留原生 `org.kde.plasma-systemmonitor` 并接管 `Ctrl+Shift+Esc` 与任务栏右键“任务管理器”；将侧边栏 `speedometer` 对齐斜针仪表 `EC4A`、`office-chart-line` 对齐 `E9D9` 并为全部漏标 `current-color-scheme` 的主题 SVG 补齐样式节点，补齐 `ksysguardd`（`E950`）消除 `Legion Monitor` 问号图标；将深色模式 `highlight_text` 对齐为 `#FFFFFF`（保留实心强调按钮 `button_accent_text = contrast_ink`），消除 `系统设置`/`系统监视器`/`Discover` 选中行深底黑字低对比度；（3）**任务栏默认固定布局**：`panel-body.js` 默认固定顺序对齐为 **`徽标`、`搜索`（纯图标）、`文件`（Dolphin）、`应用商店`（Discover）、`终端`（Konsole）**；（4）**系统托盘间距校准**：在 `150%` 下将面板可见 Wi-Fi/音量/电池单槽最小宽度扩至 `systemCellLength + 4`（间距由 `10px` 舒展至 `16..18px`），按实际电量数字测量文本宽度并收紧尾距与时钟首距，使 `94%` 至时间间距由 `44px` 收敛至 `25..26px`（对齐 26H2 `26..27px`）；（5）**全量简体中文翻译收口**：修复右下角 `ShowDesktopController.qml` 异域翻译导致的英文 `"Show desktop"`，盘点全仓并补齐全部 77 条上下文与普通翻译键（共 `765` 条中文翻译，0 漏翻）；（6）**`Win+L` 锁屏 `150%` 比例放大**：将密码框扩至 `320×36` DIP（内嵌 `32×30` 提交按钮）、用户名 `28px DemiBold`、右下角网络/辅助功能/电源三键扩至 `40×40` DIP（`20px` 图标，`24px` 边距）；（7）**Windows 徽标键 1:1 动画修复**：移除无内容 `Item` 上失效的 `ScaleAnimator`，改由属性驱动 `Scale`（`1.0 -> 0.78 -> 1.075 -> 1.0`）+ 四窗格向心聚拢回弹 + 展开态蓝青渐变过渡，并为 `Meta` 键触发预留 `45ms` 前导按压帧；（8）**开始菜单多应用文件夹保色、`"账户"` 双层厚框提示修复与统一材质开关**：移除 `allAppsListView` 上的 `enabled: !allAppsPage.inCategory` 消除后方应用图标变黑白灰度问题，为文件夹/账户/电源浮层接入半透明材质，在 `popup-frame.svg.in` 补齐透明 `shadow-center` 节点彻底消除 `PlasmaComponents3.ToolTip` 回退绘制外层双套框（`"账户"` 厚边框根因），并在颜色设置页提供交互式“透明效果”材质总开关（联动 `switch-mode.sh --transparency on|off`）；（9）**快捷中心 Wi-Fi / 蓝牙防抽动与零卡顿**：统一 `Win+A` 主页与详情页卡片高度 `400 * uiScale`、去重 `applySplitBlur` 几何签名、改为同步切页并在 `PlasmoidPopupsContainer` 预热蓝牙与小程序代理模型，消除切页高度跳动与首开卡顿；（10）**开关机与会话启动动画对齐 26H2**：按 `segoen_slboot.ttf` 对齐单轮廓无级伸缩圆弧 `ProgressRing`（`72%` 高度）与圆角外廓四窗格 `#0078D4` 徽标（`38%` 高度）。通过全部静态校验、207 项 Python 单测、`100%`/`150%` 全套 10 组 QML 测试、26H2 原生素材导入与 `nix/test-runtime.nix` 全量编译构建，总账计数保持 `I = 36`、`P = 58`、`O = 0`、`U = 0`（`Pass = 0` 待维护者实机验收）。

- 2026-11-29 实机四轮反馈暨正式版定稿 7 项精修（`A05`/`A07`/`A08`/`A12`/`M01`/`T01`/`T05`/`T06`/`S03`/`S06`/`S07`/`Q04`/`Q13`/`E01`–`E04`/`V01`）：基于维护者提交 `8c77859` 后的 5 张实机截图与 Windows 11 实拍视频（`Recording_2026-11-29_123256.mp4`，265 帧逐帧分析）完成全量根因修复与构建测试验证：（1）**系统托盘下沉、左移与原版等大 `中`/`英` 字形**：为 `ExpanderArrow` 与电池 `BatteryGlyph` 增加 `+1` DIP 垂直下沉补偿，将系统状态组整体左移 `3` DIP（`150%` 下 `4.5px`，使 `中 -> Wi-Fi` 与 `94% -> 时钟` 对称对齐原版参考图），并从 `26H2/Windows/Fonts/SegoeIcons.ttf` 导入原版固定方框输入法字形 `U+E982`（`中`）与 `U+E983`（`英`）等 7 项角色（均为 `19×21`/`21×20` 物理像素等大视觉框），消除系统字体下 `中` 与 `英` 大小不一；（2）**开始菜单多应用文件夹与二级菜单不透明修复**：将 `theme.js` 与 `StartMenuBackground.qml` 恢复为 WinUI 不透明高程浮层色（`#2C2C2C` / `#F9F9F9`），消除窗口内无二次背景模糊时分类文件夹与电源/账户菜单透出底层文字图标的问题；（3）**任务栏搜索图标深色模式变黑修复**：修复 `searchMode=2` 纯图标模式下 `SearchBox` 因 `visible: false` 未挂载深色面板 `Kirigami.Theme` 而误选 `light-off.png` 的缺陷，改由可见根 `PlasmoidItem` 显式传递 `darkPanelTheme`；（4）**默认靠左任务栏、锁定保留默认终端/文件夹布局与 `1/2/3` 安装菜单**：从 `panel-body.js` 移除左侧弹性 `spacerLeft` 实现默认靠左布局（`徽标、搜索、文件、应用商店、终端`），在 `install-nixos.sh` 锁定保持默认 Konsole/Dolphin 原版布局不修改，并将交互菜单收敛为 `1. 备份清洁并安装`（已安装时自动还原原始快照后再清洁安装）、`2. 升级并安装`、`3. 执行清洁卸载`；（5）**Windows 徽标键 1:1 实拍视频动画**：为 `startmenu` 补齐 `Alt+F1` 快捷路由确保 `Meta` 键必触发激活，按实拍视频逐帧校准 `StartLogoIcon.qml` 深皇家蓝内缩按压（`1.0 -> 0.78`）与冰青高光弹簧回弹（`0.78 -> 1.065 -> 1.0`），并实现展开态物理 `Meta` 按下即时压缩、收起态 `95ms` 前导压缩 + 建窗后 `16ms` 无吞帧回弹；（6）**Toast 通知横幅与面板悬停提示精修**：可逆配置 `plasmanotifyrc`（`PopupPosition=BottomRight`、`ShowPopupTimeout=false`）并在 `ShellAppearanceMonitor` 进程内自动对齐 `NotificationWindow` `364` DIP 宽度、`12` DIP 边距、`8` DIP 间距、`RightEdge` 横向滑入与 `8px` 圆角 Acrylic 模糊，同时为面板 `ToolTipDialog` 启用 `floating` 间距与圆角模糊；（7）**`Win+A` Wi-Fi 预热零闪烁**：在 `PlasmoidPopupsContainer` 常驻预热 `NetworkPage` 与 `BluetoothPage` 实例（直接切换 `visible` 零销毁重建）并在隐藏时保持已连接网络默认展开态，彻底消除点开 Wi-Fi 时的空占位与行高/底色闪烁。通过全部静态校验、207 项 Python 单测、`100%`/`150%` 全套 10 组 QML 测试、26H2 素材导入校验与 `nix/test-runtime.nix` 全量编译构建，总账计数保持 `I = 36`、`P = 58`、`O = 0`、`U = 0`（`Pass = 0` 待维护者实机验收）。

- 2026-11-29 实机五轮反馈暨正式版打包交付 8 项收口（`A05`–`A08`/`A12`/`C01`/`D17`/`M01`/`T01`–`T06`/`S03`/`S06`/`S07`/`Q13`–`Q15`/`V01`）：基于维护者提交 `9dec817` 后的 7 张实机截图与 Windows 11 实拍视频复核，完成全部剩余视觉、材质、对比度与交互问题收口并构建独立正式版归档：（1）**开始菜单二级面板纯白回归、提示框叠压与四角阴影缺口修复**：在 `core/palette/colorType.js` 补齐 `popupSurface(dark)`（`#2C2C2C` / `#F9F9F9`）并全仓审计 `ColorType.*`/`Theme.*` 调用，消除 `theme.js` 未定义方法导致 `StartMenuBackground` 回退 `#FFFFFF` 纯白的异常；在 `MenuRepresentation.qml` 与 `SystemLocationsRow.qml` 为底栏按钮 `ToolTip` 增加二级菜单展开抑制守卫；在 `popup-frame.svg.in` 与 `popup-frames.py` 将 `shadow-top/bottom/left/right` 边厚统一扩展至 `@SR@`（外 `12px` 阴影 + 内 `@R@` 透明槽），消除 `KSvg::FrameSvg` 压缩圆角阴影产生的 `3×3` 透明缺口；（2）**选中态可读性与对比度（`D17`）**：在 `palette.json`、`WindowsModern.colors.in`、`Windows-modern.kvconfig.in`、`accent-renderers.py`、`appearance-packages.py` 与 `accent-control.py` 引入独立 `selection_background` 角色（绑定 `AccentDark1` 并执行深色 WCAG AA `>= 4.5:1` 亮度钳制，同时兼容历史 `.colors` 与 `accent-bindings.json` 迁移），消除深色模式浅天蓝选中条配纯白文字的低对比度（`~1.9:1 -> >= 4.5:1`）且保留控件与焦点环的原版 `AccentLight2`；（3）**“空文件”图标重做**：将 KDE `EmptyFile.desktop` 消费的 `icons/windows-modern/actions/none.svg` 及 `mimetypes/text-x-preview.svg`（含 `application-x-zerosize.svg` 等 21 个语义别名）重绘为带立体折角耳与折痕阴影的 Windows 11 空白纸张图标（与带横线的 `文本文件...` 清晰区分）；（4）**消除 Qt/Kvantum 右键菜单四角“定位框”伪影**：针对 Kvantum 在 `isTranslucent && menu_shadow_depth > 0` 下仅渲染 `menu-shadow` 外框 + `menu-normal` 中心矩形的路径，在 `Windows-modern.svg.in` 恢复 `menu-shadow-*`（`14px` = `6px` 阴影 + `1px` 圆角描边 + `7px` 圆角底面）与 `tooltip-shadow-*`（`12px` = `6px` 阴影 + `1px` 描边 + `5px` 底面），彻底消除四角悬浮弧框与直角内框；（5）**Windows 徽标键两套独立原版动画解耦**：重构 `StartLogoIcon.qml` 与 `CompactRepresentation.qml`，将弹性按压回弹缩放（`1.0 -> 0.78 -> 1.065 -> 1.0`）严格限定为仅鼠标点击触发（键盘 `Win` 键保持 `animScale === 1.0` 且零开合延迟），并新增深皇家蓝（`#034EA6`）绕四窗格顺时针 `360°` 旋转扫掠的加载光效（`triggerOrbit`，鼠标点击与键盘 `Win` 键均触发）；（6）**时间弹出日历滚轮与触控板翻页修复**：在 `CalendarView.qml` 识别 `PointerDevice.Mouse` 走 `angleDelta`（解决 Wayland 物理滚轮附带 `±15px` `pixelDelta` 导致需连滚 5 格且连滚锁死的问题），支持触控板反向滑动即时解锁并为月份导航栏补齐 `WheelHandler`；（7）**任务栏默认任务视图、统一尺寸间距、搜索变色、`Win+Tab` 防闪与应用点击动画**：在 `panel-body.js` 固定 **`徽标、搜索、任务视图、文件、应用商店、终端`**；在 `taskbarGeometry.js`、`LayoutMetrics.js`、`tasks.svg` 统一 `44×48` DIP 单元、`40×40` DIP 悬停框与 `24..24.5` DIP 光学图标尺寸；在 `TaskbarButton.qml` 实现搜索图标白 -> 彩 `120ms` 平滑过渡（收起且移开鼠标即恢复白色，避免原版残留彩色异常）与弹性回弹；在 `Task.qml` 补齐应用点击弹簧回弹与 `±1.5px` 沉降反馈；在 `metadata.desktop` 与 `panel-frames.py` 关闭 `AdaptiveTransparency`、将 `saturation` 对齐为 `0.55` 并将底栏不透明度调至 `0.88`，消除 `Win+Tab` 底栏先变透明再恢复材质的闪烁及底栏偏艳蓝问题；（8）**全量验证与独立正式版打包**：通过全部静态检查、207 项 Python 单测、`100%`/`150%` 全套 472×2 项 QML 测试、C++ 离屏像素矩阵校验、`nix/test-runtime.nix` 全量编译及正式版归档完整性校验（`verify-owner-bundle.py`），总账计数保持 `I = 36`、`P = 58`、`O = 0`、`U = 0`（`Pass = 0` 待维护者最终实机验收）。

- 2026-11-29 实机六轮反馈暨正式版终审 6 项原版对齐与重新打包（`A11`/`D17`/`M01`/`T01`/`T02`/`T05`/`T06`/`Q01`/`Q09`/`Q12`/`Q13`/`L02`/`L03`/`V01`）：基于维护者提交 `5270739` 后的 7 张实机截图与 `26H2` 原版资源逐项核验收口：（1）**登录输入密码后进入桌面的欢迎过渡动画（`L02`/`L03`）**：针对 KDE `ksplashqml`（`modules/boot/splash/Splash.qml`）在登录验证通过后运行的生命周期边界，将其由冷启动黑底四窗格开机徽标重构为原版 Windows 11 `LogonUI` 进入桌面的欢迎界面（锁屏壁纸 `FastBlur` 高斯虚化 + 暗化遮罩 + 居中圆形用户头像 `WinAvatar` + 账户名 + 旋转圆弧 `SignInProgress` + 本地化 `"欢迎"`/`"Welcome"`），无缝承接登录页 `SignInWelcome`；（2）**恢复 26H2 深色模式高一档亮度 `SystemAccentColorLight2` 与托盘胶囊对比度校准（`D17`/`Q01`/`Q12`）**：核实 `TaskbarThemeDark.xbf` 使用 `SystemAccentColorLight2`（`#4CC2FF`/壁纸 `AccentLight2` 配 `#000000` 暗色图标），在 `colorType.js` 新增 `shellAccentSource` 并将 `Win11Palette`、`Win+A`（`ExpandedRepresentation`/`ActionPanel`/`SplitTile`/`Tile`/`Slider`/`FluentSwitch` 等）、`Win+V`、Start 徽章及 `appearance-packages.py` 指示器控件（`ColorScheme-ButtonFocus`）统一切回 `DecorationFocus`（`AccentLight2`），同时保留 `[Colors:Selection] BackgroundNormal = AccentDark1` 确保 `系统设置` 等列表白字高对比度；将托盘组 `quickSettingsHighlight` 与单项胶囊对齐 `TaskbarThemeDark.xbf`（悬停/展开 `0.06`、按压 `10/255`、`0.03` 细描边）并将 `Win+A` `cardFill` 对齐 `#C81C1C1C`；（3）**`Win+V` 剪贴板与表情面板滚轮提速与小滑条交互优化（`Q09`/`A11`）**：为 `ClipboardPage` `history` 及 `EmojiPicker` `emojiGrid`/`localGrid` 补齐 `Kirigami.WheelHandler`（`verticalStepSize: 120`、`blockTargetWheel: true`），解决 Wayland 鼠标滚轮每格仅滚 `15px` 极慢的问题，并在 `FluentScrollBar.qml` 显式置 `interactive: true`、`z: 10` 确保小滑条拖拽灵敏无遮挡；（4）**任务栏等距节距与各按钮 26H2 专属原版动画对齐（`T01`/`T02`/`T06`）**：为 `TaskList.qml` 补齐 `2` DIP 间距使全部 8 个按钮跨组件节距统一为 `46` DIP（`150%` 下 `69px`）；校准 `StartLogoIcon.qml` 逐窗格局部深皇家蓝（`#00429C`）顺时针环绕光波；为 `Search` 纯图标模式补齐 `AnimatedVisuals.SearchDark_LargeGlass` 放大镜微倾回摆与 `IconPressedOpacity`；新增矢量双层视窗 `TaskViewIcon.qml` 实现 `AnimatedVisuals.TaskViewDark` 前后窗格反向对角视差滑动；在 `Task.qml` 新增平滑伸缩变色 `RunningIndicator`（`0 <-> 6 <-> 16` DIP，按压缩至 `10` DIP）、按压透明度衰减、仅最小化/还原触发纵向微沉降，并在 `IsStartup` 挂载时无缝续接固定应用点击回弹动画且隐藏非原版加载转圈；（5）**任务栏底栏材质与顶边 `1px` 分隔线校准（`M01`）**：保持 `AdaptiveTransparency=false`（`Win+Tab` 零闪烁），将 `panel-frames.py` 回调至原版亚克力透度（深色 `#1C1C1C` `0.78`、浅色 `#F3F3F3` `0.84`）、`saturation=0.85`，并将 `panel-background.svg` 顶边高光细线提升至 `0.20` 对齐 26H2 `TaskbarFrameBorderBrush`；（6）**通知中心 `KDED` 缺图标空白槽、系统名称与高度自适应精修（`Q12`/`Q13`）**：为 `icons/windows-modern/apps/` 补齐 `kded5.svg`/`kded6.svg`（映射至 Windows 11 彩色系统设置齿轮），在 `NotificationHistory.qml` 校验 `Kirigami.Icon.valid` 自动回退系统图标（绝不留出 `16×16` 空白坑位）、将 `KDED` 等内部守护进程名友好映射为 `"系统"`（`System`）、仅在文本截断时显示卡片展开箭头 `⌄`，并将非空通知区高度由 `420` 收敛至 `284` DIP 消除单条通知下方大面积黑底留白。通过全部静态校验、207 项 Python 单测、`100%`/`150%` 全套 QML 测试、`nix/test-runtime.nix` 全量编译并重新构建校验正式版安装包交付维护者验收。

- 2026-11-29 实机七轮反馈 1:1 通知中心/自研 Toast 横幅、26H2 铃铛逻辑、`Win+Tab` 防闪、徽标动效标定与 10 国官方多语言/进度条安装器收口（`A05`/`M01`/`T04`/`T06`/`Q11`/`Q12`/`Q13`/`V01`/`V04`/`V05`）：基于维护者提交 `d5615bd` 后的 7 张原版对比与实机截图完成全量 1:1 对齐：（1）**1:1 Windows 11 26H2 通知中心（`NotificationHistory.qml` + `NotificationActionMenu.qml` + `NotificationFluentIcon.qml`）**：使用原版 Fluent 图标（`···`、`×`、`⌄`/`⌃`、`🚫`、`⚙️`，零 KDE 主题图标回退）；静息态隐藏分组头 `×` 与卡片右上角按钮，悬停或键盘聚焦时平滑显现可交互 `···` 与 `×`；新增 `NotificationActionMenu.qml` 支持点击 `···` 或右键通知卡片弹出 WinUI 圆角菜单（含 `展开通知`/`折叠通知`、`关闭来自 %1 的所有通知`——真实写入 `NotificationManager.Settings` 应用/服务行为持久化关闭、`转到通知设置`）；复刻同应用多通知折叠时首张卡片左下角 `[+N 条通知]` 胶囊按钮展开与收起、`48×48` 左侧通知插图、横向拖拽滑动划掉通知及内容自适应紧贴高度（消除单条通知下方留白与原版 `请勿打扰已开启` 文案对齐）；（2）**1:1 自研桌面实时 Toast 横幅（`ToastManager.qml`，退役 stock KDE `org.kde.plasma.notifications` 弹窗）**：从 `WindowsTray::persistentApplet` 与 `PlasmoidRegistry` 退役原生 `org.kde.plasma.notifications`（彻底消除 KDE 大齿轮/大叉号与分割线弹窗），在 `Digital Clock` 主实例同步 `NotificationManager.Server.inhibited` 并承载 `364` DIP 宽、`8px` 圆角 Acrylic（`PopupEffects` 圆角模糊 + `RightEdge` 滑入）、右下角 `12` DIP 边距的 26H2 Toast 弹窗（含 `KDED -> 系统` 映射、悬停暂停倒计时、右键/`···` 菜单、内联回复、进度条与横滑关闭）；（3）**右下角通知铃铛严格对齐 `26H2 SystemTray.dll`（`@0x18012597e`）**：反汇编核实 `ShowNotificationIcon=0` 默认行为——无通知且未开勿扰时默认隐藏铃铛，存在通知时显示实心铃铛 `U+F2A5`（`notification-active-symbolic`，修复已读后误变空心铃铛的问题），勿扰开启时按通知有无切换空心/实心 `Zzz` 铃铛（`U+F285`/`U+F2A8`）；（4）**消除 `Win+Tab` 底栏先透明再变材质割裂感与徽标动效逐帧标定**：针对 KWin `BlurEffect` 在全屏特效（`Overview`/桌面切换）期间挂起模糊的合成器机制，将 `panel-frames.py` 底栏材质提升至高密度 Mica-Alt/Acrylic（`0.94`）彻底消除透底跳变；按 `media_1795926803664_d22cc19f.mp4` 265 帧像素实测收敛 `StartLogoIcon.qml` 缩放（`1.0 -> 0.84 -> 1.018 -> 1.0`）与顺时针蓝波混色（`#188CE0` `0.56`）；（5）**10 种主流系统语言微软官方译名与终端多语言进度条安装器**：新增并校验 `zh_CN`/`zh_TW`/`ja`/`ko`/`de`/`fr`/`es`/`ru`/`pt_BR`/`it` 共 10 套 `.mo` 翻译目录（`4,246` 条消息）、小组件 `metadata.json` 本地化名称与 `lockText.js` 10 语言回退；在 `install.sh` 与 `install-nixos.sh` 自动跟随终端语言展示 `1/2/3` 菜单与动态单行进度条，并将详细构建部署日志写入公共临时路径 `/tmp/windows-modern-install.log`。通过全部静态校验、207 项 Python 单测、`100%`/`150%` 全套 QML 测试、`nix/test-runtime.nix` 全量编译并重新打包正式版归档交付维护者验收；同时将已核验的 `bundled-store-artwork/`（`manifest.json` 及深浅色 Microsoft Store 图标）纳入版本库并在 `store-artwork.py` 优先读取本地缓存候选路径，消除清洁安装清空 `$STATE` 后联网请求 `commons.wikimedia.org` 触发 SSL 断连报错的问题。

- 2026-11-29 实机八轮反馈暨 `W02` KWin 合成器统一窗口圆角/描边/阴影、1:1 通知中心交互、圆角模糊锯齿根治与 GPU 底栏亚克力对齐（`A12`/`M01`/`Q13`/`W02`/`V04`）：基于维护者提交 `391e3c5` 后的 3 张 `150%` 实机截图及 Windows 11 26H2 Build 26300.9974 基准完成集中根因收口：（1）**完成 `W02` 窗口圆角与阴影（`P -> I`，`modules/windowmanager/roundedcorners/`）**：审查现有 Aurorae/KWin/Kvantum/材质/安装架构并分析 `matinlotfali/KDE-Rounded-Corners`（遵循 GPL-3.0-or-later 保留完整版权与来源声明），在 KWin 6.8 `OffscreenEffect` 合成器层实现 `kwin_effect_windowsmodern_corners`——不修改各应用源码、不使用强制整数 `setShape` 遮罩，统一普通窗口（SSD）、自绘窗口（CSD）与无边框窗口四角 SDF 抗锯齿圆角（普通/对话框/CSD/无边框 `8` DIP、工具窗口 `4` DIP，`KWin::snapToPixels` 适配 Wayland/XWayland、多显示器及 `100%/125%/150%/200%` DPI）、`1` DIP 描边（深色 `#3F3F3F`/`#2A2A2A`、浅色 `#E5E5E5`/`#D5D5D5` 及可选动态强调色，与 Aurorae `1px` 外框同位重合零重复描边）与活动/非活动高程阴影（`0.28`/`0.16`，重塑 SSD 方底角阴影、保留 CSD 原有外扩阴影、为无阴影无边框窗口补绘解析 SDF 圆角投影，零重复阴影）；同步 `KWin::Window::setBorderRadius` 使 `BlurEffect` 自动裁除四角直角模糊漏边；最大化、全屏（自动 `unredirect` 且 `blocksDirectScanout()==false` 保全全屏直通扫描与零额外显存占用）及原生贴边分屏/Snap Layouts 自动收平为 `0` DIP 并支持 `120ms` 状态过渡；严格排除任务栏、开始菜单、通知中心、快捷设置、右键菜单、提示框、OSD、锁屏与 Splash，零轮询、零空闲持续重绘、无新增后台服务；完整纳入 `core/source-map.json`、`nix/test-runtime.nix`、`nixos-test-state.py`（可逆暂存至 `~/.local/lib/qt-6/plugins/kwin/effects/plugins/`）、`verify-nixos-runtime.py`、`install-nixos.sh`、`install.sh`、`uninstall.sh` 与打包校验器，插件未加载或失效时自动安全回退至 Aurorae 顶部圆角与阴影；（2）**通知中心 1:1 交互修复（`Q13`）**：移除 `NotificationHistory.qml` 单条通知卡片悬停对分组头 `groupCloseBtn` 的联动触发并按触发位置区分菜单悬停态，彻底解决同时出现两个 `×` 关闭按钮的问题；将 `NotificationActionMenu` 根项设为 `visible: false`（消除其在 `ColumnLayout` 中额外占用 `8px` 间距挤压 `ListView` 视口）并补齐 `FluentScrollBar` `size < 0.995` 与 `+2` DIP 分数缩放余量，彻底消除单条通知右侧伪滚动条；将通知中心内右键/`···` 菜单重构为 `QQC2.Overlay.overlay` 场景内 `QQC2.Popup`（点击外部或 `Esc` 即时关闭，桌面 Toast 独立弹窗补齐 `requestActivate` 失焦即关，消除动态信号重复连接泄漏），并在点击“转到通知设置”/“通知设置”时自动收起 `clockDialog` 飞出面板使 `系统设置` 窗口及其右上角 `×` 按钮完全无遮挡可即时关闭；（3）**消除直角模糊漏出与圆角阴影锯齿（`A12`）**：关闭 Kvantum `popup_blurring=false`（同步固化于 `window-frames.py` 与 `install-lib.sh`，消除 Kvantum `BlurHelper` 未圆角矩形在 `8px` `QMenu` 四角外露出的亮蓝色直角模糊块），将 `menu-normal*`/`menu-shadow*`/`tooltip-*` 填充透度对齐 26H2 `AcrylicInAppFillColorDefaultBrush` `0.96` 并将阴影内弧向 `1px` 描边下微扩 `0.5px`；将 `popup-frame.svg.in` 全部 `mask-*` 内缩 `1px`（保留 `@R@×@R@` 透明定界框）并将 `PopupEffects`/`NativeDesktopMenu` 的 `toPolygon()` 圆角模糊掩码内缩由 `0.5` 升至 `1.0` DIP，彻底消除 `150%` 缩放下圆角描边外侧的离散像素锯齿；（4）**底栏 1:1 GPU 亚克力材质修复与校准（`M01`）**：定位并修复 `solid/widgets/panel-background.svg` 全部 9 个 `mask-*` 节点 `opacity:0.97`（`alpha=247<255` 导致 `KSvg::FrameSvg::alphaMask()` 返回空 `QRegion`、底栏完全丧失 KWin GPU `BlurEffect`/`ContrastEffect` 而直接透出后方清晰文字）的根因，统一恢复 `opacity:1`，并按 `26H2` `TaskbarFrame` `AcrylicInAppFillColorBaseBrush`（Luminosity + Tint + Kawase Blur + Noise）校准 `panel-frames.py`（深色 `#1C1C1C` `0.85`、浅色 `#F3F3F3` `0.86`）与 `[ContrastEffect]`（深色 `contrast=1.0, intensity=0.75, saturation=1.35`；浅色 `intensity=1.04, saturation=1.20`）。按指令**仅执行全量静态检查**（`materialize-modules.py --check` `625` 生成文件零漂移、`popup-frames.py --check`、`panel-frames.py --check`、`verify-svg-aliases.py --check`、`check-startmenu-keys.py`、`install-translations.py --check`、`icon-coverage.py`、Shell `bash -n`、Python `ast.parse`、JSON/XML/SVG 解析、`nix-instantiate --parse`、Qt `check-qml-syntax.sh` 及针对 KWin `6.8.3`/Qt `6.12.0`/KF6 `6.32.0` 的 `g++ -fsyntax-only -std=c++20 -Wall -Wextra -Werror` 零告警核验），未擅自运行构建、自动化测试或 CI；`W02` 由 `P` 更新为 `I`（总计 `I = 37`、`P = 57`、`O = 0`、`U = 0`，`I/N = 39.4%`；实机 `Pass = 0 / Pending` 保持不变），实机待验收事项包括：NixOS 26.11 + KWin 6.8.3 + NVIDIA Wayland 下运行 `./install.sh` 构建加载 `kwin_effect_windowsmodern_corners`、普通/CSD/无边框窗口四角圆角/描边/阴影视觉核对、最大化/全屏直通扫描/分屏动画过渡、`100%/125%/150%/200%` 多 DPI 与多显示器/XWayland 表现、通知中心单 `×` 悬停与“转到通知设置”关闭体验、`QMenu`/弹层圆角无锯齿无直角漏蓝，以及任务栏 GPU 亚克力材质观感与清洁卸载恢复验证。

- 2026-11-30 最终收尾 6 大支柱全量根因复核与实现（`A05`/`A12`/`M01`/`M02`/`M04`/`T06`/`S07`/`Q13`/`W02`/`V01`/`V02`/`V04`/`V06`）：先逐项审计提交 `82298a0`（跳过已达标的通知单 `×` 悬停、隐藏菜单间距、`FluentScrollBar` `0.995` 守卫、`panel-background.svg` `mask-*` `opacity:1` 与 `popup-frame.svg.in` `1px` 内缩），再以 Windows 11 26H2 Build 26300.9974（`21h1_themeresources.xbf`、`TaskbarResources.xbf`、`Taskbar.View.dll` 与 265 帧原版录屏）及 KWin `6.8.3` 二进制（确认独立 `ContrastEffect`/`DialogParentEffect` 已移除、`BlurEffect` 在链位 `20` 执行 `sdfRoundedBox` 裁剪）为基准完成全部剩余缺口收口：（1）**原生 GPU `Mica` / `AcrylicLuminosity` / `Smoke` 合成算法（`M01`/`M02`/`M04` `P -> I`）**：在 `kwin_effect_windowsmodern_corners`（链位 `75`）对已 Kawase 模糊的 `renderTarget` 执行 `GLFramebuffer::blitFromRenderTarget` 并实现 DirectComposition `LuminosityBlend`（`ClipColor(B + (targetLum - Lum(B)))`）+ `TintOpacity` + `0.02` 单色噪点颗粒 + 面纱代数预补偿，任务栏精确还原 `AcrylicBackgroundFillColorBaseBrush`（深色 `#202020` `0.50/0.96`、浅色 `#F3F3F3` `0.00/0.90`）与强调色任务栏（`AccentDark1`/`AccentLight3` `0.80/0.80`），并在 `Win+Tab` `Overview` 全屏变换期间自动绑定预模糊桌面壁纸纹理彻底消除底栏透底跳变；恢复 Kvantum `popup_blurring=true` 与 `.78` 亚克力透度（严禁以 `.96` 固定透明度冒充原生效果），飞出面板/菜单/Toast 按扫描带连通分量独立合成 `AcrylicInAppFillColorDefaultBrush`；按需解码并 3 遍模糊生成 `256×160`（`160 KB`）桌面壁纸纹理，在活动窗口 Aurorae 标题栏及半透明外框实时按屏幕 UV 采样渲染空间变化 `Mica`（保护客户端 `contentsRect` 与标题文字零污染）；对可见模态对话框的父窗口施加 `120ms` `#4D000000` `Smoke` 变暗遮罩；（2）**`W02` 与 `QMenu`/`QToolTip` 圆角阴影零接缝复核（`W02`/`A12`）**：将窗口着色器改为单位分解（`innerMask + borderBand + (1 - shapeMask) == 1`）与精确对齐 `window-frames.py` 的两段式 `auroraeShadowFalloff`（`0 -> 1.0, 0.45 -> 0.30, 1.0 -> 0.0`）及旋转无关导数 `dot(dPosY, dUvY) < 0`，消除 Aurorae 顶角二次抗锯齿凹口、底角阴影接缝及 `90°/270°` 竖屏误翻转；将 Kvantum `menu_shadow_depth=0`、`tooltip_shadow_depth=0`、`[Menu] frame.expansion=0` 与合成器无阴影 `QMenu`/`DesktopMenu`（`8` DIP）/`QToolTip`（`6` DIP）`setBorderRadius` + 解析 SDF `ThemeShadow` 联动，使 `BlurEffect` 在圆角边界精确裁剪模糊零漏蓝；（3）**通知中心与 3 卡实时 Toast 收口（`Q13`）**：新增 `PopupEffects::setPopupCardsBlur`（贯通 `PanelPopupHost` 与 `SystemTray`）使堆叠 `3` 张 Toast 时仍保持独立圆角 Acrylic 与透明间距，为 `toastDialog` 补齐 `floating: PopupGeometry.popupGap()`（`12` DIP），将 `toastActionMenu` 统一为场景内 `QQC2.Popup` 并在点击“转到通知设置”时同步隐藏 `toastDialog`、在 `calendar/ui/main.qml` `closeFlyout()` 调用 `dismissFromUser()` 归还面板焦点；（4）**Start 徽标动画零吞帧与高对比四窗格波峰（`A05`/`T06`/`S07`）**：在 `StartLogoIcon.qml` 改用单帧限幅 `FrameAnimation`（`dt <= 20ms`，静息零唤醒）并配合 `CompactRepresentation.qml` 收起态打开 `16ms` 首帧提交，复现 `AnimatedVisuals.StartDark`/`StartLight` 按压（`1.0 -> 0.80`）、弹簧回弹（`0.80 -> 1.042 -> 1.0`，Bezier `[0.085, 0.755, 0.259, 1.0]`）及顺时针依次扫过四窗格（`左上 -> 右上 -> 右下 -> 左下`）的深皇家蓝波谷（`#014A8E`/`#003B78`）+ 冰青高光波峰（`#C2F6FF`/`#9EEFFF`），统一鼠标点击与 `Meta` 键效果；（5）**参考 `catppuccin/nix` 的声明式部署接口（`V01`/`V02`）**：新增 `flake.nix`、`nix/options.nix`、`nix/packages.nix`、`nix/nixos-module.nix` 与 `nix/hm-module.nix`，提供 NixOS Module、Home Manager Module、Overlay 与独立包输出，复用唯一源码物化、外观生成器、C++/KWin6 插件配方与私有 `26H2` 导入器，支持动态/手动强调色、可写运行时目标、世代回滚及与 `install-nixos.sh` 快照的互斥共存；（6）**全局性能、资源释放与兼容性审查（`V04`/`V06`）**：补齐 `Splash.qml` `<= 960×600` `sourceSize`（`11/11` `Image` 全覆盖）、KWin `osd` 脚本 `windowRemoved` 信号解绑、4 处头像/封面 `GraphicsInfo.api !== GraphicsInfo.Software` 门控与 KWin 插件析构器显式 GL 资源释放。严格仅执行全量静态检查（`materialize-modules.py --check` `625` 生成文件零漂移、`popup-frames.py --check`、`panel-frames.py --check`、`verify-svg-aliases.py --check`、`icon-coverage.py`、`check-startmenu-keys.py`、`install-translations.py --check`、265 个 QML `check-qml-syntax.sh`、9 个 Nix 表达式 `nix-instantiate --parse`、Shell `bash -n`、Python `ast.parse` 及全部 8 个修改 C++20 单元 `g++ -fsyntax-only -std=c++20 -fPIC -Wall -Wextra -Werror` 零告警通过），未运行构建、自动化测试或 CI；`M01`/`M02`/`M04` 由 `P` 更新为 `I`（总计 `I = 40`、`P = 54`、`O = 0`、`U = 0`，`I/N = 42.6%`；实机 `Pass = 0 / Pending` 保持不变）。

- 2026-11-30 数字时钟加载失败与 NixOS 事务回滚修复（`Q13`/`V01`/`W02`）：定位并修复实机安装日志 `/tmp/windows-modern-install.log` 中的两处同批问题：（1）将 `modules/notifications/ui/NotificationActionMenu.qml` 内嵌于 `component MenuSurface` 内部的 `component MenuRow` 提升至根组件同级，彻底解决 Qt 6 `QQmlTypeCompiler` 拒绝嵌套内联组件（`Nested inline components are not supported`）导致 `org.kde.windowsmodern.digitalclock` -> `CompactRepresentation` -> `ToastManager` -> `NotificationActionMenu` 链式加载失败的问题，并在 `scripts/check-qml-syntax.sh` 接入 `qmlcachegen --only-bytecode` 全量字节码编译门禁以拦截此类语法外编译期错误；（2）在 `platform/nixos/tools/nixos-test-state.py` 的 `validate(..., allow_corners_parent=True)` 中放行 `kwin_effect_windowsmodern_corners.so` 在 `~/.local` 下的祖先目录记录（`absent_parents`），解决首次安装回滚与清洁卸载校验 `~/.local/lib/qt-6/plugins/kwin/...` 抛出 `ValueError` 的问题，同时在 `modules/windowmanager/roundedcorners/CMakeLists.txt` 补齐 `CMAKE_AUTOMOC_MACRO_NAMES` 消除 `plugin.cpp` AutoMoc 告警。通过 265 个 QML 字节码检查、全部 10 组 QML 测试套件、全部 Python 单测与现有备份清单校验。

- 2026-11-30 修复 NVIDIA Wayland 下全界面亚克力/云母纹理错位残影与偏蓝失真（`M01`/`M02`/`W02`/`A12`）：结合实机截图与 KWin `6.8.3` `libkwin.so` 反汇编（`GLFramebuffer::blitFromFramebuffer`、`OffscreenEffect::drawWindow`、`base.vert` 及 `colormanagement.glsl`）定位并彻底根治四项同源渲染缺陷：（1）**修复暂存 FBO Y 轴倒置与 NVIDIA 回收显存残影泄露**：确认 `base.vert` 直通 `texcoord0 = texcoord.st`（不乘 `TextureMatrix`）且 `blitFromFramebuffer` 将逻辑 `Rect(0, 0, dstW, dstH)` 写入 OpenGL 底起行区间 `[texH - dstH, texH]`（顶边 `V_gl = 1.0`、底边 `V_gl = (texH - dstH) / texH`）；此前传入 `[0, dstH / texH]` 在 `128px` 量化纹理大于当前弹窗时读取到了未写入的 NVIDIA 回收显存页（倒置残留先前的开始菜单图标与顶栏横条）。现改为精确映射 `[texH - pxTop, texH - pxBot] / texH`、在着色器内追加半纹素 `u_acrylicUvClamp` 边界钳制，并在首次分配 `m_backdropFbo` 时显式执行 `glClear(GL_COLOR_BUFFER_BIT)` 清零显存；（2）**修复 KWin 6.8 Wayland 线性尼特（nits）色彩空间截断**：将暂存纹理由 `GL_RGBA8` 升级为 `GL_RGBA16F`（兼容回退 `GL_RGBA8`），并在 `kAcrylicLuminosityFragmentShader` 按 `destinationNamedTransferFunction` + `destinationReferenceLuminance` 解码至 scRGB 线性光空间执行 Direct2D `D2D1_BLEND_MODE_LUMINOSITY`（`0.30/0.59/0.11`），彻底消除 `> 1.0 nit` 高光截断；（3）**移除不稳定面纱除法 `(1 - veilAlpha)` 改为凸组合合成**：消除除以 `1 - 0.78 = 0.22` 带来的 `4.55×` 蓝色色度暴涨（`#1B315E`），对齐实测 26H2 原版像素梯度（任务栏 `#1C1C1C` `0.65` + `0.35` `#202020` 预着色 -> `(25, 27, 30)..(26, 30, 40)`；菜单 `#2C2C2C` -> `(40, 41, 43)`；通知/快捷中心 `#202020` -> `(28, 28, 30)`）；（4）**窗口着色器直接采用 `position0` 帧局部坐标并将云母采样移至 `GL_TEXTURE4`**：避免 `OffscreenData::maybeRender` 覆盖 `GL_TEXTURE1`，仅在带装饰 SSD 标题栏带应用线性色彩空间对齐的壁纸云母，并移除 `roundedcorners/metadata.json` 冗余 `Id` 告警。通过 `nix/test-runtime.nix` 隔离编译链接及全套主题生成器一致性校验。

- 2026-11-30 修复 `kwin_wayland` 会话内旧版 C++ 合成器插件驻留缓存与局部重绘 `GL_SCISSOR_TEST` 裁切缺陷（`V01`/`M01`/`M04`/`W02`）：结合实机录屏（`2560×1600@150%`）与 `journalctl`/`libkwin.so`（`PluginEffectLoader::factory`、`GLFramebuffer::blitFromFramebuffer`）反汇编核查确认：（1）**根治 `kwin_wayland` 同路径 `QLibraryStore` 缓存导致升级/重装仍运行旧版 `.so` 的问题**：`kwin_wayland` 在整个登录会话内常驻，`KPluginFactory::loadFactory` 底层 `QLibraryStore` 以插件文件路径字符串为键永久缓存首次 `dlopen` 句柄与元数据（`unloadEffect` 仅析构 `Effect` 实例而不执行 `dlclose`，导致替换同名 `kwin_effect_windowsmodern_corners.so` 符号链接后仍复用旧版内存镜像）；现由 `nixos-test-state.py`、`install-nixos.sh`、`install-themes.sh`、`install-lib.sh` 与 `uninstall.sh` 统一按构建内容哈希暂存 `kwin_effect_windowsmodern_corners_<token16>.so`，先卸载并清理任意旧版 `kwin_effect_windowsmodern_corners*` 再热加载新版 ID，并在 `verify-nixos-runtime.py` 通过 `org.kde.KWin /Effects` `loadedEffects` 与 `isEffectSupported` 强制核验当前会话已挂载新版插件且零旧版残留；（2）**修复局部脏区重绘时 `GL_SCISSOR_TEST` 裁切 `m_backdropFbo` 拷贝**：`GLFramebuffer::blitFromFramebuffer` 调用 `glBlitFramebuffer` 前未关闭 `GL_SCISSOR_TEST`，当仅屏幕右侧通知中心或快捷中心发生局部重绘时，屏幕空间 `glScissor` 会将目标 `Rect(0, 0, dstW, dstH)` 裁空；现于 `blitFromRenderTarget` 前后显式保存并临时关闭 `GL_SCISSOR_TEST`；（3）**统一广色域色彩空间变换与 `dialogparent` 防叠加门控**：`drawAcrylicRect` 在采样 `renderTarget` 时将源与目标 `ColorDescription` 设为同一显示色彩空间避免二次 `colorimetryTransform` 偏色，并在 KWin 6.8 默认脚本化 `dialogparentEnabled=true` 时自动避让模态窗口二次变暗。通过全部 41 项 NixOS 单测、`materialize-modules.py --check` 及 `nix/test-runtime.nix` 完整编译验证。

- 2026-11-30 根治底栏材质发暗消失、桌面右键菜单局部重绘吞字、托盘溢出收起底边残条、搜索关闭切线及 QML 镜像属性报错（`M01`/`M02`/`C01`/`A12`/`S04`/`T04`/`Q04`/`Q05`/`Q09`）：对实机录屏（`屏幕录像_20261130_040053.webm` 48 帧像素剖面）与原版 Windows 11 26H2 底栏截图逐像素对比及 `libkwin.so.6.8.3`（`OffscreenData::paint`、`GLVertexBuffer::draw`）反汇编定位并修复五项实机问题：（1）**恢复 1:1 原版底栏与弹窗亚克力材质（`M01`/`M02`）**：修复此前在线性光空间执行 `D2D1_BLEND_MODE_LUMINOSITY` 导致高饱和蓝花瓣区域 R/G 通道被截断为负、底栏反比周围更暗（`(17, 20, 40)`）且被 `0.65` `#1C1C1C` SVG 面纱遮盖、颗粒噪点过重（`0.045`）及上方暗色窗口模糊渗入底栏的问题；改为与 Direct2D 一致的感知 sRGB `LuminosityBlend` + DWM scRGB 线性光混色 + `0.012` 细腻单色噪点，将 `panel-frames.py` 面纱调至深色 `0.45` / 浅色 `0.50`、默认 `BlurStrength=15`（`NoiseStrength=0`），并为无窗口伸入后方的常规桌面/最大化场景建立遵循 `FillMode` 比例的 `320×200`（`sigma ≈ 40` DIP）预模糊桌面壁纸纹理（浮动窗口伸入底栏后方时无缝切回实时 `renderTarget` 模糊），使深色底栏精确匹配原版 `(25, 26, 30) .. (24, 28, 52)` 丝滑过渡；（2）**根治桌面右键菜单移动悬停吞没非活动行与托盘溢出收起底边残条（`C01`/`T04`）**：`OffscreenData::paint` 反汇编证实 `drawWindow` 的 `deviceRegion` 已处于未旋转设备像素空间，此前误用全屏 `m_currentScreenPaint` 裁剪导致 `drawAcrylicRect` 在 `QMenu` 单行悬停局部重绘时以不透明亚克力覆盖未重绘菜单行，并在 `SlidingPopupsEffect` 裁剪托盘溢出弹层时越过 `deviceRegion` 向下画出 `16px` 残条；现严格改为 `viewport.transform().map(deviceRegion, renderTarget.transformedSize())`；（3）**消除搜索面板关闭淡出竖向未模糊切线与菜单首帧失模糊（`S04`/`A12`）**：移除 `PopupEffects` 与 `NativeDesktopMenu` 在 `QEvent::Hide` 时提前清空 `enableBlurBehind` 的竞态，为弹层/菜单注入 `KWin::WindowForceBlurRole` 并在 `Polish` 阶段预先提交圆角模糊且禁止对已映射 Wayland `QWindow` 调用 `setFormat`；（4）**清理 `plasmashell` 运行期 QML 告警（`Q04`/`Q05`/`Q09`）**：修正 `NetworkPage.qml` 与 `EmojiPicker.qml` 中 `TextField`（继承 `TextInput` 无 `mirrored` 属性）的 `LayoutMirroring.enabled` 绑定，并将 `PlasmoidPopupsContainer.qml`/`BluetoothPage.qml` 的 `DevicesProxyModel.sourceModel` 改为 `Component.onCompleted` 赋值消除绑定循环。通过全仓物化校验、`nix/test-runtime.nix` 全量 C++ 编译、265 个 QML 字节码校验与材质单测。

- 2026-11-30 实机收尾 7 项根因集中修复与全量静态复核（`M01`/`W02`/`W04`/`A07`/`A08`/`A11`/`A12`/`C01`/`T03`/`L01`/`Q12`/`Q13`/`Q14`/`V04`/`V05`）：基于本地最新 `testing` 工作树（`a27201a` 基础）、实机反馈录屏/截图与 Windows 11 26H2 Build 26300.9974 原版参数逐项定位根因并集中收口：（1）**任务栏中部与两侧材质一致性及 `Win+Tab` 切场零闪烁（`M01`/`W04`）**：定位此前 `0.45` `#1C1C1C` `panel-background.svg` 叠乘在 `0.70` 预着色之上形成 `83.5%` 有效遮盖（压平两侧暗部色阶与 `45%` 噪点颗粒，仅中部亮蓝花瓣透出），且 KWin 6.8 `OverviewEffect`（`QuickSceneEffect`）直接以 QML `WindowThumbnail` 渲染 Dock 表面跳过 `Effect::drawWindow` 导致 `0.45` SVG 在 `250ms` 进出过渡期闪现 `(11, 22, 82)` 原始透蓝；现将 `panel-frames.py` 对齐为 `0.72` 并在 `kAcrylicLuminosityFragmentShader` 新增 `u_acrylicBaseVeil` 对 OpenGL `SrcOver` 基底执行代数反混色补偿（常规桌面采样实时 `BlurEffect` 模糊 `renderTarget`、`screenTransformed` 过渡期无缝回退 `kTaskbarBlurRadius=20` 宽模糊壁纸基底），按 26H2 `TaskbarResources.xbf` 还原深色 `#202020` `0.74/0.90` + `0.018` 噪点与浅色 `#F3F3F3` `0.72/0.90` + `0.014` 噪点；（2）**任务栏右键菜单与无边框弹层矩形阴影/直角模糊漏边根治（`W02`/`A12`/`T03`）**：修复 `Windows-modern.kvconfig.in` 中 `shadowless_popup=false` 导致 `plasma-integration` 为 `PlasmaExtras.Menu`/`QMenu` 附加 `4px` Breeze 矩形 `KWindowShadow`（使 `needsFramelessAnalyticalShadow` 返回 `false` 并跳过 `kw->setBorderRadius(8.0)`，暴露 Kvantum 直角 `BlurHelper` 模糊区）的公共根因；现置 `shadowless_popup=true`，将合成器门控拆分为 `shouldManageFramelessPopup`（对全部无边框菜单/下拉/提示框无条件设置 `setBorderRadius`）与独立 `hasAnalyticalShadow`，并为内缩 `0.5` DIP 的亚克力卡片使用 `max(0, radius - 0.5)` 同心内圆角；（3）**图标缺失/风格偏差与系统托盘光学尺寸统一（`A07`/`A08`/`C01`）**：将桌面右键菜单“刷新”统一映射至 Segoe Fluent `U+E72C`（`actions/view-refresh-symbolic`，`16` DIP 槽内预留 `1px` 抗锯齿余量消除箭头缺口），为满铺双色 shell SVG 扩展 `-0.5 -0.5 17 17` 视口边距并在深色模式抬升至 `SystemAccentColorLight2` 亮度带；重绘 `actions/view-refresh.svg`（同步 17 个语义别名），并将系统设置“应用程序权限”（`settings-applications-permissions` -> `Icon=xorg`）对应的 `icons/windows-modern/apps/xorg.svg` 替换为 `48×48` Windows 11 Fluent 3D 彩色应用窗口+安全盾牌图标；统一托盘溢出箭头、输入法方框字形、网络/音量/电池及勿扰/通知铃铛光学槽位为 `16` DIP 且 `verticalCenterOffset = 0`，完整保留第三方应用品牌图标；（4）**`Win+L` 锁屏右下角网络、辅助功能与电源二级面板（`L01`）**：新增 `LockNetworkFlyout.qml`（实时 `PlasmaNM` 连接状态卡片 + 硬件 Wi-Fi 与飞行模式磁贴，严格遵守 `kscreenlocker` PAM 安全沙箱边界）与 `LockAccessibilityFlyout.qml`（屏幕键盘、高对比度主题、大号文本 `1.18×` WinUI 开关），实现与电源菜单三者互斥、底栏按钮展开高亮及 `Escape`/外部点击二级收起并恢复密码框焦点（补齐 10 语言 `lockText.js`）；（5）**通知中心双组 `···`/`×`、高优先级真实排序、设置跳转生命周期与工作区高度修复（`Q12`/`Q13`/`A11`）**：同时保留分组头与单条卡片各自的悬停 `···` 和 `×` 按钮，区分分组 `···` 菜单（关闭该应用通知、转到通知设置、设为高优先级/移除优先级并通过 `DelegateModel` 接入真实分组置顶排序与勿扰高优突破）与单卡 `···` 菜单（条件展开/折叠通知、关闭通知、转到通知设置）；单次调用 `KCMLauncher.openSystemSettings` 保住 Wayland `XDG_ACTIVATION_TOKEN` 并由 `closeFlyoutForExternalWindow()` 避免回抢面板焦点、固定 `toastDialog.flags` 不重建表面；校验 `leadingNotificationIcon.valid` / `toastLeadingIcon.valid` 消除无效 `image` 导致的 `48px` 左侧空白缩进；修复面板子组件 `Plasmoid.screenGeometry` 返回 `0×0` 触发 `720` DIP 回退（锁死 `278` DIP 高度）的根因，改读 `popupPanelWindow.screen` / `panelContainment.screenGeometry` 实现按真实内容与屏幕工作区动态伸缩；升级共享 `FluentScrollBar.qml`（`16px` 轨道、`2px` 外边距含 RTL 镜像、`2px -> 6px` 悬停展开与 `1400ms` 闲置自动淡出）；（6）**26H2 原版公历/农历/节气/节日日历收口（`Q14`）**：新增 `lunarCalendar.js`（1900–2100 农历、二十四节气、传统节日，`zh_CN`/`zh_TW` 自动启用），保留可点击回到今日的顶部日期+农历标题栏、折叠箭头、月/年/十年三级缩放与专注时段底栏，移除原版不存在的 `TimeZoneView`、`DayAgenda`、顶部秒表大时钟、`Wk` 周数列与事件圆点，并同步更新 10 语言翻译目录（`4,306` 条消息）。严格遵循指令**仅执行全量静态检查**（`materialize-modules.py --check` `628` 生成文件零漂移、`popup-frames.py --check`、`panel-frames.py --check`、`verify-svg-aliases.py --check`、`icon-coverage.py`、`check-startmenu-keys.py`、`install-translations.py --check`、`267` 个 QML + 新增 JS `check-qml-syntax.sh` 字节码校验、9 个 Nix 表达式 `nix-instantiate --parse`、Python `ast.parse`、JSON/XML/SVG 解析及修改 C++23 单元 `g++ -fsyntax-only -std=c++23 -fPIC -Wall -Wextra -Werror` 零告警核验），未运行构建、自动化测试或 CI，未推送或合并 `main`；总账计数保持 `I = 40`、`P = 54`、`O = 0`、`U = 0`（`I/N = 42.6%`，实机 `Pass = 0 / Pending` 待维护者实机对照验收）。
