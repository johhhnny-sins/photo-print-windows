# 在 Windows 上把多张照片打印在一页：轻量、无边距、可预览

![双手拿着一张打印好的照片，旁边是标题 Print Photos](images/banner.png)

[English](README.md) · **中文** · [हिन्दी](README.hi.md) · [Español](README.es.md) · [العربية](README.ar.md) · [Français](README.fr.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Română](README.ro.md)

**轻量无负担。1 秒打开。拖入照片，查看页面，打印。**

Photo Print 是一款 Windows 小工具，可以把多张照片排在一张纸上，用你现有的打印机打印：每页 2 张或 4 张，也可以按 4 × 6 英寸（10 × 15 厘米）等实际尺寸打印，并带有裁切线。打印前就能看到整页效果。它没有贴纸、模板，也不需要账号，更无需安装。照片始终留在你的电脑上，不会被修改。整个下载包只有 0.6 MB。

<p align="center">
<a href="../../archive/refs/heads/main.zip"><img src="https://img.shields.io/badge/Download_for_Windows_%28ZIP%29-A8327D?style=for-the-badge&logo=windows&logoColor=white" alt="Download for Windows (ZIP)" height="46"></a>
&nbsp;
<a href="https://buy.stripe.com/5kQ8wQ01hbys7MVbGQ5wI01"><img src="https://img.shields.io/badge/Leave_a_tip-635BFF?style=for-the-badge&logo=stripe&logoColor=white" alt="打赏支持" height="46"></a>
</p>

**为什么选它**

- **实际尺寸**：一张 A4 纸排两张 4 × 6 英寸照片，并标出裁切位置
- **每张照片单独设定份数**：例如第一张 3 份、第二张 1 份，一次打印完成
- **免费，你自己的收费摄影工作也可使用**：无需安装，也无需账号

> [!NOTE]
> **早期版本 (0.1)，测试尚未全部完成。** 按理应能正常使用，但实际尺寸还没有在纸上测量过。大量打印之前，请先打印一张，检查颜色、边缘和尺寸。

![窗口：左侧是照片，中间是一张排有两张 10 × 15 厘米照片并带裁切线的纸，右侧是设置](images/window.png)

## 测试情况

| 环境 | 结果 |
|---|---|
| Epson L8050（Wi-Fi），Windows 11 | 作者已在 A4 光面纸上无边距打印。在这种纸上，原始颜色偏红，强度调到 85% 效果合适。驱动支持全部 7 种纸张尺寸。 |
| 实际尺寸（10 × 15 厘米、35 × 45 毫米等） | 发送给打印机的文件中尺寸准确。**尚未在纸上测量。** |
| Brother HL-1210W 和 Microsoft Print to PDF，Windows 11 | 仅做过自动检查：页数、页面尺寸以及驱动接受的选项 |
| JPG、PNG、WebP、AVIF、GIF、BMP、TIFF、PDF，以及扩展名错误的文件 | 已打开，并与发送给打印机的页面做过比对 |
| HEIC | 未测试 |
| 其他打印机 | 未测试。纸张和选项列表来自你的打印机驱动。 |
| Windows 10 | 未测试 |

## 功能

| 步骤 | 效果 |
|---|---|
| 打开照片和 PDF | 根据文件内容识别，而不是看扩展名。PDF 会加入所有页面。你的文件不会被转换或修改。 |
| 排版 | 整页、每页 2 张或 4 张，或实际尺寸：10 × 15 厘米（4 × 6 英寸）、13 × 18 厘米（5 × 7 英寸）、9 × 13 厘米（3.5 × 5 英寸）、证件照 35 × 45 毫米或 51 × 51 毫米（2 × 2 英寸） |
| 标出裁切位置 | 选择实际尺寸时，照片周围的短线会标明从哪里裁切 |
| 适应画面 | **Fill** 会裁掉放不下的边缘，拖动照片即可选择保留哪一部分。**Whole photo** 不裁切，会留出空白。 |
| 设置张数 | 每张照片下方有 **−** 和 **+**：例如第一张打印 3 份，第二张打印 1 份 |
| 减弱颜色 | 如果你的纸张让颜色过于浓烈，把 **Strength** 调到 100% 以下会有帮助 |
| 询问打印机 | 如果打印机无法在这种纸上无边距打印，会在打印前告诉你 |
| 提醒 | 照片相对纸张太小、可能模糊时会提示 |
| 记住设置 | 下次打开时，打印机、纸张和排版保持不变 |

