# Print Multiple Photos on One Page in Windows: No Bloat, Borderless, with a Preview

![Two hands holding a printed photo next to the words Print Photos](images/banner.png)

**English** · [中文](README.zh-CN.md) · [हिन्दी](README.hi.md) · [Español](README.es.md) · [العربية](README.ar.md) · [Français](README.fr.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Română](README.ro.md)

**No bloat. Opens in 1 second. Drop your photos, look at the sheet, print.**

Photo Print is a small Windows tool that puts several photos on one sheet and prints them on the printer you already have: 2 or 4 per sheet, or in real sizes such as 4 × 6 in, with cutting marks. You see the sheet before you print it. There are no stickers, templates or accounts, and there is nothing to install. Your photos stay on your PC and are never changed. The whole download is 0.6 MB.

<p align="center">
<a href="../../archive/refs/heads/main.zip"><img src="https://img.shields.io/badge/Download_for_Windows_%28ZIP%29-A8327D?style=for-the-badge&logo=windows&logoColor=white" alt="Download for Windows (ZIP)" height="46"></a>
&nbsp;
<a href="https://buy.stripe.com/5kQ8wQ01hbys7MVbGQ5wI01"><img src="https://img.shields.io/badge/Leave_a_tip-635BFF?style=for-the-badge&logo=stripe&logoColor=white" alt="Leave a tip" height="46"></a>
</p>

**Why this one**

- **Real sizes**: two 4 × 6 in photos on one A4 sheet, with marks that show where to cut
- **Copies per photo**: for example, 3 of the first and 1 of the second, in one print
- **Free, also for your own paid photo work**: nothing to install and no account

> [!NOTE]
> **Early version (0.1), testing is not finished.** It should work, but real sizes have not been measured on paper yet. Print one sheet first and check the colors, edges and sizes before you print many.

![The window: photos on the left, a sheet with two 10 × 15 cm photos and cutting marks in the middle, settings on the right](images/window.png)

## What has been tested

| Setup | Status |
|---|---|
| Epson L8050 over Wi-Fi, Windows 11 | Printed by the author on A4 glossy paper, borderless. On that paper, full color was too red and 85% strength looked right. The driver accepts all 7 paper sizes. |
| Real sizes (10 × 15 cm, 35 × 45 mm and others) | Exact in the file sent to the printer. **Not measured on paper yet.** |
| Brother HL-1210W and Microsoft Print to PDF, Windows 11 | Automatic checks only: number and size of sheets, options accepted by the driver |
| JPG, PNG, WebP, AVIF, GIF, BMP, TIFF, PDF, and files with a wrong extension | Opened and compared with the sheet sent to the printer |
| HEIC | Not tested |
| Other printers | Not tested. The list of papers and options comes from your printer's driver. |
| Windows 10 | Not tested |

## What it does

| Step | What happens |
|---|---|
| Opens photos and PDF | It looks at the content of the file, not at its extension. A PDF adds all its pages. Your files are not converted or changed. |
| Arranges | The whole sheet, 2 or 4 per sheet, or a real size: 10 × 15 cm (4 × 6 in), 13 × 18 cm (5 × 7 in), 9 × 13 cm (3.5 × 5 in), ID 35 × 45 mm, ID 51 × 51 mm (2 × 2 in) |
| Marks where to cut | With a real size, small lines around the photos show where to cut |
| Fits | **Fill** cuts off the edges that do not fit; drag the photo to choose what stays. **Whole photo** cuts nothing and leaves white space. |
| Counts | **−** and **+** under each photo: for example, 3 of the first and 1 of the second |
| Calms the colors | **Strength** below 100% helps when your paper makes the colors too strong |
| Asks the printer | If your printer cannot print borderless on that paper, it tells you before you print |
| Warns | Tells you when a photo is too small for the paper and may look blurry |
| Remembers | Printer, paper and layout are the same next time |

