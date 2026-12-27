# 构建回声盒

[返回首页](README.md) · [English](DOCUMENTATION.en.md)

## 准备环境

- macOS 14 或更高版本，完整的 Xcode、Swift 6.2 或更高版本，以及 Python 3。
- Xcode 需要能用 `actool` 编译 `.icon` 资源。首次使用前请打开 Xcode 完成组件安装。
- 运行按键和语音功能需要小米蓝牙遥控器 2 Pro，型号为 RC003 或 RC003-MS。编译和单元测试可以在没有遥控器的情况下进行。

## 获取对应源码

下载[预览版源码 ZIP](https://github.com/bsstxbel/EchoBox/releases/download/v1.0.0-preview.1/EchoBox-1.0.0-preview.1-source.zip) 并解压，或检出与预览版对应的标签。

```sh
git clone --branch v1.0.0-preview.1 --depth 1 https://github.com/bsstxbel/EchoBox.git
cd EchoBox
```

## 编译与测试

在仓库根目录运行。Xcode 安装在其他位置时，调整第一行。

```zsh
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
xcrun swift --version
xcrun swift build --disable-keychain --product RemoteMic -j 4
xcrun swift test --disable-keychain -j 4
python3 -m unittest discover -s tools
```

SwiftPM 不需要拉取远程依赖。上述命令检查代码和测试用例。要得到包含图标、语言资源和历史访问辅助程序的应用，请继续打包。

## 本机签名与安装

打包脚本要求登录钥匙串中已有名为 `EchoBox RC003 Local Signing` 的代码签名身份及对应私钥。签名材料由构建者自行管理。脚本不会创建证书或降级为临时签名。

1. 在「钥匙串访问」中核对你自己的代码签名证书名称和 SHA-1 指纹。证书指纹用于锁定本机签名身份。
2. 在仓库根目录新建 `config/rc003-signing.sha1`，填入一行 40 位大写十六进制指纹，去掉空格和冒号。此目录已从版本控制中排除。请勿将私钥或证书包放进仓库。
3. 运行下列命令。第一条只生成本机归档，第二条才会替换「应用程序」中的回声盒。

```zsh
scripts/package-rc003-app.sh
scripts/install-rc003-app.sh "$PWD/builds/1.0.0-build46/回声盒-1.0.0.zip"
```

公开预览版使用本地签名，未经 Apple 公证。自行构建的应用使用你自己的本机签名身份。若签名身份不匹配，先核实原证书和所选钥匙串。已有同名归档时脚本会停止，避免覆盖已验证的版本。修改代码后请递增打包脚本的 `build_number`，并使用命令输出的新归档路径。

安装器验证应用标识、签名和构建号。正在运行的旧版会正常退出并在替换后重新打开。安装成功后保留最近 4 个已验证版本。若需回退，请从保留的源代码版本用相同身份和更高构建号重建。安装器拒绝直接降级。

打包脚本在签名前清理可执行文件的调试路径，并再次解开生成的 ZIP 进行签名和路径检查。开发者无需获取发布者的证书或私钥。若安装器拒绝不同身份签名的现有应用，请保留现有安装并在隔离环境中测试自己的构建。

## 制作拖拽安装 DMG

此步骤可选。Build 46 发布后，DMG 脚本加入了 [main 分支](https://github.com/bsstxbel/EchoBox/tree/main/scripts/dmg)。如使用原始标签或源码 ZIP，请先将 main 中的 `scripts/dmg` 目录复制到同一位置。使用 Python 3.11 或更高版本，先按上节生成自己签名的 ZIP，推出已挂载的 EchoBox 镜像。

```sh
python3 -m venv .venv
.venv/bin/python -m pip install ds-store==1.3.4 mac-alias==2.2.4
.venv/bin/python scripts/dmg/build.py \
  "builds/1.0.0-build46/回声盒-1.0.0.zip" \
  "builds/EchoBox-1.0.0-build46.dmg"
```

脚本检查 ZIP 中应用的固定签名，用 AppKit 绘制双分辨率背景，再创建和签名只读镜像。它会重新挂载镜像，核对应用内容和「应用程序」链接，并输出 SHA-256。已有同名目标时停止。该操作不安装应用，也不提交 Apple 公证。

## 验收一次真实连接

| 检查 | 预期结果 |
| --- | --- |
| 在「连接」中重新检测 | 设备为小米蓝牙遥控器 2 Pro，蓝牙、输入监控和辅助功能可用。 |
| 选择「测试按键」并按一次方向键 | 界面显示对应按键。完成后结束测试。 |
| 在「语音」中试说一句话 | 所选语音工具把文字输入测试框。若无文字，先核对虚拟麦克风和触发快捷键。 |
| 在「方案」中关联一个 App | 切到该 App 时应用对应方案，离开后恢复原映射。 |
| 在「设置」中导出备份 | 得到 `.echobox` 文件。导入前可查看替换范围，取消时保留现有设置。 |

自动化测试、演示截图和签名验证无法证明实际遥控器、麦克风和第三方输入工具的组合能正常工作。请用自己的设备完成上述检查。

## 目录与贡献

| 路径 | 内容 |
| --- | --- |
| `Sources/RemoteMic/` | macOS 应用、按键处理、语音路由、键位方案、常用语和记录功能 |
| `Resources/` | 图标、字体和双语文案 |
| `Tests/RemoteMicTests/` | Swift Testing 与 XCTest 用例 |
| `scripts/` | 打包、资源准备、签名验证和安装脚本 |
| `examples/` | 独立键位方案，测试会检查导入、应用切换和再次导出 |
| `Screenshots/echobox/` | 使用演示数据生成的界面图与校验清单 |

报告问题时请注明 macOS 版本、遥控器型号、构建号和复现步骤。请先移除日志中的个人内容，不要提交录音、转写、完整配置文件或客户端授权信息。

[软件许可](LICENSE.md) · [版权与来源](COPYRIGHT.md) · [第三方声明](THIRD_PARTY_NOTICES.md)
