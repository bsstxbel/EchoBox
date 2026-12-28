<img src="Screenshots/echobox/app-icon.png" alt="" align="right" width="88">

# 回声盒 · EchoBox

[English](README.en.md) · [安装与首次打开](#安装与首次打开) · [快速开始](#快速开始) · [键位方案](#三套键位方案) · [从源码构建](DOCUMENTATION.md)

**给 Mac 配一只单手就能用的遥控器。** 用小米蓝牙遥控器 2 Pro 翻 PDF、切网页，读到有意思的地方，按住语音键就能口述一条笔记。

**[下载 DMG · Apple 芯片 Mac](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-macos-arm64.dmg)**　·　[应用 ZIP](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-macos-arm64.zip)　·　[对应源码](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-source.zip)　·　[SHA-256](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/SHA256SUMS.txt)

**1.0.0 预览版 3 · Build 56**　适用于 macOS 14 及以上，支持 RC003 和 RC003-MS。应用提供简体中文和英文界面。

> 此预览版使用本地签名，未经 Apple 公证。macOS 可能阻止首次打开。请先核对下载来源和校验值，再按[图文教程](#安装与首次打开)操作。

## 同一颗键，换个 App 就换个用法

在「预览」里，上下键翻页，长按直达文档开头或末尾。切到 Safari，左右键切换标签页，菜单键在网页里查找。开启**方案自动切换**，遥控器就会跟着前台 App 换一套键位。[直接试试这三套方案](#三套键位方案)。

![回声盒按键页，点选遥控器上的确定键，为单击和长按分别分配回车和复制](Screenshots/echobox/buttons-zh-Hans.png)

- **一键三用**　试试单击确定键回车、双击粘贴、长按复制。还可以让回声盒学习你的按键节奏，调整双击和长按的识别时间。
- **一键开始记笔记**　把「打开 App → 等待窗口出现 → 聚焦输入框」串成组合动作，先试运行，再绑到顺手的键上。
- **常用语随手选**　把常发的回复按场景分组，按一下调出列表，用方向键挑一句。

## 全局导航，坐远一点也能操作窗口

给一个闲置键绑定「全局导航」，保留方向键、确定键和返回键。用方向键移动蓝框，按确定打开选中的项目。新版在侧栏里上下移动时优先沿同一列走，按反方向时，如果刚才的控件还在原位，会优先回到那里。

<p align="center"><img src="Screenshots/echobox/navigation-zh-Hans.png" width="600" alt="全局导航按键图解，方向键移动，确定键点击，长按切换指针，音量键滚动"></p>

**想滚哪一栏，就把蓝框移到哪一栏。** 音量加减键可以上下滚动，按住连续滚动。遇到选不中的控件，长按确定键切到自由指针，点完按返回键继续框选。退出全局导航，音量键恢复原来的分配。

## 三种语音状态栏，抬眼就知道说了多久

![菜单栏传音效果对比，实时声波、环形计时、电量与秒数](Screenshots/echobox/menu-zh-Hans.png)

想确认声音有没有传进来，选**实时声波**。想估算一段话的长度，选**环形计时**。喜欢直接读数字，选**电量与秒数**，待机看遥控器电量，传音时看秒数。黄色和红色提醒分别在第几秒出现，也由你定。

## 刚才说的那句话，还能找回来

在「回声」中为支持的 App 开启记录。下次想把聊天里口述的灵感整理成笔记，搜一个关键词或 App 名就能找到并复制原文。单独开启录音保存后，还能回听当时的声音，核对人名和数字。

![按关键词找回口述内容，回听录音，查看一周的语音时长](Screenshots/echobox/echo-zh-Hans.png)

*回看与统计功能示意，文字与时长均为演示数据。*

| 想知道什么 | 打开统计看一眼 |
| --- | --- |
| 这周说了多久？ | 按日、按周查看语音时长趋势 |
| 哪个动作值得放到最顺手的键上？ | 对照按键次数、手势统计和按键热力图 |
| 哪套键位最常用？ | 查看各方案的使用次数和估算时长 |

**记录默认关闭。** 你可以指定允许记录的 App，选择保留 7 天、30 天、90 天或永久保存。本机 MCP 客户端需单独授权。语音识别由你选择的工具完成，音频处理方式取决于该工具。

**[下载回声盒 DMG](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.3/EchoBox-1.0.0-preview.3-macos-arm64.dmg)** · [查看安装图解](#安装与首次打开)

## 让翻页落在正文里

当窗口同时有侧栏和正文时，在「聚焦翻页」中选中 App，点「学习滚动区域」并指定正文。用「测试向上翻页」和「测试向下翻页」确认效果。打开 App 后要直接打字，可以另外设置输入框焦点。

![聚焦与翻页界面，分别设置备忘录打开后的焦点和需要滚动的区域](Screenshots/echobox/focus-zh-Hans.png)

## 按住说话，松开结束

在「连接」中选择双声道虚拟麦克风，再将语音输入工具的输入设备设为同一个麦克风。可以沿用已有的兼容设备，也可以自行安装 BlackHole 2ch。

在「语音」中选好工具和快捷键。以 Typeless 为例，点按顶部测试框，按住遥控器的语音键说一句话，然后松开。回声盒会分别发送开始和结束快捷键，识别和文字输入由所选工具完成。

![深色模式下的语音输入界面，展示 Typeless 的 Fn 触发设置和操作步骤](Screenshots/echobox/voice-zh-Hans.png)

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

按键映射和翻页无需音频驱动。首次打开后，再按所需功能授予权限。

1. 在 macOS 的蓝牙设置中配对遥控器。打开回声盒的「连接」页，确认已连接。
2. 在「设置」中检查蓝牙、输入监控和辅助功能权限。部分系统会将辅助功能显示为「设备控制和数据访问」。
3. 在「按键」页打开「自定义按键」，点选确定键，将长按设为「复制」。去备忘录选中一段文字，长按确定键，再把光标移到空行，按 ⌘V 检查结果。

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