纸张尺寸：A4、Letter、A5、10 × 15 厘米（4 × 6 英寸）、13 × 18 厘米（5 × 7 英寸）、20 × 25 厘米（8 × 10 英寸）、9 × 13 厘米（3.5 × 5 英寸）。只显示你的打印机支持的尺寸。

## 系统要求和依赖

| 项目 | 是否必需 | 获取方式 |
|---|---|---|
| Windows 10 或 11 | 是 | 已在 Windows 11 上测试 |
| Windows PowerShell 5.1 | 是 | Windows 自带 |
| 已在 Windows 中安装的打印机及其专用驱动 | 是 | 从打印机厂商网站下载。只有驱动提供时，才会出现无边距和照片纸选项。 |
| HEIC、AVIF 和 WebP 支持 | 可选 | 很多电脑已经具备。如果文件打不开，提示会告诉你在 Microsoft Store 安装什么：“HEIF Image Extensions”、“AV1 Video Extension”或“WebP Image Extensions”。 |
| 网络连接 | 仅下载时需要 | |

## 快速开始

![四个步骤：打开 Start.bat、添加照片、选择纸张、打印](images/steps.png)

1. 解压整个 ZIP。不要在压缩包里直接运行。
2. 打开 **Start.bat**。由于文件来自互联网，Windows 可能会显示警告。
3. 把照片拖进窗口，或点击 **+ Add files**。文件夹和 PDF 也可以。
4. 选择纸张、纸张类型和照片尺寸。
5. 查看页面效果，然后点击 **Print**。

**通过右键打开照片：** 运行一次 **Add to Send To.bat**。之后在 Windows 中选中照片，点击右键，依次选择**显示更多选项**、**发送到**、**Photo Print**。如需移除，请按下文所示运行 `photo-print.ps1 -SendTo off`。

窗口界面为英文；如果 Windows 是罗马尼亚语，则显示罗马尼亚语。

## 命令行

```powershell
git clone https://github.com/johhhnny-sins/photo-print-windows
cd photo-print-windows
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -List
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper 4x6 -Simulate
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -Size 4x6
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -PerPage 4 -Copies 2
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -SendTo off
```

第一个参数可以是一张照片、一个 PDF、一个照片文件夹，或 `"C:\Photos\*.jpg"` 这样的通配模式，也可以同时给出多个。

- `-Simulate`：显示纸张、页数和提醒，不会打印
- `-List`：列出你的打印机，以及其中一台支持的纸张、类型和质量
- `-Printer`：打印机名称的一部分。不填则使用默认打印机。
- `-Paper`：`A4`、`Letter`、`A5`、`4x6` 或 `10x15`、`5x7` 或 `13x18`、`8x10` 或 `20x25`、`3.5x5` 或 `9x13`
- `-Type`、`-Quality`：`-List` 中某个名称的一部分。不填则使用打印机自己的首选项。
- `-PerPage`：`1`、`2` 或 `4`。`-Copies`：`1` 到 `99`。
- `-Size`：带裁切线的实际尺寸：`4x6` 或 `10x15`、`5x7` 或 `13x18`、`3.5x5` 或 `9x13`、`35x45`、`2x2` 或 `51x51`。每页会排入尽可能多的照片。最后两种是证件照尺寸，每张照片最多打印 8 份。
- `-Color`：颜色强度百分比，`50` 到 `100`
- `-Whole`：不裁切照片。`-Margins`：使用白边，不做无边距打印。
- `-Window`：用这些照片打开窗口，而不是直接打印

## 配合 Claude Code、Codex 或其他 AI 命令行工具使用

[`AGENTS.md`](AGENTS.md) 会告诉 AI 如何安全打印。Codex 会自动读取它，Claude Code 通过 `CLAUDE.md` 加载。使用其他工具时，请先让它阅读 `AGENTS.md`。

> 阅读 AGENTS.md。我想把 C:\Photos\Trip 里的照片打印在 4x6 相纸上。先运行模拟，向我解释结果，打印之前先问我。

## 打开有多快？

| 工具 | 窗口出现所需时间 |
|---|---|
| **Photo Print** | **0.99 秒** |
| Epson Photo+ 4.0.4.0 | 6.44 秒 |

Photo Print 的打开速度是 Epson Photo+ 的 6.5 倍。2026 年 12 月 30 日测量，两者交替各启动 5 次，取中位数：Windows 11、AMD Ryzen 5 5600X、32 GB 内存。出纸速度取决于你的打印机。

## 它有多小？

