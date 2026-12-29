<img src="Screenshots/echobox/app-icon.png" alt="" align="right" width="88">

# 回声盒 · EchoBox

[English](README.en.md) · [安装与首次打开](#安装与首次打开) · [快速开始](#快速开始) · [Codex 键位](#codex-键位参考) · [从源码构建](DOCUMENTATION.md)

**用小米蓝牙遥控器 2 Pro，给 Mac 上的 AI Agent 下语音指令。**

按住语音键说出要做的事，松开后看一眼输入框里的文字，按确定发送。Codex 回答得太长，就用方向键往下翻。想接着改，按住语音键继续说。

**[下载 DMG · Apple 芯片 Mac](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-macos-arm64.dmg)**　·　[应用 ZIP](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-macos-arm64.zip)　·　[对应源码](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-source.zip)　·　[SHA-256](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/SHA256SUMS.txt)

**1.0.0 预览版 3 · Build 56**　适用于 macOS 14 及以上，支持 RC003 和 RC003-MS。应用提供简体中文和英文界面。

> 此预览版使用本地签名，未经 Apple 公证。macOS 可能阻止首次打开。请先核对下载来源和校验值，再按[图文教程](#安装与首次打开)操作。

## 用遥控器和 Codex 对话

在 Safari 里测试自己做的网站，登录按钮点了没反应。用遥控器切回 Codex，选中输入框，按住语音键。

> 帮我看看登录按钮为什么没反应。先查原因，别改代码。

松开语音键，等文字出现在输入框里。检查一下项目和指令，按确定键发送。读完 Codex 的分析，再补一句。

> 就按第二种方案改。改完跑一下登录相关的测试。

回声盒负责把遥控器的声音送到语音输入工具，并执行你分配的按键动作。Typeless 等工具负责把话转成文字，Codex 负责执行任务。**松开语音键结束听写，发送由你确认。**

![深色模式下的语音输入界面，展示 Typeless 的 Fn 触发设置和操作步骤](Screenshots/echobox/voice-zh-Hans.png)

## Codex 键位参考

下面这套分配适合经常在几个项目之间切换的人。可以在「按键」里照着设置。

| 遥控器 | 分配的动作 | 用法 |
| --- | --- | --- |
| 主页键 | 打开 Codex | 从浏览器或编辑器切回 Codex |
| 菜单键 | 选择侧边聊天 | 上下选对话，确定进入，返回取消 |
| 确定键单击 | 回车 | 检查指令后发送。若 App 用 ⌘ 回车发送，改绑对应快捷键 |
| 确定键长按 | 聚焦输入框 | 读完回复，把光标移回输入框继续说 |
| 方向键上下 | 向上翻页、向下翻页 | 阅读长回复和代码改动 |

「选择侧边聊天」支持 Codex 和 ChatGPT 的 Mac 客户端。展开侧边栏，让当前对话出现在列表里，就能用遥控器切换。常用 Claude 或 Cursor，也可以给它们单独分配启动键。

![回声盒按键页，点选遥控器上的确定键，为单击和长按分别分配回车和复制](Screenshots/echobox/buttons-zh-Hans.png)

*图中是[确认与复制](examples/quick-copy.json)方案。按上表配置时，把确定键的长按动作从「复制」改成「聚焦输入框」。*

单击、双击和长按可以分别设置。也可以把「打开 Codex → 等待 → 聚焦输入框」做成一个组合动作，把「先给方案，等我确认再改」存进常用语。开启方案自动切换后，切到其他 App 就能用另一套键位。[查看可导入的示例](#三套键位方案)

## 全局导航

要点回复下方的按钮，或从侧栏移到正文，可以给一个空闲键绑定「全局导航」。进入后，方向键移动蓝框，确定键点击选中的控件。侧栏里上下移动会优先留在同一列，按反方向会优先回到刚才的位置。

<p align="center"><img src="Screenshots/echobox/navigation-zh-Hans.png" width="600" alt="全局导航按键图解，方向键移动，确定键点击，长按切换指针，音量键滚动"></p>

蓝框在哪一栏，音量键就滚动哪一栏。按住逐渐加速，松手减速停下。遇到蓝框选不到的按钮，长按确定键切到自由指针，按返回键恢复框选。退出全局导航后，各键恢复原来的分配。

## 语音状态栏

![菜单栏传音效果对比，实时声波、环形计时、电量与秒数](Screenshots/echobox/menu-zh-Hans.png)

「实时声波」显示收音强弱，「环形计时」在 60 秒时走满一圈，「电量与秒数」在待机时显示电量、说话时显示秒数。黄色和红色时长提醒可以分别设置。

## 语音回看与统计

记不清上一次让 Agent 改了什么，可以在「回声」里按关键词或 App 搜索，复制原指令。开启录音保存后，还能回听原话。

![按关键词找回口述内容，回听录音，查看一周的语音时长](Screenshots/echobox/echo-zh-Hans.png)

*图中为演示数据。统计页可按日、按周查看语音时长，也能查看按键热力图、手势次数和各套键位的使用时长估算。*

记录默认关闭。可指定允许记录的 App，保留 7 天、30 天、90 天或永久保存。通过 MCP 让本机 Agent 查询历史需要单独授权，日常语音输入无需开启记录或 MCP。音频处理方式取决于所用的语音输入工具。

**[下载回声盒 DMG](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-macos-arm64.dmg)** · [查看安装图解](#安装与首次打开)

## 安装与首次打开

从预览版 3 起，可在「设置 → 通用 → 软件更新」手动检查正式版和预览版。回声盒会下载 ZIP，核对校验值、签名和构建号，验证通过且有新版时可选择「安装并重启」。

### 1. 下载并核对文件

从[本项目的发布页](https://github.com/bsstxbel/EchoBox/releases/tag/v1.0.0-preview.3)下载 [DMG](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-macos-arm64.dmg) 或 [ZIP](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-macos-arm64.zip)，两者包含相同的完整应用。升级前请在回声盒的「设置」中导出备份，再退出旧版。

<details>
<summary>如何核对 SHA-256？</summary>

若文件保存在「下载」文件夹，在「终端」中运行以下命令。下载 ZIP 时将文件名末尾的 `.dmg` 换成 `.zip`。

```sh
shasum -a 256 "$HOME/Downloads/EchoBox-1.0.0-preview.3-macos-arm64.dmg"
```

将结果与 [SHA256SUMS.txt](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/SHA256SUMS.txt) 中同名文件的 64 位校验值逐位比对。此版本 DMG 的校验值为 `0cef18af82926ad7a4c064db1b06df9edfa90150f8cf313e28921361a69335f6`。**如果不一致，请勿打开。**

</details>

### 2. 拖入「应用程序」

双击 DMG，把左侧的「回声盒」拖到右侧的「应用程序」（Applications）。等待复制完成，在访达中推出 EchoBox 磁盘映像。如果下载的是 ZIP，解压后将 `回声盒.app` 拖到「应用程序」。

![回声盒安装窗口实拍，左侧是回声盒，右侧是 Applications 文件夹](Screenshots/install/drag-to-install.png)

### 3. 从「应用程序」打开回声盒

双击「回声盒」。如果应用正常打开，直接前往[快速开始](#快速开始)。

如果 macOS 提示**无法验证开发者**或**无法检查是否含有恶意软件**，先关闭提示。仅当你信任下载来源、校验值一致并了解风险时，才按以下步骤继续。**若系统提示应用已损坏、会损害电脑或检测到恶意软件，请停止安装。**

1. 打开「系统设置」→「隐私与安全性」，向下滚动到「安全性」。
2. 找到回声盒对应的提示，点「仍要打开」。部分系统会先显示「打开」。
3. 核对应用名称，按系统提示确认并验证身份。无需关闭系统安全保护。

![首次打开示意图，依次进入系统设置、隐私与安全性、安全性，在回声盒旁选择仍要打开](Screenshots/install/first-open-zh-Hans.png)

图为操作示意，各版本界面可能不同。根据 [Apple 的说明](https://support.apple.com/zh-cn/guide/mac-help/mh40616/mac)，按钮通常只在尝试打开后约一小时内可用。若 DMG 无法挂载且系统没有显示安全警告，可另行下载并核对 ZIP。遇到其他安全提示，请参阅 [Apple 安全指南](https://support.apple.com/zh-cn/102445)。
## 快速开始

用遥控器给 Agent 下语音指令，需要语音输入工具和双声道虚拟麦克风。只用按键和翻页功能无需安装音频驱动。

1. 在 macOS 的蓝牙设置中配对遥控器。打开回声盒的「连接」页，确认已连接。
2. 在「设置」中检查蓝牙、输入监控和辅助功能权限。部分系统会将辅助功能显示为「设备控制和数据访问」。
3. 在「连接」里选择双声道虚拟麦克风，例如另行安装的 BlackHole 2ch。在语音输入工具里选择同一个设备。
4. 在「语音」中选好工具，核对快捷键。点一下测试框，按住语音键说句话，松开后检查文字是否正确。
5. 在「按键」里开启「自定义按键」，参考上面的 [Codex 键位](#codex-键位参考)分配动作。在「聚焦翻页」中选中 Codex，学习输入框和对话正文的滚动区域，分别测试聚焦和翻页。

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

下载所选文件的原始 JSON。在「设置」中先导出一份备份，再到「方案」点「导入」，查看确认框后继续。每个文件只包含一套方案。没有指定的按键沿用基础映射。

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

[构建、测试与本机签名](DOCUMENTATION.md) · [版本说明](https://github.com/bsstxbel/EchoBox/releases/tag/v1.0.0-preview.3) · [版权与来源](COPYRIGHT.md) · [第三方声明](THIRD_PARTY_NOTICES.md)

本仓库包含当前预览版的全部应用源码、资源、测试与打包脚本。代码采用 [GPL-3.0-only](LICENSE.md) 许可。示例和校验工具可以独立使用。
