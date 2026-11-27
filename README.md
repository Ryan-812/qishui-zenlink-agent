# 汽水音乐自动领取时长（ZenLink / Windows）

这是一个面向 Windows 的本地自动化工具：通过 ZenLink 显示 iPhone 或 Android 手机画面，使用本地 OCR 识别汽水音乐福利中心，再按状态机执行“领时长、等待广告完成、领取奖励”等操作。

> 重要：本项目会模拟真实鼠标移动和点击。它不是后台点击工具，运行时会占用鼠标。自动化行为可能违反汽水音乐用户协议，也可能触发账号风控或封禁。请只在你拥有并有权操作的设备和账号上使用，并自行承担风险。

## 功能

- 识别“领时长 / 继续领”入口并开始广告流程
- 等待视频广告完成，识别“领取成功”并关闭广告
- 处理“继续观看 / 领取奖励 / 坚持退出”等弹窗
- 识别直播广告中的“取消”，尽量避免进入直播间
- 支持测试模式、试运行模式、调试截图和广告数量上限
- 支持 ZenLink 窗口标题匹配，不依赖 ADB，也不需要在手机安装本项目
- 支持 Agent 友好的启动流程和紧急停止快捷键

## 当前限制

1. 本项目当前使用 Windows 真实鼠标事件（`SetCursorPos` / `mouse_event`），会移动鼠标并可能抢占你的操作。
2. ZenLink 必须保持打开，手机画面要完整显示，不能被其他窗口遮挡。
3. iPhone 需要先通过 Apple Devices/Apple 驱动和 ZenLink 建立连接；Android 则需要 ZenLink 的 Android 连接条件。
4. OCR 依赖界面文字和布局，汽水音乐或广告页面改版后可能需要调整规则。
5. 项目不会绕过登录、验证码、付费墙或设备安全机制。

## 最快使用方式

### 1. 准备 ZenLink

