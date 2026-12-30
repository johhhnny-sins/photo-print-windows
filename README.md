# Print Multiple Photos on One Page in Windows: Simple, Borderless, with a Preview

![Two hands holding a printed photo next to the words Print Photos](images/banner.png)

Photo Print is a small Windows tool that prints 1, 2 or 4 photos per sheet, with or without borders, on the printer you already have. You see the sheet before you print it. It does only that: there are no stickers, templates or accounts, and there is nothing to install. Your photos stay on your PC and are never changed.

<p align="center">
<a href="../../archive/refs/heads/main.zip"><img src="https://img.shields.io/badge/Download_for_Windows_%28ZIP%29-A8327D?style=for-the-badge&logo=windows&logoColor=white" alt="Download for Windows (ZIP)" height="46"></a>
&nbsp;
<a href="https://buy.stripe.com/5kQ8wQ01hbys7MVbGQ5wI01"><img src="https://img.shields.io/badge/Leave_a_tip-635BFF?style=for-the-badge&logo=stripe&logoColor=white" alt="Leave a tip" height="46"></a>
</p>

> [!NOTE]
> **Early version (0.1).** Print one sheet first and check the colours and edges before you print many.

![The window: photos on the left, the sheet in the middle, paper settings on the right](images/window.png)

## What has been tested

| Setup | Status |
|---|---|
| Epson L8050 over Wi-Fi, Windows 11 | The driver accepts all 7 paper sizes. Number and size of sheets checked in a file. **Printing on paper: not tested yet.** |
| Brother HL-1210W and Microsoft Print to PDF, Windows 11 | The same automatic checks |
| Other printers | Not tested. The list of papers and options comes from your printer's driver. |
| Windows 10 | Not tested |

## What it does

| Step | What happens |
|---|---|
| Arranges | 1, 2 or 4 photos per sheet. Photos are turned to fit the paper. |
| Fits | **Fill sheet** cuts off the edges that do not fit. **Whole photo** cuts nothing and leaves white space. |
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
| HEIC and WebP support | Optional | Only for those files: "HEIF Image Extensions" and "WebP Image Extensions" in the Microsoft Store |
| Internet connection | Only to download | |

## Quick start

![Four steps: open Start.bat, add photos, choose the paper, print](images/steps.png)

1. Extract the whole ZIP. Do not run it from inside the archive.
2. Open **Start.bat**. Windows may show a warning, because the file comes from the internet.
3. Drop your photos into the window, or press **+ Add photos**.
4. Choose the paper, the paper type and how many photos go on a sheet.
5. Look at the sheet, then press **Print**.

The window is in English, or in Romanian on a Romanian Windows.

## Command line

```powershell
git clone https://github.com/johhhnny-sins/photo-print-windows
cd photo-print-windows
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 -List
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper 4x6 -Simulate
powershell -ExecutionPolicy Bypass -File .\photo-print.ps1 "C:\Photos\Trip" -Paper A4 -PerPage 4 -Copies 2
```

The first argument is a photo, a folder or a pattern such as `"C:\Photos\*.jpg"`. You can give several.

- `-Simulate`: shows the paper, the number of sheets and any warnings, and prints nothing
- `-List`: your printers, and the papers, types and qualities of one of them
- `-Printer`: a part of the printer's name. Without it, the default printer is used.
- `-Paper`: `A4`, `Letter`, `A5`, `4x6` or `10x15`, `5x7` or `13x18`, `8x10` or `20x25`, `3.5x5` or `9x13`
- `-Type`, `-Quality`: a part of a name from `-List`. Without them, your printer's own preferences are used.
- `-PerPage`: `1`, `2` or `4`. `-Copies`: `1` to `99`.
- `-Whole`: does not cut the photo. `-Margins`: white margin instead of borderless.

## Use it with Claude Code, Codex or another AI CLI

[`AGENTS.md`](AGENTS.md) tells the agent how to print safely. Codex reads it automatically, and Claude Code loads it through `CLAUDE.md`. In any other tool, ask it to read `AGENTS.md` first.

> Read AGENTS.md. I want to print the photos from C:\Photos\Trip on 4x6 paper. Run the simulation, explain the result, and ask me before you print.

## Alternatives

| Tool | Better if you want |
|---|---|
| Windows Photos (right-click, **Print**) | One photo, without downloading anything |
| [Epson Photo+](https://www.epson.eu/en_EU/faq/KA-01495/contents) | Templates, stickers, collages, or printing on discs and ID cards with an Epson printer |

## FAQ

**How do I print 2 or 4 photos on one page in Windows?** Open **Start.bat**, drop the photos, press **2** or **4** under **Photos per sheet**, then **Print**.

**Why is a thin edge of my borderless photo missing?** Many drivers enlarge a borderless photo slightly, so that no white line is left. Use **Whole photo** or turn off **Borderless** if the edge matters.

**It cuts off part of the photo.** The paper and the photo have different shapes. Choose **Whole photo** to keep everything.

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
