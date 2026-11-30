# SVG Resource Ownership / SVG 资源归属

本文件记录项目中各类 SVG 与图形资源的唯一维护来源与生成边界。所有 Windows 11 主题图标统一由根目录 `26H2/` 原版资源经 `core/resources/import/` 提取校验生成，仓库内不再维护第三方替代 SVG 图标库或手工别名副本。

## 资源归属

| 资源类别 | 唯一所有者 | 管理与生成方式 |
| :--- | :--- | :--- |
| **全局图标主题元数据** | `icons/windows-modern/index.theme`、`icons/windows-modern-light/index.theme` | 声明深色/基础主题目录与浅色覆盖主题（`Inherits=windows-modern,hicolor`） |
| **Windows 11 26H2 图标与素材映射** | `core/resources/import/native-assets-map.json` + `import-windows-assets.py` / `import-shell-assets.py` | 从 `26H2/` 提取校验生成 `1,555` 个基础/深色图标 SVG、`17` 个浅色覆盖图标 SVG 与 `83` 个 Shell 素材，写入 `native-assets/` 并在安装时部署 |
| **Plasma 桌面主题 SVG 图集** | `platform/plasma/appearance/atlas/Windows-modern-dark/` | 保留必要的 53 个 Plasma KSVG 控件/背景图集，经 `core/source-map.json` 与 `appearance-packages.py` 物化深浅双模式输出（已清理全部 112 个遗留 `Win11OS-kde` `icons/*.svg`） |
| **弹窗与任务栏九宫格材质帧** | `core/materials/popup-frame.svg.in`、`core/materials/popup-frames.py`、`modules/taskbar/design/panel-frames.py`、`modules/taskbar/design/tasks-frames.py` | 自动生成深浅色 `normal` / `translucent` / `solid` 帧及 `tasks.svg` 状态胶囊，禁止手改生成输出 |
| **Kvantum 控件与菜单帧模板** | `platform/qt/kvantum/style/Windows-modern.svg.in` + `appearance-packages.py` | 单一几何模板结合 `palette.json` 与 `KVANTUM_SVG_PAINT` 生成深浅色 Kvantum SVG 与动态强调色绑定 |
| **Aurorae 窗口装饰帧** | `modules/windowmanager/decoration/decoration.svg` + `core/materials/window-frames.py` | 生成深浅色活动/非活动窗口标题栏及最大化帧 |

## 维护规则

1. **禁止引入第三方或手绘替代图标**：新增或调整图标映射时，必须在 `26H2/` 原版资源（`SegoeIcons.ttf`、`.mun`、`PRI`、`SystemApps`、`WindowsApps`）中核实真实视觉与状态语义，在 `core/resources/import/native-assets-map.json` 中登记并通过 `check-native-icon-import.py --check-light` 与 `icon-coverage.py` 校验。
2. **保留上游应用真实品牌**：不得将通用符号映射覆盖 Firefox、Chromium、VLC、NVIDIA、KWin、Wayland、Xorg 等第三方或系统组件品牌图标。
3. **九宫格与材质模板唯一化**：修改弹窗、任务栏或窗口装饰 SVG 时，只修改对应模板或生成器并执行 `--check` 静态核验，不手改派生目录。
