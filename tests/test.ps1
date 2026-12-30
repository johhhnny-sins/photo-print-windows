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
function Opt($pw, $ph, $n, $fill, $borderless) { [pscustomobject]@{ Paper = [pscustomobject]@{ W = $pw; H = $ph }; PerPage = $n; Fill = $fill; Borderless = $borderless } }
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

    # starts from the user's own printer preferences
    $u = $script:Current.Queue.UserPrintTicket
    if ($u) { $x = Get-Xml $u; foreach ($c in @('Type', 'psk:PageMediaType'), @('Quality', 'psk:PageOutputQuality')) { $id = Get-Chosen $x $c[1]; if ($id -in $ui[$c[0]].ItemsSource.Id) { Assert ($ui[$c[0]].SelectedItem.Id -eq $id) "$($c[0]) from the printer preferences" } } }

    # window: sheet count, copies, messages
    Assert ($ui.Printer.SelectedItem -and -not $ui.Print.IsEnabled) 'nothing to print without photos'
    Add-Photos @($wide, $tall, $exif); Assert ($ui.Print.Content -eq ($T.printN -f (Get-SheetText 3))) 'button text'
    $script:Count = 2; $ui.N2.IsChecked = $true; Update-Window; Assert ($ui.Print.Content -eq ($T.printN -f (Get-SheetText 4))) '3 photos, 2 per sheet, 2 copies'
    Assert ((Get-SheetText 1) -eq $T.sheet1 -and (Get-SheetText 20) -eq ($T.sheetsMany -f 20) -and (Get-SheetText 101) -eq ($T.sheets -f 101)) 'plural'

    # printing to XPS on every paper: number of sheets and their size
    foreach ($h in @($ui.Paper.ItemsSource)) {
        $ui.Paper.SelectedItem = $h; $o = Get-UiOptions; $t2 = Get-Ticket $script:Current $o; $o.Borderless = $t2.Borderless
        Assert ((Get-Chosen (Get-Xml $t2.Ticket) 'psk:PageMediaSize') -eq $h.Id) "the driver accepts $($h.Name)"
        "   $($h.Name): borderless = $($t2.Borderless)"
        $x = New-Object System.Windows.Xps.Packaging.XpsDocument "$tmp\$($h.W).xps", 'ReadWrite'
        Write-Sheets ([System.Windows.Xps.Packaging.XpsDocument]::CreateXpsDocumentWriter($x)) $t2.Ticket @($Album.Path) $o 2
        $pages = $x.GetFixedDocumentSequence().DocumentPaginator; $pages.ComputePageCount(); $m = $pages.GetPage(0).Size; $nr = $pages.PageCount; $x.Close()
        Assert ($nr -eq 4) "$($h.Name): 4 sheets, not $nr"
        Assert ([Math]::Abs($m.Width / $Mm - $h.W) -lt 1 -and [Math]::Abs($m.Height / $Mm - $h.H) -lt 1) "$($h.Name): the sheet is $($m.Width / $Mm) x $($m.Height / $Mm) mm"
    }

    # a file that is not a photo gives a message, not a crash
    Set-Content "$tmp\broken.jpg" 'not a photo'; $before = $Album.Count; Add-Photos @("$tmp\broken.jpg"); Assert ($Album.Count -eq $before -and $ui.Message.Text -eq ($T.bad -f 'broken.jpg')) 'broken file'
    $Album.Clear(); $script:Count = 1; $ui.N1.IsChecked = $true; $ui.Paper.SelectedIndex = 0; Add-Photos @($tiny); Assert ($ui.Message.Text -match '\d+ dpi') 'small photo warning'

    if ($Shots) {
        function Save-Shot($name, $sw, $sh) {
            $w.Width = $sw; $w.Height = $sh; $w.UpdateLayout(); $w.Dispatcher.Invoke([Action] { }, 'ApplicationIdle')
            $c = $w.Content; $r = New-Object RenderTargetBitmap ([int]($c.ActualWidth * 1.5)), ([int]($c.ActualHeight * 1.5)), 144, 144, ([PixelFormats]::Pbgra32)
            $bg = New-Object DrawingVisual; $d = $bg.RenderOpen(); $d.DrawRectangle($w.Background, $null, (New-Object Rect 0, 0, $c.ActualWidth, $c.ActualHeight)); $d.Close(); $r.Render($bg); $r.Render($c)
            $e = New-Object PngBitmapEncoder; $e.Frames.Add([BitmapFrame]::Create($r)); $s = [IO.File]::Create("$Shots\$name-$Lang.png"); $e.Save($s); $s.Close()
        }
        $w.ShowActivated = $false; $w.WindowStartupLocation = 'Manual'; $w.Left = -5000; $w.Show()
        $Album.Clear(); Update-Window; Save-Shot 'empty' 1200 780
        Add-Photos @(Resolve-Photos $Samples); $ui.N4.IsChecked = $true; Update-Window; Save-Shot 'four' 1200 780
        $ui.N1.IsChecked = $true; Update-Window; Save-Shot 'small-window' 860 620; $w.Hide()
    }
    "ALL PASSED: $($script:passed) checks"
} finally { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