先安装并启动 [ZenLink](https://github.com/zenvyzenshiro/zenlink)，把手机画面投到 Windows。

- iPhone：安装官方 Apple Devices（或兼容的 Apple 驱动），连接数据线，信任电脑，并按 ZenLink 要求开启开发者模式。
- Android：按 ZenLink 的说明准备 USB/无线调试和设备驱动。

在手机画面中打开：汽水音乐 → 福利 → 能看到“领时长”的页面。

### 2. 一键安装 Python 环境

在项目目录右键，用 PowerShell 运行：

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\install.ps1
```

如果电脑还没有 Python，可以使用：

```powershell
.\install.ps1 -InstallPython
```

如果希望安装器同时从 ZenLink 官方 Release 下载便携版：

```powershell
.\install.ps1 -InstallPython -DownloadZenLink
```

ZenLink 会保存到 `tools/ZenLink/`。安装器会打印下载文件的 SHA-256；ZenLink 未代码签名时，Windows 可能显示 SmartScreen 提示，请核对官方来源后再运行。

安装器会创建 `.venv` 并安装 OCR、截图、键盘监听和 GUI 依赖。它不会替你输入 Apple ID、密码或验证码。

### 3. 先测试，不点击

```powershell
.\.venv\Scripts\python.exe qishui_ad_watcher.py --window ZenLink --test --debug
```

确认 `debug_screenshots/test_result.png` 能看到完整手机画面，并能识别“福利中心”“领时长”。

### 4. 试运行

```powershell
.\.venv\Scripts\python.exe qishui_ad_watcher.py --window ZenLink --dry-run --debug
```

试运行只识别和打印预期点击，不会实际点击。

### 5. 正式运行

```powershell
.\.venv\Scripts\python.exe qishui_ad_watcher.py --window ZenLink --debug
```

也可以双击 `启动ZenLink正式运行.bat`。运行期间请不要移动鼠标或遮挡 ZenLink。

## 停止、暂停和恢复

- `Ctrl+Alt+F12`：紧急停止，优先级最高
- `Esc`：停止
- `Ctrl+Alt+F11`：暂停/恢复
- 终端中按 `Ctrl+C`：强制结束当前脚本

启动后控制台标题会显示“Agent 接管中”；停止后会显示“已停止 - 鼠标控制已释放”。

如果终端窗口已经丢失，可以在 PowerShell 执行：

```powershell
Get-CimInstance Win32_Process |
  Where-Object { $_.CommandLine -like '*qishui-ad-watcher*qishui_ad_watcher.py*' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
```

## 命令行参数

| 参数 | 说明 |
| --- | --- |
| `--window ZenLink` | 匹配标题中包含 ZenLink 的窗口 |
| `--interval 0.3` | OCR 扫描间隔 |
| `--max-ads 5` | 最多处理 5 个广告；`0` 表示不限制 |
| `--debug` | 保存 OCR 标注图和点击日志 |
| `--no-debug` | 不保存调试截图 |
| `--dry-run` | 只识别，不点击 |
| `--test` | 截图并 OCR 一次后退出 |
| `--list-windows` | 列出当前可见窗口 |

## 给 Agent 的使用协议

如果你把本仓库链接交给 ChatGPT、Codex、Claude Code 或其他 Agent，可以要求它先阅读 [`AGENTS.md`](./AGENTS.md)。Agent 应按以下顺序工作：

1. 询问用户是 iPhone 还是 Android。
2. 询问用户是否已安装并连接 ZenLink。
3. iPhone 额外检查 Apple Devices/Apple 驱动、信任电脑、开发者模式和连接状态；Android 检查 USB/无线调试和 ZenLink 设备状态。
4. 询问汽水音乐福利中心是否已经打开。
5. 运行 `--list-windows`，确认唯一的 ZenLink 窗口。
6. 运行 `--test --debug`，让用户确认截图完整且 OCR 识别到“福利中心”“领时长”。
7. 先运行 `--dry-run`，只有用户明确确认后才运行正式模式。
8. 正式运行前提醒用户：会占用真实鼠标；告知 `Ctrl+Alt+F12`、`Esc` 和 `Ctrl+Alt+F11`。
9. 不要求用户提供 Apple ID、密码、验证码或远程控制权限；遇到系统授权、信任设备或验证码时，让用户自己完成。

Agent 提示词示例：

```text
请阅读这个仓库的 AGENTS.md，先询问我是 iPhone 还是 Android，然后逐步检查 ZenLink、Apple Devices/ADB、投屏窗口和汽水音乐福利中心。先做 --test 和 --dry-run，确认我明确同意后再启动正式模式。启动前告诉我鼠标会被占用，并提醒 Ctrl+Alt+F12 紧急停止。
```

## 开发和调试

```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m py_compile qishui_ad_watcher.py qishui_gui.py
```

调试产物保存在 `debug_screenshots/`，运行日志保存在 `qishui_ad_watcher.log`；这两类文件默认不会提交到 Git。

## 来源、贡献者和许可证

- 核心 OCR/状态机结构改自 [`sddvcm/qishui-ad-watcher`](https://github.com/sddvcm/qishui-ad-watcher)，保留其 MIT 许可证和版权声明。
- ZenLink 是外部运行依赖，项目地址为 [`zenvyzenshiro/zenlink`](https://github.com/zenvyzenshiro/zenlink)。本仓库不打包或复制 ZenLink 的代码。
- [`cvabm/qishui`](https://github.com/cvabm/qishui) 是前期调研过的 Android/ADB 参考项目；本仓库没有把它的代码复制进来，因此只作为参考链接，不宣称其为本项目的代码来源。
- 当前集成、Windows/ZenLink 适配、DPI 修复和 Agent 使用流程见 [`CONTRIBUTORS.md`](./CONTRIBUTORS.md)。
- 本仓库按 MIT 许可证发布，详见 [`LICENSE`](./LICENSE)。第三方来源和许可证见 [`THIRD_PARTY_NOTICES.md`](./THIRD_PARTY_NOTICES.md)。

## 免责声明

本项目仅用于个人学习、可访问性和自动化研究。项目与汽水音乐、字节跳动、Apple、ZenLink 作者均无官方关联。请遵守相关软件的用户协议、当地法律和设备所有者的授权范围。