Paper sizes: A4, Letter, A5, 10 × 15 cm (4 × 6 in), 13 × 18 cm (5 × 7 in), 20 × 25 cm (8 × 10 in), 9 × 13 cm (3.5 × 5 in). You see the ones your printer knows.

## Prerequisites and dependencies

| What | Needed? | How you get it |
|---|---|---|
| Windows 10 or 11 | Yes | Tested on Windows 11 |
| Windows PowerShell 5.1 | Yes | Included in Windows |
| A printer installed in Windows, with its own driver | Yes | From the printer maker's website. Borderless and photo paper types appear only if the driver offers them. |
| HEIC, AVIF and WebP support | Optional | Many PCs already have it. If a file does not open, the message says what to install from the Microsoft Store: "HEIF Image Extensions", "AV1 Video Extension" or "WebP Image Extensions". |
| Internet connection | Only to download | |

## Quick start

![Four steps: open Start.bat, add photos, choose the paper, print](images/steps.png)

1. Extract the whole ZIP. Do not run it from inside the archive.
2. Open **Start.bat**. Windows may show a warning, because the file comes from the internet.
3. Drop your photos into the window, or press **+ Add files**. Folders and PDF files work too.
4. Choose the paper, the paper type and the photo size.
5. Look at the sheet, then press **Print**.

**To open photos with a right-click:** run **Add to Send To.bat** once. Then select photos in Windows, right-click, **Show more options**, **Send to**, **Photo Print**. To remove it, run `photo-print.ps1 -SendTo off` as shown below.

The window is in English, or in Romanian on a Romanian Windows.

## Command line

```powershell
git clone https://github.com/johhhnny-sins/photo-print-windows
cd photo-print-windows
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -List
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper 4x6 -Simulate
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -Size 4x6
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -PerPage 4 -Copies 2
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -SendTo off
```

The first argument is a photo, a PDF, a folder of photos or a pattern such as `"C:\Photos\*.jpg"`. You can give several.

- `-Simulate`: shows the paper, the number of sheets and any warnings, and prints nothing
- `-List`: your printers, and the papers, types and qualities of one of them
- `-Printer`: a part of the printer's name. Without it, the default printer is used.
- `-Paper`: `A4`, `Letter`, `A5`, `4x6` or `10x15`, `5x7` or `13x18`, `8x10` or `20x25`, `3.5x5` or `9x13`
- `-Type`, `-Quality`: a part of a name from `-List`. Without them, your printer's own preferences are used.
- `-PerPage`: `1`, `2` or `4`. `-Copies`: `1` to `99`.
- `-Size`: a real size with cutting marks: `4x6` or `10x15`, `5x7` or `13x18`, `3.5x5` or `9x13`, `35x45`, `2x2` or `51x51`. As many as fit go on each sheet. The last two are ID sizes and print up to 8 of each photo.
- `-Color`: color strength in percent, `50` to `100`
- `-Whole`: does not cut the photo. `-Margins`: white margin instead of borderless.
- `-Window`: opens the window with these photos instead of printing them

## Use it with Claude Code, Codex or another AI CLI

[`AGENTS.md`](AGENTS.md) tells the agent how to print safely. Codex reads it automatically, and Claude Code loads it through `CLAUDE.md`. In any other tool, ask it to read `AGENTS.md` first.

> Read AGENTS.md. I want to print the photos from C:\Photos\Trip on 4x6 paper. Run the simulation, explain the result, and ask me before you print.

## How fast does it open?

| Tool | Time until the window appears |
|---|---|
| **Photo Print** | **0.99 s** |
| Epson Photo+ 4.0.4.0 | 6.44 s |

Photo Print opens 6.5 times faster than Epson Photo+. Median of 5 starts of each, one after the other, on 30 December 2026: Windows 11, AMD Ryzen 5 5600X, 32 GB of memory. How fast the paper comes out depends on your printer.

## How small is it?

