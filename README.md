# <img src="Screenshots/echobox/app-icon.png" alt="" width="40" height="40" align="left">&nbsp;回声盒 · EchoBox

[English](README.en.md) · [安装与首次打开](#安装与首次打开) · [快速开始](#快速开始) · [Codex 键位](#codex-键位参考) · [从源码构建](DOCUMENTATION.md)

**面向 macOS 的 AI Agent 语音控制工具**

回声盒将小米蓝牙遥控器 2 Pro 接入 Mac，支持向 Codex 等 AI Agent 语音下达指令，并通过遥控器切换会话、浏览回复和查看代码变更。

**[下载 DMG · Apple 芯片 Mac](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/EchoBox-1.0.0-preview.4-macos-arm64.dmg)**　·　[应用 ZIP](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/EchoBox-1.0.0-preview.4-macos-arm64.zip)　·　[对应源码](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/EchoBox-1.0.0-preview.4-source.zip)　·　[SHA-256](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/SHA256SUMS.txt)

**1.0.0 预览版 4 · Build 59**　适用于 macOS 14 及以上，支持 RC003 和 RC003-MS。应用提供简体中文和英文界面。

> 此预览版使用本地签名，未经 Apple 公证。macOS 可能阻止首次打开。请先核对下载来源和校验值，再按[图文教程](#安装与首次打开)操作。

## 语音输入与指令提交

回声盒将遥控器采集的音频传送至 Typeless 等语音输入工具，由语音工具将指令转写到当前输入框。语音输入与发送相互独立，核对文本后可通过预设按键提交指令。

![深色模式下的语音输入界面，展示 Typeless 的 Fn 触发设置和操作步骤](Screenshots/echobox/voice-zh-Hans.png)

## Codex 键位参考

以下为 Codex 的建议键位，可在「按键」中配置。

| 遥控器 | 分配的动作 | 用法 |
| --- | --- | --- |
| 主页键 | 打开 Codex | 启动 Codex 或切换至其窗口 |
| 菜单键 | 选择侧边聊天 | 上下键选择会话，确定键打开，返回键取消 |
| 单击确定键 | 回车 | 提交指令。若应用使用 ⌘ 回车发送，可改为对应快捷键 |
| 长按确定键 | 聚焦输入框 | 将光标移至当前会话的输入框 |
| 上下方向键 | 向上翻页、向下翻页 | 浏览回复及代码变更 |

「选择侧边聊天」支持 Codex 和 ChatGPT 的 Mac 客户端。使用时需展开侧边栏，并保持当前会话可见。Claude 和 Cursor 也支持单独设置启动键。

![回声盒按键页，点选遥控器上的确定键，为单击和长按分别分配回车和复制](Screenshots/echobox/buttons-zh-Hans.png)

*图中展示的是[确认与复制](examples/quick-copy.json)方案。上表的 Codex 方案将长按确定键设为「聚焦输入框」。*

每个按键可分别设置单击、双击和长按动作。通过组合动作，可将启动 Codex、等待窗口就绪和聚焦输入框合并为一次按键操作。常用指令可保存至「常用语」，[键位方案](#三套键位方案)可随前台应用自动切换。

## 全局导航

开启后，选框优先落在输入框上。关闭、最小化、缩放和全屏按钮不参与导航。

全局导航支持在当前窗口的侧边栏、正文和操作按钮之间移动。方向键控制蓝色选框，确定键执行所选操作。上下移动时优先选择同列控件，反向移动时优先返回上一位置。

<p align="center"><img src="Screenshots/echobox/navigation-zh-Hans.png" width="600" alt="全局导航按键图解，方向键移动，确定键点击，长按切换指针，音量键滚动"></p>

音量键控制选框所在区域的滚动，长按加速，松开后减速停止。对于无法框选的控件，可长按确定键切换至自由指针模式，按返回键恢复框选。退出全局导航后，按键恢复原有设置。

## 语音状态栏

![菜单栏传音效果对比，实时声波、环形计时、电量与秒数](Screenshots/echobox/menu-zh-Hans.png)

菜单栏提供三种显示方式。**实时声波**反映收音强度，**环形计时**以一圈表示 60 秒，**电量与秒数**在待机时显示遥控器电量，传音时显示已用秒数。黄色和红色提醒可分别设置触发时间。

## 语音回看与统计

「回声」支持按关键词或应用检索历史转写，便于查阅和复用指令。启用录音保存后，可回放对应的原始音频。

![按关键词找回口述内容，回听录音，查看一周的语音时长](Screenshots/echobox/echo-zh-Hans.png)

*图中使用演示数据。*

统计页提供每日及每周语音时长、按键热力图、手势次数和各键位方案的估算使用时长。

记录功能默认关闭，可限定记录范围，并选择保留 7 天、30 天、90 天或永久保存。本机 Agent 通过 MCP 访问历史记录需单独授权。语音输入可独立使用，无需开启记录或 MCP。音频处理方式取决于所选语音输入工具。

**[下载回声盒 DMG](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/EchoBox-1.0.0-preview.4-macos-arm64.dmg)** · [查看安装图解](#安装与首次打开)

## 安装与首次打开

从预览版 3 起，可在「设置 → 通用 → 软件更新」手动检查正式版和预览版。回声盒会下载 ZIP，核对校验值、签名和构建号，验证通过且有新版时可选择「安装并重启」。

### 1. 下载并核对文件

从[本项目的发布页](https://github.com/bsstxbel/EchoBox/releases/tag/v1.0.0-preview.4)下载 [DMG](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/EchoBox-1.0.0-preview.4-macos-arm64.dmg) 或 [ZIP](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/EchoBox-1.0.0-preview.4-macos-arm64.zip)，两者包含相同的完整应用。升级前请在回声盒的「设置」中导出备份，再退出旧版。

<details>
<summary>如何核对 SHA-256？</summary>

若文件保存在「下载」文件夹，在「终端」中运行以下命令。下载 ZIP 时将文件名末尾的 `.dmg` 换成 `.zip`。

```sh
shasum -a 256 "$HOME/Downloads/EchoBox-1.0.0-preview.4-macos-arm64.dmg"
```

将结果与 [SHA256SUMS.txt](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.4/SHA256SUMS.txt) 中同名文件的 64 位校验值逐位比对。此版本 DMG 的校验值为 `69d9ab283496c42e3668639ff2d9c624c970c479b38fa6bd96f9b9ef78c16d73`。**如果不一致，请勿打开。**

</details>

### 2. 拖入「应用程序」

双击 DMG，把左侧的「回声盒」拖到右侧的「应用程序」（Applications）。等待复制完成，在访达中推出 EchoBox 磁盘映像。如果下载的是 ZIP，解压后将 `回声盒.app` 拖到「应用程序」。

![回声盒安装窗口实拍，左侧是回声盒，右侧是 Applications 文件夹](Screenshots/install/drag-to-install.png)

### 3. 从「应用程序」打开回声盒

双击「回声盒」。如果应用正常打开，直接前往[快速开始](#快速开始)。

如果 macOS 提示**无法验证开发者**或**无法检查是否含有恶意软件**，先关闭提示。仅在确认下载来源可信、校验值一致并了解风险时，才按以下步骤继续。**若系统提示应用已损坏、会损害电脑或检测到恶意软件，请停止安装。**

1. 打开「系统设置」→「隐私与安全性」，向下滚动到「安全性」。
2. 找到回声盒对应的提示，点「仍要打开」。部分系统会先显示「打开」。
3. 核对应用名称，按系统提示确认并验证身份。无需关闭系统安全保护。

![首次打开示意图，依次进入系统设置、隐私与安全性、安全性，在回声盒旁选择仍要打开](Screenshots/install/first-open-zh-Hans.png)

图为操作示意，各版本界面可能不同。根据 [Apple 的说明](https://support.apple.com/zh-cn/guide/mac-help/mh40616/mac)，按钮通常只在尝试打开后约一小时内可用。若 DMG 无法挂载且系统没有显示安全警告，可另行下载并核对 ZIP。遇到其他安全提示，请参阅 [Apple 安全指南](https://support.apple.com/zh-cn/102445)。
## 快速开始

语音输入需要配合语音输入工具和双声道虚拟麦克风使用。按键映射与翻页功能无需音频驱动。

1. 在 macOS 的蓝牙设置中配对遥控器。打开回声盒的「连接」页，确认已连接。
2. 在「设置」中检查蓝牙、输入监控和辅助功能权限。部分系统会将辅助功能显示为「设备控制和数据访问」。
3. 在「连接」里选择双声道虚拟麦克风，例如另行安装的 BlackHole 2ch。在语音输入工具里选择同一个设备。
4. 在「语音」中选择输入工具并核对快捷键。选中测试框，按住语音键进行输入，松开后核对转写结果。
5. 在「按键」中启用「自定义按键」，参考 [Codex 键位](#codex-键位参考)分配动作。在「聚焦翻页」中选择 Codex，学习输入框和正文滚动区域，分别测试聚焦与翻页。

<details>
<summary>查看输入框和滚动区域设置示例（以备忘录为例）</summary>

![聚焦与翻页界面，分别设置备忘录打开后的焦点和需要滚动的区域](Screenshots/echobox/focus-zh-Hans.png)

</details>

## 三套键位方案

| 方案 | 在哪里用 | 按键效果 |
| --- | --- | --- |
| [确认与复制](examples/quick-copy.json) | 手动选择 | 轻按确定键回车，长按复制。 |
| [预览翻页](examples/reading.json) | 预览 | 上下键翻页，长按跳到文档顶部或底部。 |
| [网页标签](examples/browser-tabs.json) | Safari | 左右键切换标签页，菜单键查找页内文字。 |

下载所选方案的原始 JSON 文件。在「设置」中导出备份，然后在「方案」中选择「导入」并核对确认信息。每个文件包含一套方案，未指定的按键沿用基础映射。

启用自动切换后，后两套方案会跟随前台 App。已有的 App 关联会被保留。若方案没有自动生效，检查该 App 是否已关联其他方案，或当前方案是否已锁定。

<details>
<summary>展开查看键位文件校验方法</summary>

### 离线校验

在仓库根目录运行以下命令。需要 Python 3.9 或更高版本，只用标准库。

```sh
python3 tools/check_profiles.py examples/*.json
```

三份文件都会显示 `OK`，合计 9 个按键动作。检查单个文件时，将最后的参数换成文件路径。工具只读取指定文件，不联网、不导入设置，也不会执行按键动作。失败时会显示字段路径并返回非零退出码。

<details>
<summary>自己修改示例时可以使用哪些字段？</summary>

保留原有的 `format` 和整数 `version`。每个文件最多 2,000,000 字节，包含 1 至 100 套方案。复制方案时换一个新的 UUID，在 macOS 终端中可以用 `uuidgen` 生成。

| 字段 | 用法 |
| --- | --- |
| `id`、`name` | 带连字符的唯一 UUID 和 1 至 80 个可打印字符的名称。 |
| `applicationIDs` | 可选。填入最多 50 个 App 的包标识符，如 `com.apple.Preview`。留空可手动切换。同一文件内一个 App 只能关联一套方案。 |
| `bindings` | 每项包含 `button`、`trigger` 和 `configured.action`。同一按键的同一手势只能出现一次。 |
| `holdModes` | 留作 `{}` 沿用原设置，或为单个按键填 `"once"`，按住时只执行一次。 |

手势可填 `singleClick`、`doubleClick` 或 `longPress`。支持的按键和基础动作见[校验工具](tools/check_profiles.py)开头的列表。工具只检查上述示例格式，含自定义快捷键、组合动作、设备信息的完整导出文件和 `.echobox` 备份请用应用处理。

运行工具自身的测试可用 `python3 -m unittest discover -s tools`。

</details>

</details>

应用截图使用演示设备、应用列表和键位。安装图取自实际 DMG 窗口，系统设置图为示意。分享问题时请勿附上个人备份、录音、转写、日志或授权信息。
## 源码和许可

[构建、测试与本机签名](DOCUMENTATION.md) · [版本说明](https://github.com/bsstxbel/EchoBox/releases/tag/v1.0.0-preview.4) · [版权与来源](COPYRIGHT.md) · [第三方声明](THIRD_PARTY_NOTICES.md)

本仓库包含当前预览版的全部应用源码、资源、测试与打包脚本。代码采用 [GPL-3.0-only](LICENSE.md) 许可。示例和校验工具可以独立使用。
