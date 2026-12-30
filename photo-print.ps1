# Photo Print: add photos, see the exact sheet, print. Opens a window, or prints from the command line.
using namespace System.Windows
using namespace System.Windows.Media
using namespace System.Windows.Media.Imaging
[CmdletBinding(PositionalBinding = $false)]
param(
    [Parameter(ValueFromRemainingArguments)][string[]]$Photo,   # files, folders or wildcards; without them the window opens
    [string]$Printer, [string]$Paper, [string]$Type, [string]$Quality,
    [ValidateSet(1, 2, 4)][int]$PerPage = 1, [string]$Size,   # -Size: real size with cutting marks, for example 10x15 or 35x45
    [ValidateRange(1, 99)][int]$Copies = 1,
    [switch]$Whole, [switch]$Margins,
    [ValidateRange(50, 100)][int]$Color = 100,   # color strength in percent; 100 = unchanged
    [switch]$Simulate, [switch]$List,
    [switch]$Window,   # opens the window with the given photos instead of printing them
    [ValidateSet('on', 'off')][string]$SendTo,   # adds or removes the entry in the right-click "Send to" menu
    [string]$Title = 'Photo Print', [string]$Settings = (Join-Path $env:LOCALAPPDATA 'photo-print\settings.json'),
    [ValidateSet('en', 'ro')][string]$Lang = $(if ((Get-UICulture).TwoLetterISOLanguageName -eq 'ro') { 'ro' } else { 'en' }),
    [switch]$Test   # loads everything without opening the window (used by tests\test.ps1)
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Printing, ReachFramework

# ===== EASY TO CHANGE =====
$Papers = @(        # label, width mm, height mm, names for -Paper; only sizes the printer knows are shown
    @('A4 (21 × 29.7 cm)', 210, 297, 'A4'), @('Letter (8.5 × 11 in)', 215.9, 279.4, 'Letter'), @('A5 (14.8 × 21 cm)', 148, 210, 'A5'),
    @('10 × 15 cm (4 × 6 in)', 101.6, 152.4, '10x15', '4x6'), @('13 × 18 cm (5 × 7 in)', 127, 178, '13x18', '5x7'),
    @('20 × 25 cm (8 × 10 in)', 203.2, 254, '20x25', '8x10'), @('9 × 13 cm (3.5 × 5 in)', 89, 127, '9x13', '3.5x5')
)
$RealSizes = @(     # label, width mm, height mm, ID photo?, names for -Size
    @('10 × 15 cm (4 × 6 in)', 101.6, 152.4, $false, '10x15', '4x6'), @('13 × 18 cm (5 × 7 in)', 127, 178, $false, '13x18', '5x7'),
    @('9 × 13 cm (3.5 × 5 in)', 89, 127, $false, '9x13', '3.5x5'),
    @('ID 35 × 45 mm', 35, 45, $true, '35x45'), @('ID 51 × 51 mm (2 × 2 in)', 51, 51, $true, '51x51', '2x2')
)
$IdPrints = 8       # how many prints of each ID photo
$EdgeMm = 3         # strip at the paper edge where most printers cannot print
$MarginMm = 5       # white margin when borderless is off
$MinDpi = 150       # below this you get the "photo is small" warning
# Colors are at the top of the window, in Window.Resources.
# ==========================

$PdfSide = 3508     # long side of a PDF page in pixels: A4 at 300 dpi
$Extensions = '.jpg', '.jpeg', '.jfif', '.png', '.tif', '.tiff', '.bmp', '.gif', '.webp', '.heic', '.heif', '.avif'   # only for folders and the file dialog; files are recognised by content
$Mm = 96 / 25.4
$T = @{
    en = @{
        printer = 'Printer'; add = '+ Add files'; remove = 'Remove'; clear = 'Clear'; list = 'Chosen photos'
        paper = 'Paper'; type = 'Paper type'; quality = 'Quality'; layout = 'Photo size'; full = 'Whole sheet'; half = '2 per sheet'; quarter = '4 per sheet'; real = '{0} · {1} per sheet'; matching = 'Colors'; color = 'Strength'; fit = 'Fit'
        fill = 'Fill'; fillTip = 'Cuts off what does not fit'; whole = 'Whole photo'; wholeTip = 'Cuts nothing, leaves white space'
        borderless = 'Borderless'; copies = 'Copies'; more = 'More copies'; fewer = 'Fewer copies'; prev = 'Previous sheet'; next = 'Next sheet'
        drop = 'Drop photos or PDFs here'; dropSub = 'or press "+ Add files"'; photos = 'Photos and PDF'; moreOf = 'One more of this photo'; fewerOf = 'One less of this photo'; dragTip = 'Drag the photo to choose what is cut off'
        None = 'No correction'; Driver = 'Printer driver'; System = 'Windows (ICM)'; wColors = 'The printer does not accept this color setting.'
        idNote = 'ID photos: {0} prints of each. Only the size is set here; check the photo rules of your country.'
        needWebp = 'install "WebP Image Extensions" from the Microsoft Store'; needHeif = 'install "HEIF Image Extensions" from the Microsoft Store (and "AV1 Video Extension" for AVIF)'; needSave = 'save it as JPG, PNG or PDF first'
        sendOn = 'Added. Select photos, right-click, "Show more options", "Send to", "{0}".'; sendOff = 'Removed from the "Send to" menu.'; allFiles = 'All files'
        print = 'Print'; printN = 'Print {0}'; sheet1 = '1 sheet'; sheets = '{0} sheets'; sheetsMany = '{0} sheets'; sheetOf = 'Sheet {0} of {1}'
        sending = 'Sending...'; sent = 'Sent to the printer: {0}.'; bad = 'Cannot open: {0}'
        noPrinter = 'No printer is installed.'; noPaper = 'This printer has none of the paper sizes in the list.'
        wBorder = 'The printer cannot print borderless on this paper. The sheet will have a white margin.'
        wPaper = 'The printer refused this paper size.'; wType = 'The printer does not accept this paper type at this size.'
        wQuality = 'On this paper, the driver uses another quality: {0}.'; wDpi = 'Small for this paper ({0} dpi). It may look blurry.'
        Draft = 'Draft'; Standard = 'Standard'; Normal = 'Normal'; High = 'High'; HighQuality = 'High'; default = 'default'; margin = 'white margin'
        report = "Printer: {0}`nPaper: {1}, {2}, {3}, {4}`nPhotos: {5}, size: {6}, copies: {7}, total: {8}"
        simulated = 'Simulation: nothing was sent to the printer.'; notFound = 'Not found: {0}'; choices = '"{0}" is not available. Choose from: {1}'; warnSheet = 'Sheet {0}: {1}'
    }
    ro = @{
        printer = 'Imprimantă'; add = '+ Adaugă fișiere'; remove = 'Scoate'; clear = 'Golește'; list = 'Pozele alese'
        paper = 'Hârtie'; type = 'Tip de hârtie'; quality = 'Calitate'; layout = 'Mărimea pozelor'; full = 'Toată foaia'; half = '2 pe foaie'; quarter = '4 pe foaie'; real = '{0} · {1} pe foaie'; matching = 'Culori'; color = 'Intensitate'; fit = 'Încadrare'
        fill = 'Umple cadrul'; fillTip = 'Taie ce nu încape'; whole = 'Poza întreagă'; wholeTip = 'Nu taie nimic, rămâne alb'
        borderless = 'Fără margini'; copies = 'Copii'; more = 'Mai multe copii'; fewer = 'Mai puține copii'; prev = 'Foaia dinainte'; next = 'Foaia următoare'
        drop = 'Trage poze sau PDF aici'; dropSub = 'sau apasă „+ Adaugă fișiere”'; photos = 'Poze și PDF'; moreOf = 'Încă una din poza asta'; fewerOf = 'Una mai puțin din poza asta'; dragTip = 'Trage poza ca să alegi ce se taie'
        None = 'Fără corecție'; Driver = 'Driverul imprimantei'; System = 'Windows (ICM)'; wColors = 'Imprimanta nu acceptă reglajul de culori ales.'
        idNote = 'Poze de acte: câte {0} din fiecare. Aici se face doar mărimea; verifică regulile pentru poza de act din țara ta.'
        needWebp = 'instalează „WebP Image Extensions” din Microsoft Store'; needHeif = 'instalează „HEIF Image Extensions” din Microsoft Store (și „AV1 Video Extension” pentru AVIF)'; needSave = 'salvează-l întâi ca JPG, PNG sau PDF'
        sendOn = 'Adăugat. Selectezi pozele, clic dreapta, „Afișați mai multe opțiuni”, „Trimitere către”, „{0}”.'; sendOff = 'Scos din meniul „Trimitere către”.'; allFiles = 'Toate fișierele'
        print = 'Tipărește'; printN = 'Tipărește {0}'; sheet1 = '1 foaie'; sheets = '{0} foi'; sheetsMany = '{0} de foi'; sheetOf = 'Foaia {0} din {1}'
        sending = 'Se trimite…'; sent = 'Trimis la imprimantă: {0}.'; bad = 'Nu pot deschide: {0}'
        noPrinter = 'Nu e instalată nicio imprimantă.'; noPaper = 'Imprimanta aceasta nu are niciuna dintre hârtiile din listă.'
        wBorder = 'Imprimanta nu poate tipări fără margini pe hârtia aleasă. Foaia iese cu margine albă.'
        wPaper = 'Imprimanta a refuzat mărimea de hârtie aleasă.'; wType = 'Imprimanta nu acceptă tipul acesta de hârtie la mărimea aleasă.'
        wQuality = 'La hârtia aceasta, driverul folosește altă calitate: {0}.'; wDpi = 'Poza e mică pentru hârtia aceasta ({0} dpi). Poate ieși neclară.'
        Draft = 'Ciornă'; Standard = 'Standard'; Normal = 'Normală'; High = 'Înaltă'; HighQuality = 'Înaltă'; default = 'implicit'; margin = 'margine albă'
        report = "Imprimantă: {0}`nHârtie: {1}, {2}, {3}, {4}`nPoze: {5}, mărime: {6}, copii: {7}, total: {8}"
        simulated = 'Simulare: nu s-a trimis nimic la imprimantă.'; notFound = 'Nu există: {0}'; choices = '„{0}” nu e disponibil. Alege din: {1}'; warnSheet = 'Foaia {0}: {1}'
    }
}[$Lang]
function Get-SheetText([int]$k) { if ($k -eq 1) { $T.sheet1 } elseif ($k % 100 -ge 1 -and $k % 100 -le 19) { $T.sheets -f $k } else { $T.sheetsMany -f $k } }

# ---------- photos ----------
# $max = long side in pixels after downscaling; 0 = full resolution
function Read-Photo([string]$path, [int]$max) {
    $s = [IO.File]::OpenRead($path)
    try {
        $f = [BitmapFrame]::Create($s, 'DelayCreation, IgnoreColorProfile', 'None')
        $pw = $f.PixelWidth; $ph = $f.PixelHeight; $o = 1
        foreach ($key in '/app1/ifd/{ushort=274}', '/ifd/{ushort=274}') {
            try { $v = $f.Metadata.GetQuery($key); if ($v) { $o = [int]$v } } catch { }   # no EXIF = not rotated
        }
        $s.Position = 0
        $img = New-Object BitmapImage
        $img.BeginInit(); $img.CacheOption = 'OnLoad'; $img.StreamSource = $s
        $long = [Math]::Max($pw, $ph)
        if ($max -and $long -gt $max) { $img.DecodePixelWidth = [Math]::Max(1, [int]($pw * $max / $long)) }
        $img.EndInit()
    } finally { $s.Dispose() }
    $angle = @{ 3 = 180; 6 = 90; 8 = 270 }[$o]   # shortcut: mirrored EXIF orientations (2, 4, 5, 7) are left as they are
    if ($angle) {
        $img = New-Object TransformedBitmap $img, (New-Object RotateTransform $angle)
        if ($angle -ne 180) { $pw, $ph = $ph, $pw }
    }
    $img.Freeze()
    New-Entry $path -1 ([IO.Path]::GetFileName($path)) $img $pw $ph
}
# One entry in the list. Page = PDF page or -1, Count = how many of it, CX and CY = which part stays when the photo is cut (0.5 = the middle)
function New-Entry($path, [int]$page, $name, $img, $pw, $ph) {
    [pscustomobject]@{ Path = $path; Page = $page; Name = $name; Img = $img.PSObject.BaseObject; W = $pw; H = $ph; Count = 1; CX = 0.5; CY = 0.5 }
}

# ---------- PDF: drawn by Windows, page by page ----------
Add-Type -AssemblyName System.Runtime.WindowsRuntime
[void][Windows.Data.Pdf.PdfDocument, Windows.Data.Pdf, ContentType = WindowsRuntime]
[void][Windows.Storage.Streams.IRandomAccessStream, Windows.Storage.Streams, ContentType = WindowsRuntime]
$AsTask = [WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 }
function Open-Pdf([string]$path) {
    # Read into memory, so the file can be saved again while it is in the list
    $stream = [IO.WindowsRuntimeStreamExtensions]::AsRandomAccessStream((New-Object IO.MemoryStream (, [IO.File]::ReadAllBytes($path))))
    $m = ($AsTask | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' }).MakeGenericMethod([Windows.Data.Pdf.PdfDocument])
    $m.Invoke($null, @([Windows.Data.Pdf.PdfDocument]::LoadFromStreamAsync($stream))).GetAwaiter().GetResult()
}
function Read-PdfPage($pdf, [string]$path, [int]$nr, [int]$max) {
    $page = $pdf.GetPage($nr); $ms = New-Object IO.MemoryStream
    try {
        $k = $PdfSide / [Math]::Max($page.Size.Width, $page.Size.Height); $pw = [int]($page.Size.Width * $k); $ph = [int]($page.Size.Height * $k)
        $shrink = if ($max) { [Math]::Min(1.0, $max / $PdfSide) } else { 1.0 }
        $opt = New-Object Windows.Data.Pdf.PdfPageRenderOptions
        $opt.DestinationWidth = [Math]::Max(1, [int]($pw * $shrink)); $opt.DestinationHeight = [Math]::Max(1, [int]($ph * $shrink))
        $m = $AsTask | Where-Object { $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncAction' }
        [void]$m.Invoke($null, @($page.RenderToStreamAsync([IO.WindowsRuntimeStreamExtensions]::AsRandomAccessStream($ms), $opt))).GetAwaiter().GetResult()
        $ms.Position = 0; $img = New-Object BitmapImage
        $img.BeginInit(); $img.CacheOption = 'OnLoad'; $img.StreamSource = $ms; $img.EndInit(); $img.Freeze()
        $name = [IO.Path]::GetFileName($path); if ($pdf.PageCount -gt 1) { $name = "$($nr + 1) · $name" }
        New-Entry $path $nr $name $img $pw $ph
    } finally { $page.Dispose(); $ms.Dispose() }
}

# What the file really is, whatever its extension says
function Get-Kind([string]$path) {
    $b = New-Object byte[] 1024; $s = [IO.File]::OpenRead($path); try { $n = $s.Read($b, 0, 1024) } finally { $s.Dispose() }
    $head = [Text.Encoding]::ASCII.GetString($b, 0, $n)
    if ($head.Contains('%PDF-')) { 'pdf' } elseif ($head -cmatch '^RIFF[\s\S]{4}WEBP') { 'webp' } elseif ($head -cmatch '^[\s\S]{4}ftyp(hei|hev|mif|msf|avi)') { 'heif' } else { 'other' }
}
# A photo gives one entry, a PDF one for each page. The error says what to do.
function Open-File([string]$path, [int]$max) {
    $kind = Get-Kind $path
    try {
        if ($kind -eq 'pdf') { $pdf = Open-Pdf $path; for ($i = 0; $i -lt $pdf.PageCount; $i++) { Read-PdfPage $pdf $path $i $max } } else { Read-Photo $path $max }
    } catch { throw "$([IO.Path]::GetFileName($path)) ($(@{ webp = $T.needWebp; heif = $T.needHeif }[$kind] , $T.needSave | Where-Object { $_ } | Select-Object -First 1))" }
}
function Read-Full($entry) {
    $full = if ($entry.Page -ge 0) { Read-PdfPage (Open-Pdf $entry.Path) $entry.Path $entry.Page 0 } else { Read-Photo $entry.Path 0 }
    $full.CX = $entry.CX; $full.CY = $entry.CY; $full
}

# Less color: the black-and-white version goes over the photo, half transparent. The result is one opaque image.
function Set-Strength($img, [int]$percent) {
    if ($percent -ge 100) { return $img }
    $area = New-Object Rect 0, 0, $img.PixelWidth, $img.PixelHeight
    $v = New-Object DrawingVisual; $d = $v.RenderOpen(); $d.DrawImage($img, $area)
    $d.PushOpacity(1 - $percent / 100); $d.DrawImage((New-Object FormatConvertedBitmap $img, ([PixelFormats]::Gray8), $null, 0), $area); $d.Close()
    $r = New-Object RenderTargetBitmap $img.PixelWidth, $img.PixelHeight, 96, 96, ([PixelFormats]::Pbgra32); $r.Render($v); $r.Freeze(); $r
}

# ---------- layouts: how the photos sit on a paper ----------
function Get-Layouts($paper) {
    foreach ($x in @('full', 1, 1), @('half', 1, 2), @('quarter', 2, 2)) {
        [pscustomobject]@{ Id = $x[0]; Name = $T[$x[0]]; N = $x[1] * $x[2]; Cols = $x[1]; Rows = $x[2]; W = 0; H = 0; IsId = $false; Keys = @($x[0]) }
    }
    foreach ($s in $RealSizes) {
        # upright or on its side: whichever fits more, then whichever leaves more room for the cutting marks
        $best = foreach ($wh in @($s[1], $s[2]), @($s[2], $s[1])) {
            $c = [int][Math]::Floor(($paper.W - 2 * $EdgeMm) / $wh[0]); $q = [int][Math]::Floor(($paper.H - 2 * $EdgeMm) / $wh[1])
            [pscustomobject]@{ N = $c * $q; Cols = $c; Rows = $q; W = $wh[0]; H = $wh[1]; Room = [Math]::Min($paper.W - $c * $wh[0], $paper.H - $q * $wh[1]) }
        }
        $b = $best | Sort-Object N, Room -Descending | Select-Object -First 1
        if ($b.N -gt 0) { [pscustomobject]@{ Id = $s[4]; Name = $T.real -f $s[0], $b.N; N = $b.N; Cols = $b.Cols; Rows = $b.Rows; W = $b.W; H = $b.H; IsId = $s[3]; Keys = $s[4..9] } }
    }
}
# The list with every photo repeated as many times as asked
function Expand-Entries($entries, $layout) {
    foreach ($e in $entries) { for ($i = $e.Count * $(if ($layout.IsId) { [Math]::Min($IdPrints, $layout.N) } else { 1 }); $i -gt 0; $i--) { $e } }
}

# ---------- the sheet: one function for both the preview and the printout ----------
function New-Sheet($photos, $o) {
    $l = $o.Layout; $W = $o.Paper.W * $Mm; $H = $o.Paper.H * $Mm
    if ($l.W) {   # real size: centred, photos touch each other, so one cut separates two of them
        $m = 0; $cw = $l.W * $Mm; $ch = $l.H * $Mm; $x0 = ($W - $l.Cols * $cw) / 2; $y0 = ($H - $l.Rows * $ch) / 2
    } else {
        $m = $x0 = $y0 = $(if ($o.Borderless) { 0 } else { $MarginMm }) * $Mm
        $cw = ($W - $m * ($l.Cols + 1)) / $l.Cols; $ch = ($H - $m * ($l.Rows + 1)) / $l.Rows
    }
    $minDpi = [double]::MaxValue; $i = 0; $cells = @()
    $visual = New-Object DrawingVisual; $dc = $visual.RenderOpen()
    $dc.DrawRectangle([Brushes]::White, $null, (New-Object Rect 0, 0, $W, $H))
    foreach ($p in $photos) {
        $x = $x0 + ($i % $l.Cols) * ($cw + $m); $y = $y0 + [Math]::Floor($i / $l.Cols) * ($ch + $m); $i++
        $img = $p.Img; $iw = $img.PixelWidth; $ih = $img.PixelHeight; $shrunk = [Math]::Max($p.W, $p.H) / [Math]::Max($iw, $ih)
        # an ID photo is always upright; any other photo is turned to match the shape of its place
        $turn = if ($l.IsId) { $cw -gt $ch } else { ($iw -gt $ih) -ne ($cw -gt $ch) -and $iw -ne $ih -and $cw -ne $ch }
        if ($turn) { $img = New-Object TransformedBitmap $img, (New-Object RotateTransform 90); $iw, $ih = $ih, $iw }
        if ($o.Fill) {
            $s = [Math]::Min($iw / $cw, $ih / $ch)
            $kw = [Math]::Max(1, [Math]::Min($iw, [int]($cw * $s))); $kh = [Math]::Max(1, [Math]::Min($ih, [int]($ch * $s)))
            $fx = if ($turn) { 1 - $p.CY } else { $p.CX }; $fy = if ($turn) { $p.CX } else { $p.CY }
            $img = New-Object CroppedBitmap $img, (New-Object Int32Rect ([Math]::Floor(($iw - $kw) * $fx)), ([Math]::Floor(($ih - $kh) * $fy)), $kw, $kh)
            $r = New-Object Rect $x, $y, $cw, $ch
            $cells += [pscustomobject]@{ Photo = $p; Rect = $r; Turn = $turn; Fx = $fx; Fy = $fy; SpareX = ($iw - $kw) / $s; SpareY = ($ih - $kh) / $s }
        } else {
            $s = [Math]::Max($iw / $cw, $ih / $ch); $rw = $iw / $s; $rh = $ih / $s
            $r = New-Object Rect ($x + ($cw - $rw) / 2), ($y + ($ch - $rh) / 2), $rw, $rh
        }
        $dc.DrawImage((Set-Strength $img $o.Color), $r)
        $minDpi = [Math]::Min($minDpi, $s * $shrunk * 96)
    }
    if ($l.W) {   # cutting marks, only in the white part around the photos
        $pen = New-Object Pen ([Brushes]::Gray), (0.2 * $Mm); $edge = $EdgeMm * $Mm; $gap = 0.5 * $Mm; $len = 6 * $Mm
        $x1 = $x0 + $l.Cols * $cw; $y1 = $y0 + $l.Rows * $ch
        for ($c = 0; $c -le $l.Cols; $c++) { $x = $x0 + $c * $cw
            $dc.DrawLine($pen, (New-Object Point $x, ($y0 - $gap)), (New-Object Point $x, ([Math]::Max($edge, $y0 - $len)))); $dc.DrawLine($pen, (New-Object Point $x, ($y1 + $gap)), (New-Object Point $x, ([Math]::Min($H - $edge, $y1 + $len)))) }
        for ($c = 0; $c -le $l.Rows; $c++) { $y = $y0 + $c * $ch
            $dc.DrawLine($pen, (New-Object Point ($x0 - $gap), $y), (New-Object Point ([Math]::Max($edge, $x0 - $len)), $y)); $dc.DrawLine($pen, (New-Object Point ($x1 + $gap), $y), (New-Object Point ([Math]::Min($W - $edge, $x1 + $len)), $y)) }
    }
    $dc.Close()
    [pscustomobject]@{ Visual = $visual; Dpi = $minDpi; W = $W; H = $H; Cells = $cells }
}
# Moves the photo inside its place by dx, dy, measured on the sheet from where the drag began
function Move-Photo($cell, [double]$dx, [double]$dy) {
    $clamp = { param($v) [Math]::Max(0.0, [Math]::Min(1.0, $v)) }
    $fx = if ($cell.SpareX -gt 0.5) { & $clamp ($cell.Fx - $dx / $cell.SpareX) } else { $cell.Fx }
    $fy = if ($cell.SpareY -gt 0.5) { & $clamp ($cell.Fy - $dy / $cell.SpareY) } else { $cell.Fy }
    if ($cell.Turn) { $cell.Photo.CX = $fy; $cell.Photo.CY = 1 - $fx } else { $cell.Photo.CX = $fx; $cell.Photo.CY = $fy }
}

# ---------- printer ----------
function Get-Xml($ticket) { (New-Object IO.StreamReader($ticket.GetXmlStream())).ReadToEnd() }
function Get-Chosen([string]$xml, [string]$feature) {
    ((([xml]$xml).PrintTicket.Feature | Where-Object { $_.name -eq $feature }).Option | Select-Object -First 1).name
}
function Get-Options($cap, [string]$feature) {
    foreach ($o in ($cap.PrintCapabilities.Feature | Where-Object { $_.name -eq $feature }).Option) {
        if (-not $o.name) { continue }
        $name = ($o.Property | Where-Object { $_.name -like '*DisplayName' } | Select-Object -First 1).Value.'#text'
        $size = @{}; foreach ($sp in $o.ScoredProperty) { $size["$($sp.name)"] = $sp.Value.'#text' }
        [pscustomobject]@{ Id = $o.name; Name = $(if ($name) { $name } else { $o.name -replace '^.*:' }); W = [double]$size['psk:MediaSizeWidth'] / 1000; H = [double]$size['psk:MediaSizeHeight'] / 1000 }
    }
}

# Everything the printer can do, and what is already chosen in its Windows preferences
function Open-Printer($queue) {
    # Queues from the list come without the user's preferences; one opened by name has them (a shared printer keeps the one from the list)
    try { $queue = $server.GetPrintQueue($queue.FullName) } catch { }
    $base = if ($queue.UserPrintTicket) { $queue.UserPrintTicket } else { $queue.DefaultPrintTicket }
    $cap = [xml](New-Object IO.StreamReader($queue.GetPrintCapabilitiesAsXml())).ReadToEnd()
    $sizes = @(Get-Options $cap 'psk:PageMediaSize'); $xml = Get-Xml $base
    [pscustomobject]@{
        Queue = $queue; Cap = $cap; Base = $base
        Papers = @(foreach ($p in $Papers) {
            $m = $sizes | Where-Object { [Math]::Abs($_.W - $p[1]) -lt 1.5 -and [Math]::Abs($_.H - $p[2]) -lt 1.5 } | Select-Object -First 1
            if ($m) { [pscustomobject]@{ Id = $m.Id; Name = $p[0]; W = $m.W; H = $m.H; Keys = $p[3..9] } }
        })
        Types = @(Get-Options $cap 'psk:PageMediaType')
        Qualities = @(Get-Options $cap 'psk:PageOutputQuality' | Where-Object { $_.Id -notlike '*AdvancedSetting' } | ForEach-Object {
            $short = $_.Id -replace '^.*:'; if ($T.ContainsKey($short)) { $_.Name = $T[$short] }; $_ })
        Matchings = @(Get-Options $cap 'psk:PageColorManagement' | Where-Object { $_.Id -match ':(None|Driver|System)$' } | ForEach-Object { $_.Name = $T[($_.Id -replace '^.*:')]; $_ })
        CanBorderless = [bool](Get-Options $cap 'psk:PageBorderless' | Where-Object Id -eq 'psk:Borderless')
        Paper = Get-Chosen $xml 'psk:PageMediaSize'; Type = Get-Chosen $xml 'psk:PageMediaType'; Quality = Get-Chosen $xml 'psk:PageOutputQuality'; Matching = Get-Chosen $xml 'psk:PageColorManagement'
    }
}
function Get-ById($items, [string]$id) { $hit = @($items | Where-Object { $_.Id -eq $id }); if ($hit) { $hit[0] } else { @($items)[0] } }

# Asks the driver for the chosen options and returns what it really accepted
function Get-Ticket($p, $o) {
    $esc = { param($t) [Security.SecurityElement]::Escape($t) }
    $ns = ($p.Cap.DocumentElement.Attributes | Where-Object { $_.Name -like 'xmlns:*' } | ForEach-Object { "$($_.Name)=`"$(& $esc $_.Value)`"" }) -join ' '
    $size = ('psk:MediaSizeWidth', $o.Paper.W), ('psk:MediaSizeHeight', $o.Paper.H) | ForEach-Object {
        "<psf:ScoredProperty name=`"$($_[0])`"><psf:Value xsi:type=`"xsd:integer`">$([int]($_[1] * 1000))</psf:Value></psf:ScoredProperty>" }
    $x = "<psf:PrintTicket $ns version=`"1`"><psf:Feature name=`"psk:PageMediaSize`"><psf:Option name=`"$(& $esc $o.Paper.Id)`">$size</psf:Option></psf:Feature>"
    $want = [ordered]@{ 'psk:PageMediaType' = $o.Type.Id; 'psk:PageOutputQuality' = $o.Quality.Id; 'psk:PageOrientation' = 'psk:Portrait'; 'psk:PageColorManagement' = $o.Matching.Id }
    if ($p.CanBorderless) { $want['psk:PageBorderless'] = if ($o.Borderless) { 'psk:Borderless' } else { 'psk:None' } }
    if ($o.Layout.W -and $p.CanBorderless) { $want['psk:PageBorderless'] = 'psk:None' }   # borderless enlarges the sheet, so sizes would be wrong
    foreach ($k in $want.Keys) { if ($want[$k]) { $x += "<psf:Feature name=`"$k`"><psf:Option name=`"$(& $esc $want[$k])`"/></psf:Feature>" } }
    # Copies are sent as repeated sheets, so the ticket always asks for one.
    $x += '<psf:ParameterInit name="psk:JobCopiesAllDocuments"><psf:Value xsi:type="xsd:integer">1</psf:Value></psf:ParameterInit></psf:PrintTicket>'
    $asked = New-Object System.Printing.PrintTicket (New-Object IO.MemoryStream (, [Text.Encoding]::UTF8.GetBytes($x)))
    $ok = $p.Queue.MergeAndValidatePrintTicket($p.Base, $asked).ValidatedPrintTicket
    $xml = Get-Xml $ok; $warn = @()
    $borderless = (Get-Chosen $xml 'psk:PageBorderless') -eq 'psk:Borderless'
    if ($o.Borderless -and -not $borderless -and -not $o.Layout.W) { $warn += $T.wBorder }
    if ((Get-Chosen $xml 'psk:PageMediaSize') -ne $o.Paper.Id) { $warn += $T.wPaper }
    if ($o.Type -and (Get-Chosen $xml 'psk:PageMediaType') -ne $o.Type.Id) { $warn += $T.wType }
    if ($o.Matching -and (Get-Chosen $xml 'psk:PageColorManagement') -ne $o.Matching.Id) { $warn += $T.wColors }
    $q = Get-Chosen $xml 'psk:PageOutputQuality'
    if ($o.Quality -and $q -ne $o.Quality.Id) { $other = @($p.Qualities | Where-Object Id -eq $q); $warn += $T.wQuality -f $(if ($other) { $other[0].Name } else { $q -replace '^.*:' }) }
    [pscustomobject]@{ Ticket = $ok; Borderless = $borderless; Warnings = $warn }
}

function Write-Sheets($writer, $ticket, $entries, $o, [int]$copies) {
    $batch = $writer.CreateVisualsCollator($ticket, $ticket); $batch.BeginBatchWrite(); $all = @(Expand-Entries $entries $o.Layout); $n = $o.Layout.N; $open = @{}
    try {
        # shortcut: copies are repeated sheets, sent on the window's thread; move to the background if you print dozens at once
        for ($c = 0; $c -lt $copies; $c++) {
            for ($i = 0; $i -lt $all.Count; $i += $n) {
                $these = @($all | Select-Object -Skip $i -First $n); $before = $open; $open = @{}   # keeps only the photos of the last sheet in memory
                $full = @(foreach ($e in $these) { $k = "$($e.Path)|$($e.Page)|$($e.CX)|$($e.CY)"; if (-not $open[$k]) { $open[$k] = if ($before[$k]) { $before[$k] } else { Read-Full $e } }; $open[$k] })
                $batch.Write((New-Sheet $full $o).Visual, $ticket)
            }
        }
    } catch { $batch.Cancel(); throw }
    $batch.EndBatchWrite()
}
function Send-ToPrinter($p, $ticket, $entries, $o, [int]$copies) {
    $p.Queue.CurrentJobSettings.Description = $Title
    Write-Sheets ([System.Printing.PrintQueue]::CreateXpsDocumentWriter($p.Queue)) $ticket $entries $o $copies
}

$server = New-Object System.Printing.LocalPrintServer
$Queues = @($server.GetPrintQueues([System.Printing.EnumeratedPrintQueueTypes[]]('Local', 'Connections')))
$DefaultQueue = try { [System.Printing.LocalPrintServer]::GetDefaultPrintQueue().FullName } catch { $null }   # no default printer is fine

# ---------- command line ----------
function Select-Option($items, [string]$want, [scriptblock]$match, $default) {
    if (-not $want) { return $default }
    $hit = @($items | Where-Object $match)
    if (-not $hit) { throw ($T.choices -f $want, (($items | ForEach-Object { if ($_.Keys) { $_.Keys[0] } elseif ($_.FullName) { $_.FullName } else { $_.Name } }) -join ', ')) }
    $hit[0]
}
function Resolve-Photos([string[]]$items) {
    foreach ($i in $items) {
        $found = if (Test-Path -LiteralPath $i -PathType Leaf) { Get-Item -LiteralPath $i }
        elseif (Test-Path -LiteralPath $i -PathType Container) { Get-ChildItem -LiteralPath $i -File | Where-Object { $_.Extension -in $Extensions } | Sort-Object Name }
        else { Get-ChildItem -Path $i -File -ErrorAction SilentlyContinue | Where-Object { $_.Extension -in $Extensions } | Sort-Object Name }
        if (-not $found) { throw ($T.notFound -f $i) }
        $found.FullName
    }
}
function Invoke-CommandLine {
    if (-not $Queues) { throw $T.noPrinter }
    $q = Select-Option $Queues $Printer { $_.FullName -like "*$Printer*" } (@($Queues | Where-Object FullName -eq $DefaultQueue) + $Queues)[0]
    $p = Open-Printer $q
    if ($List) {
        foreach ($x in $Queues) { "$(if ($x.FullName -eq $q.FullName) { '*' } else { ' ' }) $($x.FullName)" }
        "`n-Paper:   $(($p.Papers | ForEach-Object { $_.Keys[0] }) -join ', ')`n-Type:    $($p.Types.Name -join ', ')`n-Quality: $($p.Qualities.Name -join ', ')`n-Size:    $(($RealSizes | ForEach-Object { $_[4] }) -join ', ')"
        return
    }
    if (-not $p.Papers) { throw $T.noPaper }
    $sheetPaper = Select-Option $p.Papers $Paper { $_.Keys -contains $Paper } (Get-ById $p.Papers $p.Paper)
    $layouts = @(Get-Layouts $sheetPaper)
    $o = [pscustomobject]@{
        Paper = $sheetPaper; Color = $Color; Matching = Get-ById $p.Matchings $p.Matching
        Layout = Select-Option $layouts $Size { $_.Keys -contains $Size } (Get-ById $layouts @{ 1 = 'full'; 2 = 'half'; 4 = 'quarter' }[$PerPage])
        Type = Select-Option $p.Types $Type { $_.Name -like "*$Type*" } (Get-ById $p.Types $p.Type)
        Quality = Select-Option $p.Qualities $Quality { $_.Name -like "*$Quality*" -or $_.Id -like "*:$Quality*" } (Get-ById $p.Qualities $p.Quality)
        Borderless = $p.CanBorderless -and -not $Margins -and -not $Size; Fill = -not $Whole
    }
    $t2 = Get-Ticket $p $o; $o.Borderless = $t2.Borderless
    $entries = @(foreach ($f in Resolve-Photos $Photo) { try { Open-File $f 1600 } catch { throw ($T.bad -f $_.Exception.Message) } })   # opens everything first, so a bad file stops here and not halfway through printing
    $all = @(Expand-Entries $entries $o.Layout); $warn = @($t2.Warnings); $sheet = 0
    if ($o.Layout.IsId) { $warn += $T.idNote -f [Math]::Min($IdPrints, $o.Layout.N) }
    for ($i = 0; $i -lt $all.Count; $i += $o.Layout.N) {
        $sheet++; $dpi = (New-Sheet @($all | Select-Object -Skip $i -First $o.Layout.N) $o).Dpi; if ($dpi -lt $MinDpi) { $warn += $T.warnSheet -f $sheet, ($T.wDpi -f [int]$dpi) }
    }
    $total = Get-SheetText ($sheet * $Copies)
    $T.report -f $q.FullName, $o.Paper.Keys[0], $(if ($o.Type) { $o.Type.Name } else { $T.default }), $(if ($o.Quality) { $o.Quality.Name } else { $T.default }), $(if ($o.Borderless) { $T.borderless } else { $T.margin }), $entries.Count, $o.Layout.Name, $Copies, $total
    $warn | ForEach-Object { "! $_" }
    if ($Simulate) { $T.simulated; return }
    Send-ToPrinter $p $t2.Ticket $entries $o $Copies
    $T.sent -f $total
}
if ($SendTo -and -not $Test) {
    $link = Join-Path ([Environment]::GetFolderPath('SendTo')) "$Title.lnk"
    if ($SendTo -eq 'off') { Remove-Item -LiteralPath $link -ErrorAction SilentlyContinue; $T.sendOff; exit 0 }
    $s = (New-Object -ComObject WScript.Shell).CreateShortcut($link)
    $s.TargetPath = "$PSHOME\powershell.exe"; $s.WindowStyle = 7; $s.IconLocation = "$env:WINDIR\System32\imageres.dll,46"
    $s.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$PSCommandPath`" -Window"
    $s.Save(); $T.sendOn -f $Title; exit 0
}
if (($Photo -or $List -or $Simulate) -and -not $Window -and -not $Test) {
    try { if (-not $Photo -and -not $List) { throw ($T.notFound -f '-Photo') }; Invoke-CommandLine; exit 0 } catch { [Console]::Error.WriteLine($_.Exception.Message); exit 1 }
}

# ---------- window ----------
$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Width="1200" Height="780" MinWidth="860" MinHeight="620" WindowStartupLocation="CenterScreen"
        Background="#F0F1F3" FontFamily="Segoe UI" FontSize="13" Foreground="#333333" AllowDrop="True" UseLayoutRounding="True">
  <Window.Resources>
    <SolidColorBrush x:Key="Accent" Color="#2B66AE"/>
    <SolidColorBrush x:Key="AccentLight" Color="#E3EDF8"/>
    <SolidColorBrush x:Key="Line" Color="#D5D9DF"/>
    <Style x:Key="Label" TargetType="TextBlock"><Setter Property="FontWeight" Value="SemiBold"/><Setter Property="Margin" Value="0,14,0,5"/></Style>
    <Style TargetType="ComboBox">
      <Setter Property="Height" Value="32"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="ItemTemplate"><Setter.Value><DataTemplate><TextBlock Text="{Binding Name}" TextTrimming="CharacterEllipsis"/></DataTemplate></Setter.Value></Setter>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ComboBox"><Grid>
        <ToggleButton Focusable="False" ClickMode="Press" IsChecked="{Binding IsDropDownOpen, Mode=TwoWay, RelativeSource={RelativeSource TemplatedParent}}">
          <ToggleButton.Template><ControlTemplate TargetType="ToggleButton">
            <Border x:Name="b" Background="White" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="4">
              <Path Data="M0,0 L8,0 L4,5 Z" Fill="{StaticResource Accent}" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,10,0"/></Border>
            <ControlTemplate.Triggers><Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="{StaticResource Accent}"/></Trigger></ControlTemplate.Triggers>
          </ControlTemplate></ToggleButton.Template>
        </ToggleButton>
        <Border x:Name="focus" BorderThickness="1" CornerRadius="4" IsHitTestVisible="False"/>
        <ContentPresenter Content="{TemplateBinding SelectionBoxItem}" ContentTemplate="{TemplateBinding SelectionBoxItemTemplate}" IsHitTestVisible="False" VerticalAlignment="Center" Margin="10,0,26,0"/>
        <Popup x:Name="PART_Popup" IsOpen="{TemplateBinding IsDropDownOpen}" Placement="Bottom" AllowsTransparency="True" Focusable="False">
          <Border Background="White" BorderBrush="{StaticResource Line}" BorderThickness="1" CornerRadius="4" MinWidth="{TemplateBinding ActualWidth}" MaxHeight="{TemplateBinding MaxDropDownHeight}">
            <ScrollViewer VerticalScrollBarVisibility="Auto"><ItemsPresenter/></ScrollViewer></Border>
        </Popup></Grid>
        <ControlTemplate.Triggers>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="focus" Property="BorderBrush" Value="#111111"/></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
        </ControlTemplate.Triggers>
      </ControlTemplate></Setter.Value></Setter>
    </Style>
    <ControlTemplate x:Key="Rounded" TargetType="ButtonBase">
      <Border x:Name="b" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1" CornerRadius="8" Padding="{TemplateBinding Padding}">
        <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
      </Border>
      <ControlTemplate.Triggers>
        <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="{StaticResource Accent}"/></Trigger>
        <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="b" Property="BorderBrush" Value="#111111"/></Trigger>
        <Trigger Property="ToggleButton.IsChecked" Value="True">
          <Setter TargetName="b" Property="Background" Value="{StaticResource AccentLight}"/><Setter TargetName="b" Property="BorderBrush" Value="{StaticResource Accent}"/>
        </Trigger>
        <Trigger Property="IsEnabled" Value="False"><Setter Property="Opacity" Value="0.45"/></Trigger>
      </ControlTemplate.Triggers>
    </ControlTemplate>
    <Style TargetType="Button">
      <Setter Property="Template" Value="{StaticResource Rounded}"/><Setter Property="Background" Value="White"/><Setter Property="BorderBrush" Value="{StaticResource Line}"/>
      <Setter Property="Height" Value="32"/><Setter Property="Padding" Value="10,0"/><Setter Property="Cursor" Value="Hand"/>
    </Style>
    <Style TargetType="RadioButton">
      <Setter Property="Template" Value="{StaticResource Rounded}"/><Setter Property="Background" Value="White"/><Setter Property="BorderBrush" Value="{StaticResource Line}"/>
      <Setter Property="Height" Value="34"/><Setter Property="Margin" Value="0,0,6,0"/><Setter Property="Cursor" Value="Hand"/>
    </Style>
  </Window.Resources>
  <DockPanel>
    <Border DockPanel.Dock="Top" Background="White" BorderBrush="{StaticResource Line}" BorderThickness="0,0,0,1" Padding="14,9">
      <StackPanel Orientation="Horizontal">
        <TextBlock Text="[[printer]]" VerticalAlignment="Center" Margin="0,0,10,0"/>
        <ComboBox x:Name="Printer" Width="280" AutomationProperties.Name="[[printer]]"/>
      </StackPanel>
    </Border>

    <Border DockPanel.Dock="Left" Width="196" Background="White" BorderBrush="{StaticResource Line}" BorderThickness="0,0,1,0" Padding="12">
      <DockPanel>
        <Button x:Name="Add" DockPanel.Dock="Top" Content="[[add]]" Margin="0,0,0,10"/>
        <UniformGrid DockPanel.Dock="Bottom" Columns="2" Margin="0,10,0,0">
          <Button x:Name="Remove" Content="[[remove]]" Margin="0,0,3,0"/><Button x:Name="Clear" Content="[[clear]]" Margin="3,0,0,0"/>
        </UniformGrid>
        <ListBox x:Name="Photos" BorderThickness="0" ScrollViewer.HorizontalScrollBarVisibility="Disabled" HorizontalContentAlignment="Stretch" AutomationProperties.Name="[[list]]">
          <ListBox.ItemTemplate><DataTemplate>
            <StackPanel Margin="2,5">
              <Image Source="{Binding Img}" Height="96" Stretch="Uniform"/>
              <TextBlock Text="{Binding Name}" TextTrimming="CharacterEllipsis" FontSize="11" HorizontalAlignment="Center" Margin="0,4,0,3"/>
              <StackPanel Orientation="Horizontal" HorizontalAlignment="Center">
                <Button Tag="-1" Content="−" Width="26" Height="24" Padding="0" AutomationProperties.Name="[[fewerOf]]" ToolTip="[[fewerOf]]"/>
                <TextBlock Text="{Binding Count}" Width="28" TextAlignment="Center" VerticalAlignment="Center"/>
                <Button Tag="1" Content="+" Width="26" Height="24" Padding="0" AutomationProperties.Name="[[moreOf]]" ToolTip="[[moreOf]]"/>
              </StackPanel>
            </StackPanel>
          </DataTemplate></ListBox.ItemTemplate>
        </ListBox>
      </DockPanel>
    </Border>

    <Border DockPanel.Dock="Right" Width="300" Background="White" BorderBrush="{StaticResource Line}" BorderThickness="1,0,0,0" Padding="16,2,16,16">
      <DockPanel>
        <Button x:Name="Print" DockPanel.Dock="Bottom" Height="46" FontSize="15" FontWeight="SemiBold" Foreground="White" Background="{StaticResource Accent}" BorderBrush="{StaticResource Accent}"/>
        <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel>
          <TextBlock Text="[[paper]]" Style="{StaticResource Label}"/><ComboBox x:Name="Paper" AutomationProperties.Name="[[paper]]"/>
          <TextBlock Text="[[type]]" Style="{StaticResource Label}"/><ComboBox x:Name="Type" AutomationProperties.Name="[[type]]"/>
          <TextBlock Text="[[quality]]" Style="{StaticResource Label}"/><ComboBox x:Name="Quality" AutomationProperties.Name="[[quality]]"/>
          <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="1.6*"/><ColumnDefinition Width="8"/><ColumnDefinition/></Grid.ColumnDefinitions>
            <StackPanel><TextBlock Text="[[matching]]" Style="{StaticResource Label}"/><ComboBox x:Name="Matching" AutomationProperties.Name="[[matching]]"/></StackPanel>
            <StackPanel Grid.Column="2"><TextBlock Text="[[color]]" Style="{StaticResource Label}"/><ComboBox x:Name="Color" AutomationProperties.Name="[[color]]"/></StackPanel>
          </Grid>
          <TextBlock Text="[[layout]]" Style="{StaticResource Label}"/><ComboBox x:Name="Layout" AutomationProperties.Name="[[layout]]"/>
          <TextBlock Text="[[fit]]" Style="{StaticResource Label}"/>
          <UniformGrid Columns="2" Margin="0,0,-6,0">
            <RadioButton x:Name="Fill" GroupName="F" Content="[[fill]]" ToolTip="[[fillTip]]"/><RadioButton x:Name="Whole" GroupName="F" Content="[[whole]]" ToolTip="[[wholeTip]]"/>
          </UniformGrid>
          <CheckBox x:Name="Borderless" Content="[[borderless]]" Margin="0,16,0,0" VerticalContentAlignment="Center"/>
          <DockPanel Margin="0,16,0,0" LastChildFill="False">
            <TextBlock Text="[[copies]]" FontWeight="SemiBold" VerticalAlignment="Center"/>
            <Button x:Name="More" DockPanel.Dock="Right" Content="+" Width="32" AutomationProperties.Name="[[more]]"/>
            <TextBlock x:Name="Copies" DockPanel.Dock="Right" Text="1" Width="40" TextAlignment="Center" VerticalAlignment="Center" FontSize="15"/>
            <Button x:Name="Fewer" DockPanel.Dock="Right" Content="−" Width="32" AutomationProperties.Name="[[fewer]]"/>
          </DockPanel>
          <TextBlock x:Name="Message" TextWrapping="Wrap" Foreground="#9A4B00" Margin="0,14,0,10"/>
        </StackPanel></ScrollViewer>
      </DockPanel>
    </Border>

    <DockPanel Margin="24,20">
      <StackPanel x:Name="Nav" DockPanel.Dock="Bottom" Orientation="Horizontal" HorizontalAlignment="Center" Margin="0,14,0,0">
        <Button x:Name="Prev" Content="‹" Width="36" AutomationProperties.Name="[[prev]]"/>
        <TextBlock x:Name="SheetOf" VerticalAlignment="Center" TextAlignment="Center" MinWidth="120"/>
        <Button x:Name="Next" Content="›" Width="36" AutomationProperties.Name="[[next]]"/>
      </StackPanel>
      <Grid>
        <Viewbox x:Name="Frame" Stretch="Uniform"><Border Background="White" Margin="24">
          <Border.Effect><DropShadowEffect Color="#8FA3BF" BlurRadius="40" ShadowDepth="8" Opacity="0.55"/></Border.Effect>
          <Image x:Name="Preview" Stretch="None"/>
        </Border></Viewbox>
        <Border x:Name="Empty" Background="White" CornerRadius="16" Width="340" Height="170" VerticalAlignment="Center" HorizontalAlignment="Center">
          <StackPanel VerticalAlignment="Center"><TextBlock Text="[[drop]]" FontSize="20" HorizontalAlignment="Center"/>
            <TextBlock Text="[[dropSub]]" Foreground="#666666" HorizontalAlignment="Center" Margin="0,8,0,0"/></StackPanel>
        </Border>
      </Grid>
    </DockPanel>
  </DockPanel>
</Window>
'@
foreach ($k in $T.Keys) { $xaml = $xaml.Replace("[[$k]]", [Security.SecurityElement]::Escape($T[$k])) }
$w = [Markup.XamlReader]::Parse($xaml); $w.Title = $Title
$ui = @{}; [regex]::Matches($xaml, 'x:Name="([A-Z]\w+)"') | ForEach-Object { $n = $_.Groups[1].Value; if ($n -ne 'PART_Popup') { $ui[$n] = $w.FindName($n) } }

$Album = New-Object System.Collections.ObjectModel.ObservableCollection[object]
$ui.Photos.ItemsSource = $Album
$script:Page = 0; $script:Count = 1; $script:Loading = $true; $script:Current = $null; $script:Ticket = $null; $script:Cells = @(); $script:Drag = $null

function Get-UiOptions {
    [pscustomobject]@{
        Paper = $ui.Paper.SelectedItem; Type = $ui.Type.SelectedItem; Quality = $ui.Quality.SelectedItem
        Borderless = $ui.Borderless.IsEnabled -and [bool]$ui.Borderless.IsChecked; Fill = [bool]$ui.Fill.IsChecked
        Layout = $ui.Layout.SelectedItem; Color = $ui.Color.SelectedItem.Id; Matching = $ui.Matching.SelectedItem
    }
}
function Set-Layouts([string]$id) {
    $before = $script:Loading; $script:Loading = $true
    $ui.Layout.ItemsSource = @(if ($ui.Paper.SelectedItem) { Get-Layouts $ui.Paper.SelectedItem }); $ui.Layout.SelectedItem = Get-ById $ui.Layout.ItemsSource $id
    $script:Loading = $before
}
function Set-Printer($saved) {
    $script:Loading = $true
    $script:Current = $p = Open-Printer $ui.Printer.SelectedItem.Queue
    foreach ($x in @('Paper', $p.Papers), @('Type', $p.Types), @('Quality', $p.Qualities), @('Matching', $p.Matchings)) {
        $c = $ui[$x[0]]; $c.ItemsSource = @($x[1]); $c.IsEnabled = $c.Items.Count -gt 0
        $c.SelectedItem = Get-ById $x[1] $(if ($saved.($x[0])) { $saved.($x[0]) } else { $p.($x[0]) })
    }
    Set-Layouts $(if ($saved.Layout) { $saved.Layout } else { $ui.Layout.SelectedItem.Id })
    $script:Loading = $false
}
function Add-Photos([string[]]$paths) {
    $files = foreach ($f in $paths) { if (Test-Path -LiteralPath $f -PathType Container) { Get-ChildItem -LiteralPath $f -File | Where-Object { $_.Extension -in $Extensions } | Sort-Object Name | ForEach-Object FullName } else { $f } }
    $bad = @(foreach ($f in $files) { try { $new = @(Open-File $f 1600); foreach ($x in $new) { $Album.Add($x) } } catch { $_.Exception.Message } })   # a PDF comes in whole or not at all
    Update-Window
    if ($bad) { $ui.Message.Text = $T.bad -f ($bad -join "`n") }
}
function Get-Sheets { , @(Expand-Entries $Album $ui.Layout.SelectedItem) }

function Update-Window {
    if ($script:Loading) { return }
    $o = Get-UiOptions; $any = $Album.Count -gt 0
    $total = if ($o.Layout) { [int][Math]::Ceiling((Get-Sheets).Count / $o.Layout.N) } else { 0 }
    $script:Page = [Math]::Max(0, [Math]::Min($script:Page, $total - 1))
    $ui.Copies.Text = "$($script:Count)"; $ui.Fewer.IsEnabled = $script:Count -gt 1
    $ui.Empty.Visibility = if ($any) { 'Collapsed' } else { 'Visible' }
    $ui.Frame.Visibility = $ui.Nav.Visibility = if ($any) { 'Visible' } else { 'Collapsed' }
    $ui.Remove.IsEnabled = $ui.Clear.IsEnabled = $any
    $ui.Print.IsEnabled = $any -and $o.Paper
    $ui.Print.Content = if ($total) { $T.printN -f (Get-SheetText ($total * $script:Count)) } else { $T.print }
    if (-not $o.Paper) { $ui.Frame.Visibility = 'Collapsed'; $ui.Message.Text = $T.noPaper; return }
    $ui.Borderless.IsEnabled = $script:Current.CanBorderless -and -not $o.Layout.W
    $script:Ticket = Get-Ticket $script:Current (Get-UiOptions); $warn = @($script:Ticket.Warnings)
    if ($o.Layout.IsId) { $warn += $T.idNote -f [Math]::Min($IdPrints, $o.Layout.N) }
    if ($any) {
        $dpi = Update-Preview
        $ui.SheetOf.Text = $T.sheetOf -f ($script:Page + 1), $total
        $ui.Prev.IsEnabled = $script:Page -gt 0; $ui.Next.IsEnabled = $script:Page -lt $total - 1
        if ($dpi -lt $MinDpi) { $warn += $T.wDpi -f [int]$dpi }
    }
    $ui.Message.Text = $warn -join "`n`n"
}
# Draws the current sheet; alone while a photo is dragged, so it stays quick
function Update-Preview {
    $o = Get-UiOptions; $o.Borderless = $script:Ticket.Borderless
    $these = @((Get-Sheets) | Select-Object -Skip ($script:Page * $o.Layout.N) -First $o.Layout.N)
    $sheet = New-Sheet $these $o; $script:Cells = $sheet.Cells
    $rt = New-Object RenderTargetBitmap ([int]($sheet.W * 1.5)), ([int]($sheet.H * 1.5)), 144, 144, ([PixelFormats]::Pbgra32)
    $rt.Render($sheet.Visual)
    $ui.Preview.Source = $rt
    # One landscape photo: turn the sheet on screen, so you see it upright
    $sideways = $o.Layout.N -eq 1 -and $these[0].W -gt $these[0].H
    $ui.Preview.LayoutTransform = New-Object RotateTransform $(if ($sideways) { -90 } else { 0 })
    $ui.Preview.Cursor = if ($sheet.Cells | Where-Object { $_.SpareX -gt 0.5 -or $_.SpareY -gt 0.5 }) { 'SizeAll' } else { $null }
    $ui.Preview.ToolTip = if ($ui.Preview.Cursor) { $T.dragTip } else { $null }
    $sheet.Dpi
}
function Save-Settings {
    $o = Get-UiOptions; if (-not $o.Paper) { return }
    [void](New-Item -ItemType Directory -Force (Split-Path $Settings))
    [ordered]@{ Printer = $script:Current.Queue.FullName; Paper = $o.Paper.Id; Type = $o.Type.Id; Quality = $o.Quality.Id
        Matching = $o.Matching.Id; Color = $o.Color; Layout = $o.Layout.Id; Fill = $o.Fill; Borderless = [bool]$ui.Borderless.IsChecked } | ConvertTo-Json | Set-Content -LiteralPath $Settings -Encoding UTF8
}

$ui.Add.add_Click({
    $d = New-Object Microsoft.Win32.OpenFileDialog
    $d.Multiselect = $true; $d.Filter = "$($T.photos)|$(($Extensions + '.pdf' | ForEach-Object { "*$_" }) -join ';')|$($T.allFiles)|*.*"
    if ($d.ShowDialog($w)) { Add-Photos $d.FileNames }
})
$w.add_DragOver({ $_.Effects = if ($_.Data.GetDataPresent('FileDrop')) { 'Copy' } else { 'None' }; $_.Handled = $true })
$w.add_Drop({ if ($_.Data.GetDataPresent('FileDrop')) { Add-Photos $_.Data.GetData('FileDrop') } })
$remove = { if ($ui.Photos.SelectedIndex -ge 0) { $Album.RemoveAt($ui.Photos.SelectedIndex) } elseif ($Album.Count) { [void]$Album.Remove((Get-Sheets)[$script:Page * $ui.Layout.SelectedItem.N]) }; Update-Window }
$ui.Remove.add_Click($remove)
$ui.Photos.add_KeyDown({ if ($_.Key -eq 'Delete') { & $remove } })
$ui.Clear.add_Click({ $Album.Clear(); Update-Window })
$ui.Photos.add_SelectionChanged({ if ($ui.Photos.SelectedIndex -ge 0) {
    $before = @(Expand-Entries @($Album | Select-Object -First $ui.Photos.SelectedIndex) $ui.Layout.SelectedItem).Count
    $script:Page = [int][Math]::Floor($before / $ui.Layout.SelectedItem.N); Update-Window } })
# the - and + under each photo
$ui.Photos.AddHandler([Controls.Primitives.ButtonBase]::ClickEvent, [RoutedEventHandler] { param($s, $e)
    $b = $e.OriginalSource; if ($b.Tag) { $x = $b.DataContext; $x.Count = [Math]::Max(1, [Math]::Min(99, $x.Count + [int]$b.Tag)); $ui.Photos.Items.Refresh(); Update-Window } })
# dragging the photo inside its place
$ui.Preview.add_MouseLeftButtonDown({
    $at = $_.GetPosition($ui.Preview); $hit = @($script:Cells | Where-Object { $_.Rect.Contains($at) })
    if ($hit) { $script:Drag = @{ Cell = $hit[0]; X = $at.X; Y = $at.Y }; [void]$ui.Preview.CaptureMouse() }
})
$ui.Preview.add_MouseMove({ if ($script:Drag) { $at = $_.GetPosition($ui.Preview); Move-Photo $script:Drag.Cell ($at.X - $script:Drag.X) ($at.Y - $script:Drag.Y); [void](Update-Preview) } })
$ui.Preview.add_MouseLeftButtonUp({ $ui.Preview.ReleaseMouseCapture() })
$ui.Preview.add_LostMouseCapture({ $script:Drag = $null })
$ui.Prev.add_Click({ $script:Page--; $ui.Photos.SelectedIndex = -1; Update-Window })
$ui.Next.add_Click({ $script:Page++; $ui.Photos.SelectedIndex = -1; Update-Window })
$ui.Fewer.add_Click({ $script:Count = [Math]::Max(1, $script:Count - 1); Update-Window })
$ui.More.add_Click({ $script:Count = [Math]::Min(99, $script:Count + 1); Update-Window })
$ui.Paper.add_SelectionChanged({ if (-not $script:Loading) { Set-Layouts $ui.Layout.SelectedItem.Id; Update-Window } })
foreach ($c in 'Type', 'Quality', 'Matching', 'Color', 'Layout') { $ui[$c].add_SelectionChanged({ Update-Window }) }
foreach ($c in 'Fill', 'Whole', 'Borderless') { $ui[$c].add_Click({ Update-Window }) }
$ui.Printer.add_SelectionChanged({ if (-not $script:Loading) { Set-Printer $null; Update-Window } })
$ui.Print.add_Click({
    $ui.Print.IsEnabled = $false; $ui.Print.Content = $T.sending; $w.Cursor = 'Wait'
    $w.Dispatcher.Invoke([Action] { }, 'Render')
    try {
        $o = Get-UiOptions; $t2 = Get-Ticket $script:Current $o; $o.Borderless = $t2.Borderless
        Send-ToPrinter $script:Current $t2.Ticket $Album $o $script:Count
        Save-Settings; $done = $T.sent -f (Get-SheetText ([int][Math]::Ceiling((Get-Sheets).Count / $o.Layout.N) * $script:Count))
    } finally { $w.Cursor = $null; Update-Window }
    $ui.Message.Text = $done
})
$w.add_Closing({ Save-Settings })
$w.Dispatcher.add_UnhandledException({
    $e = $_.Exception; while ($e.InnerException) { $e = $e.InnerException }
    [void][MessageBox]::Show($w, $e.Message, $Title, 'OK', 'Warning'); $_.Handled = $true
})

if (-not $Queues) { [void][MessageBox]::Show($T.noPrinter, $Title); return }
$saved = $null
if (-not $Test -and (Test-Path -LiteralPath $Settings)) { try { $saved = Get-Content -LiteralPath $Settings -Raw -Encoding UTF8 | ConvertFrom-Json } catch { } }   # broken settings = start fresh
$ui.Printer.ItemsSource = @($Queues | ForEach-Object { [pscustomobject]@{ Name = $_.FullName; Queue = $_ } })
$items = @($ui.Printer.ItemsSource)
$ui.Printer.SelectedItem = (@($items | Where-Object Name -eq $saved.Printer) + @($items | Where-Object Name -eq $DefaultQueue) + $items)[0]
$ui.Color.ItemsSource = @(100, 95, 90, 85, 80, 75, 70 + $Color + $saved.Color | Where-Object { $_ } | Sort-Object -Unique -Descending | ForEach-Object { [pscustomobject]@{ Id = [int]$_; Name = "$_%" } })
$ui.Color.SelectedItem = Get-ById $ui.Color.ItemsSource $(if ($saved.Color) { $saved.Color } else { $Color })
$(if ($saved.Fill -eq $false) { $ui.Whole } else { $ui.Fill }).IsChecked = $true
$ui.Borderless.IsChecked = $saved.Borderless -ne $false
Set-Printer $saved
Update-Window
if ($Window -and $Photo) { $w.add_ContentRendered({ Add-Photos $Photo }) }
if (-not $Test) { [void]$w.ShowDialog() }