| Tool | Size | What was measured |
|---|---|---|
| **Photo Print** | **0.6 MB** | The whole ZIP. The program itself is one text file of 53 KB. |
| IrfanView 4.76 (64-bit) | 4.5 MB | The installer |
| FastStone Image Viewer 8.5 | 12.5 MB | The installer |
| Epson Photo+ 4.0.4.0 | 54 MB | The installed folder, 1,035 files |

Measured on 30 December 2026. The other tools also do more: IrfanView and FastStone are image viewers, and Photo+ has templates and disc printing. Photo Print adds nothing to Windows startup and leaves no service running.

## Alternatives

| Tool | Better if you want |
|---|---|
| Windows itself (select photos, right-click, **Print**) | A quick print without downloading anything, also with several photos on a page |
| [Epson Photo+](https://www.epson.eu/en_EU/faq/KA-01495/contents) | Templates, stickers, collages, or printing on discs and ID cards with an Epson printer |

## FAQ

**How do I print 2 or 4 photos on one page in Windows?** Open **Start.bat**, drop the photos, choose **2 per sheet** or **4 per sheet** under **Photo size**, then press **Print**.

**How do I print 4 × 6 photos on A4 or Letter paper?** Choose the A4 or Letter paper and **10 × 15 cm (4 × 6 in)** under **Photo size**. Two fit on each sheet, with marks for cutting. Borderless is turned off for real sizes, because it would enlarge them.

**Can I print passport or ID photos?** You can print the size, 35 × 45 mm or 51 × 51 mm (2 × 2 in). The tool does not check the head size, background or other rules, which differ from country to country.

**Why is a thin edge of my borderless photo missing?** Many drivers enlarge a borderless photo slightly, so that no white line is left. Use **Whole photo** or turn off **Borderless** if the edge matters.

**It cuts off part of the photo.** The paper and the photo have different shapes. Drag the photo on the sheet to choose what stays, or choose **Whole photo** to keep everything.

**Can it print WebP or HEIC files?** Yes, if Windows can open them. You do not have to convert them first.

**SVG, TGA or Word files do not open.** Save them as JPG, PNG or PDF first.

**The borderless option is grey, or it says the printer cannot do it.** That comes from the printer's driver. Install the driver from the printer maker, not only the one Windows adds, or choose another paper.

**Does it upload my photos?** No. The code makes no internet connection and only reads your photos.

**The window does not respond while printing.** With many sheets, it waits until everything is sent to the printer. Leave it open.

## More free tools

- [SD Archive](https://github.com/johhhnny-sins/sd-archive): Copy SD cards to two drives and verify every file
- [Wedding Auto Exposure](https://github.com/johhhnny-sins/lightroom-wedding-auto-exposure): Batch exposure and white balance in Lightroom Classic, learned from your own edits
- [Photo Archive Shrinker](https://github.com/johhhnny-sins/photo-archive-shrinker): Make delivered JPG photos about three times smaller, with undo
- [Android Photo Backup](https://github.com/johhhnny-sins/android-photo-backup): Copy photos from an Android phone to a PC over USB, verified

## Contributing

Open an [issue](../../issues) with your printer model, paper, Windows version and what `-Simulate` shows. Do not post private photos.

Questions or ideas? Ask in [Discussions](../../discussions).

## License

[PolyForm Noncommercial 1.0.0](LICENSE). Free, including for your own paid photo and video work. To sell it, offer it as a service or build it into a commercial product, ask first in an [issue](../../issues). Independent project, not affiliated with Epson, Brother or Microsoft. Use at your own risk.

The banner uses two photos from Pixabay ([main photo](https://pixabay.com/photos/photos-wall-art-prints-wall-8010156/), [thumbs-up](https://pixabay.com/photos/hand-finger-like-arm-thumbs-up-5983039/)), which stay under the [Pixabay Content License](https://pixabay.com/service/license-summary/). The sample photos in the window are from Pixabay too.
