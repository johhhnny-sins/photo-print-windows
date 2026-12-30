# Checks Photo Print without printing: sheets are written to a temporary XPS file. Needs at least one installed printer.
param([ValidateSet('en', 'ro')][string]$Lang = 'en', [string]$On, [string]$Shots, [string]$Samples)   # -On: part of a printer name; -Shots: folder for window screenshots, with the photos from -Samples
. "$PSScriptRoot\..\photo-print.ps1" -Test -Lang $Lang
$script:passed = 0
function Assert($cond, $what) { if (-not $cond) { throw "FAILED: $what" }; $script:passed++ }
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("photo-print-" + [guid]::NewGuid()); [void](New-Item -ItemType Directory $tmp)
if ($On) { $ui.Printer.SelectedItem = @($ui.Printer.ItemsSource | Where-Object Name -like "*$On*")[0] }
"Printer: $($ui.Printer.SelectedItem.Name)"

function New-Sample($name, $pw, $ph, $exif) {   # left red, right blue
    $v = New-Object DrawingVisual; $d = $v.RenderOpen()
    $d.DrawRectangle([Brushes]::Red, $null, (New-Object Rect 0, 0, ($pw / 2), $ph)); $d.DrawRectangle([Brushes]::Blue, $null, (New-Object Rect ($pw / 2), 0, ($pw / 2), $ph)); $d.Close()
    $r = New-Object RenderTargetBitmap $pw, $ph, 96, 96, ([PixelFormats]::Pbgra32); $r.Render($v)
    $meta = $null; if ($exif) { $meta = New-Object BitmapMetadata 'jpg'; $meta.SetQuery('/app1/ifd/{ushort=274}', [uint16]$exif) }
    $e = New-Object JpegBitmapEncoder; $e.Frames.Add([BitmapFrame]::Create($r, $null, $meta, $null))
    $s = [IO.File]::Create("$tmp\$name"); $e.Save($s); $s.Close(); "$tmp\$name"
}
function Get-Colour($sheet, $fx, $fy) {
    $r = New-Object RenderTargetBitmap ([int]$sheet.W), ([int]$sheet.H), 96, 96, ([PixelFormats]::Pbgra32); $r.Render($sheet.Visual)
    $px = New-Object byte[] 4; $r.CopyPixels((New-Object Int32Rect ([int]($sheet.W * $fx)), ([int]($sheet.H * $fy)), 1, 1), $px, 4, 0)
    if ($px[0] -gt 200 -and $px[1] -gt 200 -and $px[2] -gt 200) { 'white' } elseif ($px[2] -gt $px[0]) { 'red' } else { 'blue' }
}
function Opt($pw, $ph, $n, $fill, $borderless) {   # $n = 1, 2, 4 or a name from $RealSizes
    $paper = [pscustomobject]@{ W = $pw; H = $ph }; $id = @{ '1' = 'full'; '2' = 'half'; '4' = 'quarter' }["$n"]; if (-not $id) { $id = $n }
    [pscustomobject]@{ Paper = $paper; Layout = @(Get-Layouts $paper | Where-Object Id -eq $id)[0]; Fill = $fill; Borderless = $borderless; Color = 100 }
}
function Set-Layout($id) { $ui.Layout.SelectedItem = @($ui.Layout.ItemsSource | Where-Object Id -eq $id)[0] }
try {
    $wide = New-Sample 'wide # [1].jpg' 3000 2000; $tall = New-Sample 'tall.jpg' 2000 3000; $exif = New-Sample 'exif6.jpg' 3000 2000 6; $tiny = New-Sample 'tiny.jpg' 400 300

    # reading: the original size survives downscaling, EXIF 6 turns the photo
    $p = Read-Photo $wide 600; Assert ($p.W -eq 3000 -and $p.Img.PixelWidth -eq 600) 'downscaling'
    $p = Read-Photo $exif 0; Assert ($p.W -eq 2000 -and $p.H -eq 3000 -and $p.Img.PixelWidth -eq 2000) 'EXIF orientation'

    # the sheet
    $a = Read-Photo $tall 0
    $f = New-Sheet @($a) (Opt 210 297 1 $true $true); Assert ((Get-Colour $f 0.01 0.01) -eq 'red' -and (Get-Colour $f 0.99 0.99) -eq 'blue') 'fill, borderless'
    $f = New-Sheet @($a) (Opt 210 297 1 $true $false); Assert ((Get-Colour $f 0.01 0.5) -eq 'white' -and (Get-Colour $f 0.04 0.5) -eq 'red') 'white margin'
    $f = New-Sheet @($a) (Opt 210 297 1 $false $true); Assert (((Get-Colour $f 0.01 0.5) -eq 'white') -xor ((Get-Colour $f 0.5 0.005) -eq 'white')) 'whole photo leaves white on one axis only'
    $f = New-Sheet @((Read-Photo $wide 0)) (Opt 210 297 1 $true $true); Assert ((Get-Colour $f 0.5 0.02) -eq 'red' -and (Get-Colour $f 0.5 0.98) -eq 'blue') 'a wide photo is turned on the sheet'
    $f = New-Sheet @($a, $a, $a) (Opt 210 297 4 $true $false); Assert ((Get-Colour $f 0.1 0.75) -eq 'red' -and (Get-Colour $f 0.75 0.75) -eq 'white') '3 photos in 4 places'
    Assert ([Math]::Abs((New-Sheet @((Read-Photo $tall 500)) (Opt 101.6 152.4 1 $true $true)).Dpi - 500) -lt 8) 'dpi comes from the original size'

    # real sizes: how many fit, exact size, white between the paper edge and the photos
    foreach ($q in @(210, 297, '10x15', 2), @(210, 297, '9x13', 4), @(210, 297, '13x18', 2), @(215.9, 279.4, '10x15', 2), @(101.6, 152.4, '35x45', 8), @(101.6, 152.4, '51x51', 2)) {
        $l = (Opt $q[0] $q[1] $q[2]).Layout; Assert ($l.N -eq $q[3]) "$($q[2]) on $($q[0]) mm: $($q[3]), not $($l.N)"
        Assert ($l.Cols * $l.W + 2 * $EdgeMm -le $q[0] -and $l.Rows * $l.H + 2 * $EdgeMm -le $q[1]) "$($q[2]) stays inside the printable area"
    }
    Assert (-not (Opt 101.6 152.4 '10x15').Layout) '10x15 is not offered on 10x15 paper: that is the whole sheet'
    $f = New-Sheet @($a, $a) (Opt 210 297 '10x15' $true $false); $c = $f.Cells
    Assert ([Math]::Abs($c[0].Rect.Width / $Mm - 152.4) -lt 0.01 -and [Math]::Abs($c[0].Rect.Height / $Mm - 101.6) -lt 0.01 -and [Math]::Abs($c[1].Rect.Top - $c[0].Rect.Bottom) -lt 0.01) '10x15 has the exact size and the photos touch'
    $big = New-Object RenderTargetBitmap 2100, 2970, 254, 254, ([PixelFormats]::Pbgra32); $big.Render($f.Visual); $px = New-Object byte[] (2100 * 2970 * 4); $big.CopyPixels($px, 8400, 0)
    $row = { param($y) $n2 = 0; for ($x = 0; $x -lt 2100; $x++) { $k = ($y * 2100 + $x) * 4; if ($px[$k + 1] -lt 200) { $n2++ } }; $n2 }
    Assert ([Math]::Abs((& $row 700) - 1524) -le 2) "152.4 mm measured on the drawn sheet: $((& $row 700) / 10)"
    $top = [int](($c[0].Rect.Top / $Mm) * 10); $marks = & $row ($top - 30); Assert ($marks -ge 2 -and $marks -le 10) "cutting marks above the photos: $marks"
    Assert ((& $row 20) -eq 0) 'nothing in the first 3 mm'

    # which part stays: turned and not turned, and dragging follows the hand
    $pano = Read-Photo (New-Sample 'pano.jpg' 3000 1000) 0
    foreach ($q in @(1, 'turned'), @(2, 'not turned')) {
        foreach ($k in @(0.0, 'red'), @(1.0, 'blue')) { $pano.CX = $k[0]; $f = New-Sheet @($pano) (Opt 210 297 $q[0] $true $true); Assert ((Get-Colour $f 0.1 0.05) -eq $k[1] -and (Get-Colour $f 0.9 0.45) -eq $k[1]) "crop at $($k[0]), $($q[1])" }
    }
    $pano.CX = 0.5; $cell = (New-Sheet @($pano) (Opt 210 297 2 $true $true)).Cells[0]; Move-Photo $cell ($cell.SpareX / 4) 50; Assert ([Math]::Abs($pano.CX - 0.25) -lt 0.001 -and $pano.CY -eq 0.5) 'drag right shows more of the left side'
    Move-Photo $cell -99999 0; Assert ($pano.CX -eq 1) 'drag stops at the edge'
    $pano.CX = 0.5; $cell = (New-Sheet @($pano) (Opt 210 297 1 $true $true)).Cells[0]; Move-Photo $cell 0 ($cell.SpareY / 4); Assert ([Math]::Abs($pano.CX - 0.25) -lt 0.001 -and [Math]::Abs($pano.CY - 0.5) -lt 0.001) 'drag on a turned photo'

    # an ID photo stays upright, also when the original is landscape: the sheet is turned, so the left of the photo is at the top
    $q = Read-Photo $wide 0; $c = (New-Sheet @($q) (Opt 101.6 152.4 '35x45' $true $false)).Cells[0]; Assert ($c.Turn -and $c.Rect.Width -gt $c.Rect.Height) 'ID photo: 35 wide and 45 tall for a landscape original'
    $c = (New-Sheet @((Read-Photo $tall 0)) (Opt 101.6 152.4 '51x51' $true $false)).Cells[0]; Assert (-not $c.Turn) 'square ID photo is not turned'

    # color strength: 100 does not touch the photo, less calms it, grey stays grey
    $rgb = { param($img) $q = New-Object FormatConvertedBitmap $img, ([PixelFormats]::Bgr32), $null, 0; $b4 = New-Object byte[] 4; $q.CopyPixels((New-Object Int32Rect 5, 5, 1, 1), $b4, 4, 0); $b4[2], $b4[1], $b4[0] }
    $flat = { param($r, $g, $b) [BitmapSource]::Create(10, 10, 96, 96, [PixelFormats]::Bgr32, $null, [byte[]](@($b, $g, $r, 255) * 100), 40) }
    $skin = & $flat 206 150 129; Assert ([object]::ReferenceEquals((Set-Strength $skin 100), $skin)) '100% leaves the photo alone'
    $q = & $rgb (Set-Strength $skin 85); Assert ([Math]::Abs($q[0] - 199) -le 4 -and [Math]::Abs($q[1] - 151) -le 4 -and [Math]::Abs($q[2] - 134) -le 4) "85%: $q"
    $q = & $rgb (Set-Strength (& $flat 128 128 128) 85); Assert (($q | Measure-Object -Maximum).Maximum -le 130 -and ($q | Measure-Object -Minimum).Minimum -ge 126) "grey stays grey: $q"

    # starts from the user's own printer preferences
    $u = $script:Current.Queue.UserPrintTicket
    if ($u) { $x = Get-Xml $u; foreach ($c in @('Type', 'psk:PageMediaType'), @('Quality', 'psk:PageOutputQuality'), @('Matching', 'psk:PageColorManagement')) { $id = Get-Chosen $x $c[1]; if ($id -in $ui[$c[0]].ItemsSource.Id) { Assert ($ui[$c[0]].SelectedItem.Id -eq $id) "$($c[0]) from the printer preferences" } } }

    # window: sheet count, copies, messages
    Assert ($ui.Printer.SelectedItem -and -not $ui.Print.IsEnabled) 'nothing to print without photos'
    Add-Photos @($wide, $tall, $exif); Assert ($ui.Print.Content -eq ($T.printN -f (Get-SheetText 3))) 'button text'
    $script:Count = 2; Set-Layout 'half'; Assert ($ui.Print.Content -eq ($T.printN -f (Get-SheetText 4))) '3 photos, 2 per sheet, 2 copies'
    Assert ((Get-SheetText 1) -eq $T.sheet1 -and (Get-SheetText 20) -eq ($T.sheetsMany -f 20) -and (Get-SheetText 101) -eq ($T.sheets -f 101)) 'plural'

    $Album[0].Count = 3; Update-Window; Assert ($ui.Print.Content -eq ($T.printN -f (Get-SheetText 6))) '3 + 1 + 1 photos, 2 per sheet, 2 copies'; $Album[0].Count = 1
    foreach ($q in @($ui.Matching.ItemsSource)) { $ui.Matching.SelectedItem = $q; Assert ((Get-Chosen (Get-Xml $script:Ticket.Ticket) 'psk:PageColorManagement') -eq $q.Id) "colors: $($q.Name)" }

    # printing to XPS on every paper: number of sheets and their size
    foreach ($h in @($ui.Paper.ItemsSource)) {
        $ui.Paper.SelectedItem = $h; Assert ($ui.Layout.SelectedItem.Id -eq 'half') 'the layout stays when the paper changes'; $o = Get-UiOptions; $t2 = Get-Ticket $script:Current $o; $o.Borderless = $t2.Borderless
        Assert ((Get-Chosen (Get-Xml $t2.Ticket) 'psk:PageMediaSize') -eq $h.Id) "the driver accepts $($h.Name)"
        "   $($h.Name): borderless = $($t2.Borderless)"
        $x = New-Object System.Windows.Xps.Packaging.XpsDocument "$tmp\$($h.W).xps", 'ReadWrite'
        Write-Sheets ([System.Windows.Xps.Packaging.XpsDocument]::CreateXpsDocumentWriter($x)) $t2.Ticket $Album $o 2
        $pages = $x.GetFixedDocumentSequence().DocumentPaginator; $pages.ComputePageCount(); $m = $pages.GetPage(0).Size; $nr = $pages.PageCount; $x.Close()
        Assert ($nr -eq 4) "$($h.Name): 4 sheets, not $nr"
        Assert ([Math]::Abs($m.Width / $Mm - $h.W) -lt 1 -and [Math]::Abs($m.Height / $Mm - $h.H) -lt 1) "$($h.Name): the sheet is $($m.Width / $Mm) x $($m.Height / $Mm) mm"
    }

    # real size: never borderless, because the driver would enlarge it; ID photos are repeated
    $ui.Paper.SelectedIndex = 0; Set-Layout '10x15'; Assert (-not $script:Ticket.Borderless -and -not $ui.Borderless.IsEnabled) 'real size turns borderless off'
    if ($ui.Layout.ItemsSource.Id -contains '35x45') { Set-Layout '35x45'; Assert ((Get-Sheets).Count -eq 3 * $IdPrints) 'ID photos: 8 of each' }
    Set-Layout 'full'; Assert ($ui.Borderless.IsEnabled -eq $script:Current.CanBorderless) 'borderless is back'

    # files are recognised by content: wrong or missing extension, PDF with 2 pages (left red, right blue; the second one landscape)
    $c = '1 0 0 rg 0 0 {0} {1} re f 0 0 1 rg {0} 0 {0} {1} re f'; $c1 = $c -f 297.5, 842; $c2 = $c -f 421, 595; $pdf = "$tmp\two # pages.jpg"
    $ob = '<</Type/Catalog/Pages 2 0 R>>', '<</Type/Pages/Kids[3 0 R 5 0 R]/Count 2>>', '<</Type/Page/Parent 2 0 R/MediaBox[0 0 595 842]/Contents 4 0 R>>', "<</Length $($c1.Length)>>stream`n$c1`nendstream",
        '<</Type/Page/Parent 2 0 R/MediaBox[0 0 842 595]/Contents 6 0 R>>', "<</Length $($c2.Length)>>stream`n$c2`nendstream"
    $z = "%PDF-1.4`n"; $pos = @(); $i = 0; foreach ($q in $ob) { $pos += $z.Length; $i++; $z += "$i 0 obj$q`nendobj`n" }
    $xr = $z.Length; $z += "xref`n0 7`n0000000000 65535 f `n" + (($pos | ForEach-Object { '{0:D10} 00000 n ' -f $_ }) -join "`n") + "`ntrailer<</Size 7/Root 1 0 R>>`nstartxref`n$xr`n%%EOF"
    [IO.File]::WriteAllText($pdf, $z, [Text.Encoding]::ASCII)
    Copy-Item -LiteralPath $tall "$tmp\photo.pdf"; Copy-Item -LiteralPath $tall "$tmp\noextension"
    $Album.Clear(); $script:Count = 1; Add-Photos @($pdf, "$tmp\photo.pdf", "$tmp\noextension")
    Assert ($Album.Count -eq 4 -and $Album[1].Name -like '2 *' -and $Album[0].H -gt $Album[0].W -and $Album[1].W -gt $Album[1].H -and $Album[2].Page -eq -1) 'PDF named .jpg gives its pages, photo named .pdf opens as a photo'
    $q = Read-Full $Album[0]; Assert ($q.Img.PixelHeight -eq $PdfSide -and $Album[0].Img.PixelHeight -eq 1600) 'PDF: large for printing, small on screen'
    $f = New-Sheet @($q) (Opt 210 297 1 $true $true); Assert ((Get-Colour $f 0.02 0.5) -eq 'red' -and (Get-Colour $f 0.98 0.5) -eq 'blue' -and $f.Dpi -gt 295) 'PDF: colors and 300 dpi on A4'
    Remove-Item -LiteralPath $pdf; Assert (-not (Test-Path -LiteralPath $pdf)) 'the PDF is not locked'

    # a folder opens its photos
    [void](New-Item -ItemType Directory "$tmp\folder"); Copy-Item -LiteralPath $tall, $tiny "$tmp\folder"; Set-Content "$tmp\folder\notes.txt" 'x'; $Album.Clear(); Add-Photos @("$tmp\folder"); Assert ($Album.Count -eq 2) 'folder'

    # a file that is not a photo gives a message, not a crash
    Set-Content "$tmp\broken.jpg" 'not a photo'; $before = $Album.Count; Add-Photos @("$tmp\broken.jpg"); Assert ($Album.Count -eq $before -and $ui.Message.Text -like ($T.bad -f 'broken.jpg (*')) 'broken file'
    $Album.Clear(); $script:Count = 1; Set-Layout 'full'; $ui.Paper.SelectedIndex = 0; Add-Photos @($tiny); Assert ($ui.Message.Text -match '\d+ dpi') 'small photo warning'

    if ($Shots) {
        function Save-Shot($name, $sw, $sh) {
            $w.Width = $sw; $w.Height = $sh; $w.UpdateLayout(); $w.Dispatcher.Invoke([Action] { }, 'ApplicationIdle')
            $c = $w.Content; $r = New-Object RenderTargetBitmap ([int]($c.ActualWidth * 1.5)), ([int]($c.ActualHeight * 1.5)), 144, 144, ([PixelFormats]::Pbgra32)
            $bg = New-Object DrawingVisual; $d = $bg.RenderOpen(); $d.DrawRectangle($w.Background, $null, (New-Object Rect 0, 0, $c.ActualWidth, $c.ActualHeight)); $d.Close(); $r.Render($bg); $r.Render($c)
            $e = New-Object PngBitmapEncoder; $e.Frames.Add([BitmapFrame]::Create($r)); $s = [IO.File]::Create("$Shots\$name-$Lang.png"); $e.Save($s); $s.Close()
        }
        $w.ShowActivated = $false; $w.WindowStartupLocation = 'Manual'; $w.Left = -5000; $w.Show()
        $Album.Clear(); Update-Window; Save-Shot 'empty' 1200 780
        Add-Photos @(Resolve-Photos $Samples); Set-Layout 'quarter'; Save-Shot 'four' 1200 780
        Set-Layout '10x15'; Save-Shot 'real-size' 1200 780; Set-Layout '35x45'; Save-Shot 'id' 1200 780
        Set-Layout 'full'; Save-Shot 'small-window' 860 620; Assert ([Math]::Abs($ui.Preview.ActualWidth - $ui.Paper.SelectedItem.W * $Mm) -lt 2 -and $ui.Preview.LayoutTransform.Angle -eq -90) 'mouse positions on a turned preview are sheet positions'; $w.Hide()
    }
    "ALL PASSED: $($script:passed) checks"
} finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
