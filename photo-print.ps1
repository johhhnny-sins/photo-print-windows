# Photo Print: add photos, see the exact sheet, print. Opens a window, or prints from the command line.
using namespace System.Windows
using namespace System.Windows.Media
using namespace System.Windows.Media.Imaging
[CmdletBinding(PositionalBinding = $false)]
param(
    [Parameter(ValueFromRemainingArguments)][string[]]$Photo,   # files, folders or wildcards; without them the window opens
    [string]$Printer, [string]$Paper, [string]$Type, [string]$Quality,
    [ValidateSet(1, 2, 4)][int]$PerPage = 1,
    [ValidateRange(1, 99)][int]$Copies = 1,
    [switch]$Whole, [switch]$Margins,
    [switch]$Simulate, [switch]$List,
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
$MarginMm = 5       # white margin when borderless is off
$MinDpi = 150       # below this you get the "photo is small" warning
# Colours are at the top of the window, in Window.Resources.
# ==========================

$SettingsFile = Join-Path $env:LOCALAPPDATA 'photo-print\settings.json'
$Extensions = '.jpg', '.jpeg', '.png', '.tif', '.tiff', '.bmp', '.webp', '.heic'
$Mm = 96 / 25.4
$T = @{
    en = @{
        printer = 'Printer'; add = '+ Add photos'; remove = 'Remove'; clear = 'Clear'; list = 'Chosen photos'
        paper = 'Paper'; type = 'Paper type'; quality = 'Quality'; perPage = 'Photos per sheet'; fit = 'Fit'
        fill = 'Fill sheet'; fillTip = 'Cuts off what does not fit'; whole = 'Whole photo'; wholeTip = 'Cuts nothing, leaves white space'
        borderless = 'Borderless'; copies = 'Copies'; more = 'More copies'; fewer = 'Fewer copies'; prev = 'Previous sheet'; next = 'Next sheet'
        drop = 'Drop photos here'; dropSub = 'or press "+ Add photos"'; photos = 'Photos'; allFiles = 'All files'
        print = 'Print'; printN = 'Print {0}'; sheet1 = '1 sheet'; sheets = '{0} sheets'; sheetsMany = '{0} sheets'; sheetOf = 'Sheet {0} of {1}'
        sending = 'Sending...'; sent = 'Sent to the printer: {0}.'; bad = 'Cannot open: {0}'
        noPrinter = 'No printer is installed.'; noPaper = 'This printer has none of the paper sizes in the list.'
        wBorder = 'The printer cannot print borderless on this paper. The sheet will have a white margin.'
        wPaper = 'The printer refused this paper size.'; wType = 'The printer does not accept this paper type at this size.'
        wQuality = 'On this paper, the driver uses another quality: {0}.'; wDpi = 'Small for this paper ({0} dpi). It may look blurry.'
        Draft = 'Draft'; Standard = 'Standard'; Normal = 'Normal'; High = 'High'; HighQuality = 'High'; default = 'default'; margin = 'white margin'
        report = "Printer: {0}`nPaper: {1}, {2}, {3}, {4}`nPhotos: {5}, {6} per sheet, copies: {7}, total: {8}"
        simulated = 'Simulation: nothing was sent to the printer.'; notFound = 'Not found: {0}'; choices = '"{0}" is not available. Choose from: {1}'; warnSheet = 'Sheet {0}: {1}'
    }
    ro = @{
        printer = 'Imprimantă'; add = '+ Adaugă poze'; remove = 'Scoate'; clear = 'Golește'; list = 'Pozele alese'
        paper = 'Hârtie'; type = 'Tip de hârtie'; quality = 'Calitate'; perPage = 'Poze pe foaie'; fit = 'Încadrare'
        fill = 'Umple foaia'; fillTip = 'Taie ce nu încape'; whole = 'Poza întreagă'; wholeTip = 'Nu taie nimic, rămâne alb'
        borderless = 'Fără margini'; copies = 'Copii'; more = 'Mai multe copii'; fewer = 'Mai puține copii'; prev = 'Foaia dinainte'; next = 'Foaia următoare'
        drop = 'Trage pozele aici'; dropSub = 'sau apasă „+ Adaugă poze”'; photos = 'Poze'; allFiles = 'Toate fișierele'
        print = 'Tipărește'; printN = 'Tipărește {0}'; sheet1 = '1 foaie'; sheets = '{0} foi'; sheetsMany = '{0} de foi'; sheetOf = 'Foaia {0} din {1}'
        sending = 'Se trimite…'; sent = 'Trimis la imprimantă: {0}.'; bad = 'Nu pot deschide: {0}'
        noPrinter = 'Nu e instalată nicio imprimantă.'; noPaper = 'Imprimanta aceasta nu are niciuna dintre hârtiile din listă.'
        wBorder = 'Imprimanta nu poate tipări fără margini pe hârtia aleasă. Foaia iese cu margine albă.'
        wPaper = 'Imprimanta a refuzat mărimea de hârtie aleasă.'; wType = 'Imprimanta nu acceptă tipul acesta de hârtie la mărimea aleasă.'
        wQuality = 'La hârtia aceasta, driverul folosește altă calitate: {0}.'; wDpi = 'Poza e mică pentru hârtia aceasta ({0} dpi). Poate ieși neclară.'
        Draft = 'Ciornă'; Standard = 'Standard'; Normal = 'Normală'; High = 'Înaltă'; HighQuality = 'Înaltă'; default = 'implicit'; margin = 'margine albă'
        report = "Imprimantă: {0}`nHârtie: {1}, {2}, {3}, {4}`nPoze: {5}, câte {6} pe foaie, copii: {7}, total: {8}"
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
    [pscustomobject]@{ Path = $path; Name = [IO.Path]::GetFileName($path); Img = $img.PSObject.BaseObject; W = $pw; H = $ph }
}

# ---------- the sheet: one function for both the preview and the printout ----------
function New-Sheet($photos, $o) {
    $m = $(if ($o.Borderless) { 0 } else { $MarginMm }) * $Mm; $n = $o.PerPage
    $W = $o.Paper.W * $Mm; $H = $o.Paper.H * $Mm
    $cols = if ($n -eq 4) { 2 } else { 1 }; $rows = if ($n -eq 1) { 1 } else { 2 }
    $cw = ($W - $m * ($cols + 1)) / $cols; $ch = ($H - $m * ($rows + 1)) / $rows
    $minDpi = [double]::MaxValue; $i = 0
    $visual = New-Object DrawingVisual; $dc = $visual.RenderOpen()
    $dc.DrawRectangle([Brushes]::White, $null, (New-Object Rect 0, 0, $W, $H))
    foreach ($p in $photos) {
        $x = $m + ($i % $cols) * ($cw + $m); $y = $m + [Math]::Floor($i / $cols) * ($ch + $m); $i++
        $img = $p.Img; $iw = $img.PixelWidth; $ih = $img.PixelHeight; $shrunk = [Math]::Max($p.W, $p.H) / [Math]::Max($iw, $ih)
        if (($iw -gt $ih) -ne ($cw -gt $ch) -and $iw -ne $ih) {
            $img = New-Object TransformedBitmap $img, (New-Object RotateTransform 90); $iw, $ih = $ih, $iw
        }
        if ($o.Fill) {
            $s = [Math]::Min($iw / $cw, $ih / $ch)
            $kw = [Math]::Max(1, [Math]::Min($iw, [int]($cw * $s))); $kh = [Math]::Max(1, [Math]::Min($ih, [int]($ch * $s)))
            $img = New-Object CroppedBitmap $img, (New-Object Int32Rect ([Math]::Floor(($iw - $kw) / 2)), ([Math]::Floor(($ih - $kh) / 2)), $kw, $kh)
            $r = New-Object Rect $x, $y, $cw, $ch
        } else {
            $s = [Math]::Max($iw / $cw, $ih / $ch); $rw = $iw / $s; $rh = $ih / $s
            $r = New-Object Rect ($x + ($cw - $rw) / 2), ($y + ($ch - $rh) / 2), $rw, $rh
        }
        $dc.DrawImage($img, $r)
        $minDpi = [Math]::Min($minDpi, $s * $shrunk * 96)
    }
    $dc.Close()
    [pscustomobject]@{ Visual = $visual; Dpi = $minDpi; W = $W; H = $H }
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
        CanBorderless = [bool](Get-Options $cap 'psk:PageBorderless' | Where-Object Id -eq 'psk:Borderless')
        Paper = Get-Chosen $xml 'psk:PageMediaSize'; Type = Get-Chosen $xml 'psk:PageMediaType'; Quality = Get-Chosen $xml 'psk:PageOutputQuality'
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
    $want = [ordered]@{ 'psk:PageMediaType' = $o.Type.Id; 'psk:PageOutputQuality' = $o.Quality.Id; 'psk:PageOrientation' = 'psk:Portrait' }
    if ($p.CanBorderless) { $want['psk:PageBorderless'] = if ($o.Borderless) { 'psk:Borderless' } else { 'psk:None' } }
    foreach ($k in $want.Keys) { if ($want[$k]) { $x += "<psf:Feature name=`"$k`"><psf:Option name=`"$(& $esc $want[$k])`"/></psf:Feature>" } }
    # Copies are sent as repeated sheets, so the ticket always asks for one.
    $x += '<psf:ParameterInit name="psk:JobCopiesAllDocuments"><psf:Value xsi:type="xsd:integer">1</psf:Value></psf:ParameterInit></psf:PrintTicket>'
    $asked = New-Object System.Printing.PrintTicket (New-Object IO.MemoryStream (, [Text.Encoding]::UTF8.GetBytes($x)))
    $ok = $p.Queue.MergeAndValidatePrintTicket($p.Base, $asked).ValidatedPrintTicket
    $xml = Get-Xml $ok; $warn = @()
    $borderless = (Get-Chosen $xml 'psk:PageBorderless') -eq 'psk:Borderless'
    if ($o.Borderless -and -not $borderless) { $warn += $T.wBorder }
    if ((Get-Chosen $xml 'psk:PageMediaSize') -ne $o.Paper.Id) { $warn += $T.wPaper }
    if ($o.Type -and (Get-Chosen $xml 'psk:PageMediaType') -ne $o.Type.Id) { $warn += $T.wType }
    $q = Get-Chosen $xml 'psk:PageOutputQuality'
    if ($o.Quality -and $q -ne $o.Quality.Id) { $other = @($p.Qualities | Where-Object Id -eq $q); $warn += $T.wQuality -f $(if ($other) { $other[0].Name } else { $q -replace '^.*:' }) }
    [pscustomobject]@{ Ticket = $ok; Borderless = $borderless; Warnings = $warn }
}

function Write-Sheets($writer, $ticket, [string[]]$paths, $o, [int]$copies) {
    $batch = $writer.CreateVisualsCollator($ticket, $ticket); $batch.BeginBatchWrite()
    try {
        # shortcut: copies are repeated sheets, sent on the window's thread; move to the background if you print dozens at once
        for ($c = 0; $c -lt $copies; $c++) {
            for ($i = 0; $i -lt $paths.Count; $i += $o.PerPage) {
                $full = @($paths | Select-Object -Skip $i -First $o.PerPage | ForEach-Object { Read-Photo $_ 0 })
                $batch.Write((New-Sheet $full $o).Visual, $ticket)
            }
        }
    } catch { $batch.Cancel(); throw }
    $batch.EndBatchWrite()
}
function Send-ToPrinter($p, $ticket, [string[]]$paths, $o, [int]$copies) {
    $p.Queue.CurrentJobSettings.Description = 'Photo Print'
    Write-Sheets ([System.Printing.PrintQueue]::CreateXpsDocumentWriter($p.Queue)) $ticket $paths $o $copies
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
        "`n-Paper:   $(($p.Papers | ForEach-Object { $_.Keys[0] }) -join ', ')`n-Type:    $($p.Types.Name -join ', ')`n-Quality: $($p.Qualities.Name -join ', ')"
        return
    }
    if (-not $p.Papers) { throw $T.noPaper }
    $o = [pscustomobject]@{
        Paper = Select-Option $p.Papers $Paper { $_.Keys -contains $Paper } (Get-ById $p.Papers $p.Paper)
        Type = Select-Option $p.Types $Type { $_.Name -like "*$Type*" } (Get-ById $p.Types $p.Type)
        Quality = Select-Option $p.Qualities $Quality { $_.Name -like "*$Quality*" -or $_.Id -like "*:$Quality*" } (Get-ById $p.Qualities $p.Quality)
        Borderless = $p.CanBorderless -and -not $Margins; PerPage = $PerPage; Fill = -not $Whole
    }
    $paths = @(Resolve-Photos $Photo); $t2 = Get-Ticket $p $o; $o.Borderless = $t2.Borderless
    $warn = @($t2.Warnings); $sheet = 0
    for ($i = 0; $i -lt $paths.Count; $i += $PerPage) {   # opens every photo, so a bad file stops here and not halfway through printing
        $sheet++; $small = @(foreach ($f in $paths | Select-Object -Skip $i -First $PerPage) { try { Read-Photo $f 1600 } catch { throw ($T.bad -f $f) } })
        $dpi = (New-Sheet $small $o).Dpi; if ($dpi -lt $MinDpi) { $warn += $T.warnSheet -f $sheet, ($T.wDpi -f [int]$dpi) }
    }
    $total = Get-SheetText ($sheet * $Copies)
    $T.report -f $q.FullName, $o.Paper.Keys[0], $(if ($o.Type) { $o.Type.Name } else { $T.default }), $(if ($o.Quality) { $o.Quality.Name } else { $T.default }), $(if ($o.Borderless) { $T.borderless } else { $T.margin }), $paths.Count, $PerPage, $Copies, $total
    $warn | ForEach-Object { "! $_" }
    if ($Simulate) { $T.simulated; return }
    Send-ToPrinter $p $t2.Ticket $paths $o $Copies
    $T.sent -f $total
}
if (($Photo -or $List -or $Simulate) -and -not $Test) {
    try { if (-not $Photo -and -not $List) { throw ($T.notFound -f '-Photo') }; Invoke-CommandLine; exit 0 } catch { [Console]::Error.WriteLine($_.Exception.Message); exit 1 }
}

# ---------- window ----------
$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Photo Print" Width="1200" Height="780" MinWidth="860" MinHeight="620" WindowStartupLocation="CenterScreen"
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
              <TextBlock Text="{Binding Name}" TextTrimming="CharacterEllipsis" FontSize="11" HorizontalAlignment="Center" Margin="0,4,0,0"/>
            </StackPanel>
          </DataTemplate></ListBox.ItemTemplate>
        </ListBox>
      </DockPanel>
    </Border>

    <Border DockPanel.Dock="Right" Width="272" Background="White" BorderBrush="{StaticResource Line}" BorderThickness="1,0,0,0" Padding="16,2,16,16">
      <DockPanel>
        <Button x:Name="Print" DockPanel.Dock="Bottom" Height="46" FontSize="15" FontWeight="SemiBold" Foreground="White" Background="{StaticResource Accent}" BorderBrush="{StaticResource Accent}"/>
        <ScrollViewer VerticalScrollBarVisibility="Auto"><StackPanel>
          <TextBlock Text="[[paper]]" Style="{StaticResource Label}"/><ComboBox x:Name="Paper" AutomationProperties.Name="[[paper]]"/>
          <TextBlock Text="[[type]]" Style="{StaticResource Label}"/><ComboBox x:Name="Type" AutomationProperties.Name="[[type]]"/>
          <TextBlock Text="[[quality]]" Style="{StaticResource Label}"/><ComboBox x:Name="Quality" AutomationProperties.Name="[[quality]]"/>
          <TextBlock Text="[[perPage]]" Style="{StaticResource Label}"/>
          <UniformGrid Columns="3" Margin="0,0,-6,0"><RadioButton x:Name="N1" GroupName="N" Content="1"/><RadioButton x:Name="N2" GroupName="N" Content="2"/><RadioButton x:Name="N4" GroupName="N" Content="4"/></UniformGrid>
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
$w = [Markup.XamlReader]::Parse($xaml)
$ui = @{}; [regex]::Matches($xaml, 'x:Name="([A-Z]\w+)"') | ForEach-Object { $n = $_.Groups[1].Value; if ($n -ne 'PART_Popup') { $ui[$n] = $w.FindName($n) } }

$Album = New-Object System.Collections.ObjectModel.ObservableCollection[object]
$ui.Photos.ItemsSource = $Album
$script:Page = 0; $script:Count = 1; $script:Loading = $true; $script:Current = $null

function Get-UiOptions {
    [pscustomobject]@{
        Paper = $ui.Paper.SelectedItem; Type = $ui.Type.SelectedItem; Quality = $ui.Quality.SelectedItem
        Borderless = $ui.Borderless.IsEnabled -and [bool]$ui.Borderless.IsChecked; Fill = [bool]$ui.Fill.IsChecked
        PerPage = $(if ($ui.N4.IsChecked) { 4 } elseif ($ui.N2.IsChecked) { 2 } else { 1 })
    }
}
function Set-Printer($saved) {
    $script:Loading = $true
    $script:Current = $p = Open-Printer $ui.Printer.SelectedItem.Queue
    foreach ($x in @('Paper', $p.Papers), @('Type', $p.Types), @('Quality', $p.Qualities)) {
        $c = $ui[$x[0]]; $c.ItemsSource = @($x[1]); $c.IsEnabled = $c.Items.Count -gt 0
        $c.SelectedItem = Get-ById $x[1] $(if ($saved.($x[0])) { $saved.($x[0]) } else { $p.($x[0]) })
    }
    $ui.Borderless.IsEnabled = $p.CanBorderless
    $script:Loading = $false
}
function Add-Photos([string[]]$paths) {
    $bad = @(foreach ($f in $paths) { try { $Album.Add((Read-Photo $f 1600)) } catch { [IO.Path]::GetFileName($f) } })
    Update-Window
    if ($bad) { $ui.Message.Text = $T.bad -f ($bad -join ', ') }
}

function Update-Window {
    if ($script:Loading) { return }
    $o = Get-UiOptions; $total = [int][Math]::Ceiling($Album.Count / $o.PerPage); $any = $total -gt 0
    $script:Page = [Math]::Max(0, [Math]::Min($script:Page, $total - 1))
    $ui.Copies.Text = "$($script:Count)"; $ui.Fewer.IsEnabled = $script:Count -gt 1
    $ui.Empty.Visibility = if ($any) { 'Collapsed' } else { 'Visible' }
    $ui.Frame.Visibility = $ui.Nav.Visibility = if ($any) { 'Visible' } else { 'Collapsed' }
    $ui.Remove.IsEnabled = $ui.Clear.IsEnabled = $any
    $ui.Print.IsEnabled = $any -and $o.Paper
    $ui.Print.Content = if ($any) { $T.printN -f (Get-SheetText ($total * $script:Count)) } else { $T.print }
    if (-not $o.Paper) { $ui.Frame.Visibility = 'Collapsed'; $ui.Message.Text = $T.noPaper; return }
    $t2 = Get-Ticket $script:Current $o; $o.Borderless = $t2.Borderless; $warn = @($t2.Warnings)
    if ($any) {
        $these = @($Album | Select-Object -Skip ($script:Page * $o.PerPage) -First $o.PerPage)
        $sheet = New-Sheet $these $o
        $rt = New-Object RenderTargetBitmap ([int]($sheet.W * 1.5)), ([int]($sheet.H * 1.5)), 144, 144, ([PixelFormats]::Pbgra32)
        $rt.Render($sheet.Visual)
        $ui.Preview.Source = $rt
        # One landscape photo: turn the sheet on screen, so you see it upright
        $sideways = $o.PerPage -eq 1 -and $these[0].W -gt $these[0].H
        $ui.Preview.LayoutTransform = New-Object RotateTransform $(if ($sideways) { -90 } else { 0 })
        $ui.SheetOf.Text = $T.sheetOf -f ($script:Page + 1), $total
        $ui.Prev.IsEnabled = $script:Page -gt 0; $ui.Next.IsEnabled = $script:Page -lt $total - 1
        if ($sheet.Dpi -lt $MinDpi) { $warn += $T.wDpi -f [int]$sheet.Dpi }
    }
    $ui.Message.Text = $warn -join "`n`n"
}
function Save-Settings {
    $o = Get-UiOptions; if (-not $o.Paper) { return }
    [void](New-Item -ItemType Directory -Force (Split-Path $SettingsFile))
    [ordered]@{ Printer = $script:Current.Queue.FullName; Paper = $o.Paper.Id; Type = $o.Type.Id; Quality = $o.Quality.Id
        PerPage = $o.PerPage; Fill = $o.Fill; Borderless = [bool]$ui.Borderless.IsChecked } | ConvertTo-Json | Set-Content -LiteralPath $SettingsFile -Encoding UTF8
}

$ui.Add.add_Click({
    $d = New-Object Microsoft.Win32.OpenFileDialog
    $d.Multiselect = $true; $d.Filter = "$($T.photos)|$(($Extensions | ForEach-Object { "*$_" }) -join ';')|$($T.allFiles)|*.*"
    if ($d.ShowDialog($w)) { Add-Photos $d.FileNames }
})
$w.add_DragOver({ $_.Effects = if ($_.Data.GetDataPresent('FileDrop')) { 'Copy' } else { 'None' }; $_.Handled = $true })
$w.add_Drop({ if ($_.Data.GetDataPresent('FileDrop')) { Add-Photos @($_.Data.GetData('FileDrop') | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf }) } })
$remove = { if ($ui.Photos.SelectedIndex -ge 0) { $Album.RemoveAt($ui.Photos.SelectedIndex) } elseif ($Album.Count) { $Album.RemoveAt($script:Page * (Get-UiOptions).PerPage) }; Update-Window }
$ui.Remove.add_Click($remove)
$ui.Photos.add_KeyDown({ if ($_.Key -eq 'Delete') { & $remove } })
$ui.Clear.add_Click({ $Album.Clear(); Update-Window })
$ui.Photos.add_SelectionChanged({ if ($ui.Photos.SelectedIndex -ge 0) { $script:Page = [int][Math]::Floor($ui.Photos.SelectedIndex / (Get-UiOptions).PerPage); Update-Window } })
$ui.Prev.add_Click({ $script:Page--; $ui.Photos.SelectedIndex = -1; Update-Window })
$ui.Next.add_Click({ $script:Page++; $ui.Photos.SelectedIndex = -1; Update-Window })
$ui.Fewer.add_Click({ $script:Count = [Math]::Max(1, $script:Count - 1); Update-Window })
$ui.More.add_Click({ $script:Count = [Math]::Min(99, $script:Count + 1); Update-Window })
foreach ($c in 'Paper', 'Type', 'Quality') { $ui[$c].add_SelectionChanged({ Update-Window }) }
foreach ($c in 'N1', 'N2', 'N4', 'Fill', 'Whole', 'Borderless') { $ui[$c].add_Click({ Update-Window }) }
$ui.Printer.add_SelectionChanged({ if (-not $script:Loading) { Set-Printer $null; Update-Window } })
$ui.Print.add_Click({
    $ui.Print.IsEnabled = $false; $ui.Print.Content = $T.sending; $w.Cursor = 'Wait'
    $w.Dispatcher.Invoke([Action] { }, 'Render')
    try {
        $o = Get-UiOptions; $t2 = Get-Ticket $script:Current $o; $o.Borderless = $t2.Borderless
        Send-ToPrinter $script:Current $t2.Ticket @($Album.Path) $o $script:Count
        Save-Settings; $done = $T.sent -f (Get-SheetText ([int][Math]::Ceiling($Album.Count / $o.PerPage) * $script:Count))
    } finally { $w.Cursor = $null; Update-Window }
    $ui.Message.Text = $done
})
$w.add_Closing({ Save-Settings })
$w.Dispatcher.add_UnhandledException({
    $e = $_.Exception; while ($e.InnerException) { $e = $e.InnerException }
    [void][MessageBox]::Show($w, $e.Message, 'Photo Print', 'OK', 'Warning'); $_.Handled = $true
})

if (-not $Queues) { [void][MessageBox]::Show($T.noPrinter, 'Photo Print'); return }
$saved = $null
if (-not $Test -and (Test-Path -LiteralPath $SettingsFile)) { try { $saved = Get-Content -LiteralPath $SettingsFile -Raw -Encoding UTF8 | ConvertFrom-Json } catch { } }   # broken settings = start fresh
$ui.Printer.ItemsSource = @($Queues | ForEach-Object { [pscustomobject]@{ Name = $_.FullName; Queue = $_ } })
$items = @($ui.Printer.ItemsSource)
$ui.Printer.SelectedItem = (@($items | Where-Object Name -eq $saved.Printer) + @($items | Where-Object Name -eq $DefaultQueue) + $items)[0]
$ui["N$(if ($saved.PerPage -in 2, 4) { $saved.PerPage } else { 1 })"].IsChecked = $true
$(if ($saved.Fill -eq $false) { $ui.Whole } else { $ui.Fill }).IsChecked = $true
$ui.Borderless.IsChecked = $saved.Borderless -ne $false
Set-Printer $saved
Update-Window
if (-not $Test) { [void]$w.ShowDialog() }