| 工具 | 大小 | 测量对象 |
|---|---|---|
| **Photo Print** | **0.6 MB** | 整个 ZIP。程序本身只是一个 53 KB 的文本文件。 |
| IrfanView 4.76 (64-bit) | 4.5 MB | 安装程序 |
| FastStone Image Viewer 8.5 | 12.5 MB | 安装程序 |
| Epson Photo+ 4.0.4.0 | 54 MB | 安装后的文件夹，共 1,035 个文件 |

测量日期：2026 年 12 月 30 日。其他工具的功能也更多：IrfanView 和 FastStone 是看图软件，Photo+ 提供模板和光盘打印。Photo Print 不会随 Windows 启动，也不会在后台运行任何服务。

## 其他选择

| 工具 | 适合的情况 |
|---|---|
| Windows 自带功能（选中照片，右键，**打印**） | 无需下载即可快速打印，也能在一页上放多张照片 |
| [Epson Photo+](https://www.epson.eu/en_EU/faq/KA-01495/contents) | 需要模板、贴纸、拼贴，或用 Epson 打印机在光盘和卡片上打印 |

## 常见问题

**怎样在 Windows 上把 2 张或 4 张照片打印在一页？** 打开 **Start.bat**，拖入照片，在 **Photo size** 中选择 **2 per sheet** 或 **4 per sheet**，然后点击 **Print**。

**怎样在 A4 或 Letter 纸上打印 4 × 6 照片？** 选择 A4 或 Letter 纸张，再在 **Photo size** 中选择 **10 × 15 cm (4 × 6 in)**。每页可放两张，并带有裁切线。使用实际尺寸时会关闭无边距打印，因为它会放大照片。

**可以打印护照照片或证件照吗？** 可以打印相应的尺寸：35 × 45 毫米或 51 × 51 毫米（2 × 2 英寸）。本工具不检查头部大小、背景等要求，各国规定也不相同。

**为什么无边距照片的边缘少了一小条？** 很多驱动会把照片略微放大，以免留下白边。如果边缘很重要，请使用 **Whole photo** 或关闭 **Borderless**。

**照片被裁掉了一部分。** 纸张和照片的比例不同。在页面上拖动照片，选择要保留的部分；或选择 **Whole photo** 保留全部内容。

**可以打印 WebP 或 HEIC 文件吗？** 可以，只要 Windows 能打开它们。无需事先转换。

**SVG、TGA 或 Word 文件打不开。** 请先另存为 JPG、PNG 或 PDF。

**无边距选项是灰色的，或提示打印机不支持。** 这取决于打印机驱动。请安装厂商提供的驱动，而不只是 Windows 自动添加的驱动，或者换一种纸张。

**它会上传我的照片吗？** 不会。代码不会连接互联网，只读取你的照片。

**打印时窗口没有响应。** 页数较多时，窗口会等到所有内容都发送给打印机。请不要关闭它。

## 更多免费工具

- [SD Archive](https://github.com/johhhnny-sins/sd-archive/blob/main/README.zh-CN.md): 将 SD 卡复制到两个硬盘并校验每个文件
- [Wedding Auto Exposure](https://github.com/johhhnny-sins/lightroom-wedding-auto-exposure/blob/main/README.zh-CN.md): 在 Lightroom Classic 中批量调整曝光和白平衡，从你自己的修图中学习
- [Photo Archive Shrinker](https://github.com/johhhnny-sins/photo-archive-shrinker/blob/main/README.zh-CN.md): 将已交付的 JPG 照片缩小到约三分之一，可撤销
- [Android Photo Backup](https://github.com/johhhnny-sins/android-photo-backup/blob/main/README.zh-CN.md): 通过 USB 将安卓手机照片复制到电脑并校验

## 参与贡献

请提交 [issue](../../issues)，写明打印机型号、纸张、Windows 版本以及 `-Simulate` 显示的内容。请勿上传私人照片。

有问题或想法？欢迎到 [Discussions](../../discussions) 交流。

## 许可证

[PolyForm Noncommercial 1.0.0](LICENSE)。可免费使用，包括用于你自己的收费摄影和视频工作。如果要出售、作为服务提供或集成到商业产品中，请先通过 [issue](../../issues) 联系。本项目为独立项目，与 Epson、Brother、Microsoft 无关。使用风险由你自行承担。

横幅中的两张照片来自 Pixabay（[主图](https://pixabay.com/photos/photos-wall-art-prints-wall-8010156/)、[竖起大拇指的手](https://pixabay.com/photos/hand-finger-like-arm-thumbs-up-5983039/)），仍适用 [Pixabay 内容许可](https://pixabay.com/service/license-summary/)。窗口截图中的示例照片也来自 Pixabay。
