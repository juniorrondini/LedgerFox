param(
    [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

Add-Type -AssemblyName System.Drawing
$ErrorActionPreference = "Stop"

$assets = Join-Path $Root "assets"
$screenshots = Join-Path $Root "screenshots"
New-Item -ItemType Directory -Force -Path $assets, $screenshots | Out-Null

function New-Bitmap($width, $height, $path, [scriptblock]$draw) {
    $bmp = New-Object System.Drawing.Bitmap $width, $height
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::ClearTypeGridFit
    & $draw $g $width $height
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $g.Dispose()
    $bmp.Dispose()
}

function Brush($hex) {
    return New-Object System.Drawing.SolidBrush ([System.Drawing.ColorTranslator]::FromHtml($hex))
}

function Pen($hex, $width = 1) {
    return New-Object System.Drawing.Pen -ArgumentList ([System.Drawing.ColorTranslator]::FromHtml($hex)), ([single]$width)
}

function FontOf($name, $size, $style = [System.Drawing.FontStyle]::Regular) {
    return New-Object System.Drawing.Font -ArgumentList $name, ([single]$size), $style, ([System.Drawing.GraphicsUnit]::Pixel)
}

function Draw-Window($g, $x, $y, $w, $h, $title) {
    $g.FillRectangle((Brush "#f6efe0"), $x, $y, $w, $h)
    $g.DrawRectangle((Pen "#3d3d3d" 2), $x, $y, $w, $h)
    $g.FillRectangle((Brush "#3a3b3f"), $x + 2, $y + 2, $w - 4, 34)
    $g.DrawString($title, (FontOf "Tahoma" 14 ([System.Drawing.FontStyle]::Bold)), (Brush "#fff4df"), $x + 12, $y + 8)
    $g.FillRectangle((Brush "#c7bfae"), $x + $w - 82, $y + 8, 18, 18)
    $g.FillRectangle((Brush "#c7bfae"), $x + $w - 58, $y + 8, 18, 18)
    $g.FillRectangle((Brush "#c66a2b"), $x + $w - 34, $y + 8, 18, 18)
}

function Draw-Button($g, $x, $y, $w, $h, $text, $active = $false) {
    $fill = if ($active) { "#c66a2b" } else { "#ded7ca" }
    $fg = if ($active) { "#fff4df" } else { "#303134" }
    $g.FillRectangle((Brush $fill), $x, $y, $w, $h)
    $g.DrawRectangle((Pen "#7a756b"), $x, $y, $w, $h)
    $font = FontOf "Tahoma" 13
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString($text, $font, (Brush $fg), (New-Object System.Drawing.RectangleF $x, $y, $w, $h), $sf)
}

function Draw-LogoMark($g, $x, $y, $s) {
    $orange = Brush "#c66a2b"
    $dark = Brush "#303134"
    $cream = Brush "#f6efe0"
    $book = New-Object System.Drawing.RectangleF ($x + $s * .15), ($y + $s * .58), ($s * .70), ($s * .28)
    $g.FillRectangle($dark, $book)
    $g.FillRectangle((Brush "#fff4df"), $x + $s * .20, $y + $s * .62, $s * .26, $s * .18)
    $g.FillRectangle((Brush "#fff4df"), $x + $s * .54, $y + $s * .62, $s * .26, $s * .18)
    $points = @(
        (New-Object System.Drawing.PointF ($x + $s * .18), ($y + $s * .42)),
        (New-Object System.Drawing.PointF ($x + $s * .30), ($y + $s * .15)),
        (New-Object System.Drawing.PointF ($x + $s * .48), ($y + $s * .32)),
        (New-Object System.Drawing.PointF ($x + $s * .70), ($y + $s * .15)),
        (New-Object System.Drawing.PointF ($x + $s * .82), ($y + $s * .42)),
        (New-Object System.Drawing.PointF ($x + $s * .64), ($y + $s * .58)),
        (New-Object System.Drawing.PointF ($x + $s * .50), ($y + $s * .72)),
        (New-Object System.Drawing.PointF ($x + $s * .36), ($y + $s * .58))
    )
    $g.FillPolygon($orange, $points)
    $g.FillPolygon($cream, @(
        (New-Object System.Drawing.PointF ($x + $s * .38), ($y + $s * .48)),
        (New-Object System.Drawing.PointF ($x + $s * .50), ($y + $s * .68)),
        (New-Object System.Drawing.PointF ($x + $s * .62), ($y + $s * .48))
    ))
    $g.FillEllipse($dark, $x + $s * .36, $y + $s * .39, $s * .055, $s * .055)
    $g.FillEllipse($dark, $x + $s * .59, $y + $s * .39, $s * .055, $s * .055)
    $g.FillPolygon($dark, @(
        (New-Object System.Drawing.PointF ($x + $s * .47), ($y + $s * .51)),
        (New-Object System.Drawing.PointF ($x + $s * .53), ($y + $s * .51)),
        (New-Object System.Drawing.PointF ($x + $s * .50), ($y + $s * .56))
    ))
}

function Draw-Table($g, $x, $y, $w, $h, $headers, $rows) {
    $g.FillRectangle((Brush "#ffffff"), $x, $y, $w, $h)
    $g.DrawRectangle((Pen "#8d8679"), $x, $y, $w, $h)
    $g.FillRectangle((Brush "#3a3b3f"), $x, $y, $w, 28)
    $font = FontOf "Tahoma" 12
    $colW = [math]::Floor($w / $headers.Count)
    for ($i = 0; $i -lt $headers.Count; $i++) {
        $g.DrawString($headers[$i], $font, (Brush "#fff4df"), $x + 8 + ($i * $colW), $y + 7)
    }
    for ($r = 0; $r -lt $rows.Count; $r++) {
        $ry = $y + 30 + ($r * 28)
        if ($r % 2 -eq 0) { $g.FillRectangle((Brush "#f6efe0"), $x + 1, $ry, $w - 2, 27) }
        for ($c = 0; $c -lt $headers.Count; $c++) {
            $g.DrawString([string]$rows[$r][$c], $font, (Brush "#303134"), $x + 8 + ($c * $colW), $ry + 6)
        }
    }
}

New-Bitmap 512 512 (Join-Path $assets "logo.png") {
    param($g, $w, $h)
    $g.Clear([System.Drawing.ColorTranslator]::FromHtml("#f6efe0"))
    Draw-LogoMark $g 66 44 380
    $g.DrawString("LedgerFox", (FontOf "Tahoma" 46 ([System.Drawing.FontStyle]::Bold)), (Brush "#303134"), 88, 410)
}

New-Bitmap 1280 360 (Join-Path $assets "banner.png") {
    param($g, $w, $h)
    $g.Clear([System.Drawing.ColorTranslator]::FromHtml("#f6efe0"))
    $g.FillRectangle((Brush "#303134"), 0, 0, $w, $h)
    $g.FillRectangle((Brush "#c66a2b"), 0, 0, 22, $h)
    Draw-LogoMark $g 74 52 238
    $g.DrawString("LedgerFox", (FontOf "Tahoma" 68 ([System.Drawing.FontStyle]::Bold)), (Brush "#fff4df"), 350, 88)
    $g.DrawString("Retro Financial Manager built with Visual FoxPro", (FontOf "Tahoma" 30), (Brush "#e6d8bf"), 356, 174)
    $g.DrawString("DBF tables  |  desktop forms  |  printable reports  |  backup workflows", (FontOf "Consolas" 20), (Brush "#c66a2b"), 358, 240)
}

foreach ($size in @(16, 32, 48)) {
    New-Bitmap $size $size (Join-Path $assets "favicon-$size.png") {
        param($g, $w, $h)
        $g.Clear([System.Drawing.ColorTranslator]::FromHtml("#f6efe0"))
        Draw-LogoMark $g 1 1 ($w - 2)
    }
}

$iconPath = Join-Path $assets "favicon.ico"
$iconPngs = @(16, 32, 48) | ForEach-Object { [System.IO.File]::ReadAllBytes((Join-Path $assets "favicon-$_.png")) }
$fs = [System.IO.File]::Open($iconPath, [System.IO.FileMode]::Create)
$bw = New-Object System.IO.BinaryWriter $fs
$bw.Write([UInt16]0)
$bw.Write([UInt16]1)
$bw.Write([UInt16]3)
$offset = 6 + (16 * 3)
for ($i = 0; $i -lt 3; $i++) {
    $size = @(16, 32, 48)[$i]
    $bytes = $iconPngs[$i]
    $bw.Write([byte]$size)
    $bw.Write([byte]$size)
    $bw.Write([byte]0)
    $bw.Write([byte]0)
    $bw.Write([UInt16]1)
    $bw.Write([UInt16]32)
    $bw.Write([UInt32]$bytes.Length)
    $bw.Write([UInt32]$offset)
    $offset += $bytes.Length
}
foreach ($bytes in $iconPngs) {
    $bw.Write($bytes)
}
$bw.Close()
$fs.Close()

New-Bitmap 960 620 (Join-Path $screenshots "login.png") {
    param($g, $w, $h)
    $g.Clear([System.Drawing.ColorTranslator]::FromHtml("#d7d0c1"))
    Draw-Window $g 270 135 420 300 "LedgerFox Login"
    $g.FillRectangle((Brush "#c66a2b"), 272, 171, 416, 62)
    $g.DrawString("LedgerFox", (FontOf "Tahoma" 34 ([System.Drawing.FontStyle]::Bold)), (Brush "#fff4df"), 296, 181)
    $g.DrawString("Username", (FontOf "Tahoma" 13), (Brush "#303134"), 315, 260)
    $g.FillRectangle((Brush "#ffffff"), 425, 256, 200, 24)
    $g.DrawString("admin", (FontOf "Tahoma" 13), (Brush "#303134"), 432, 260)
    $g.DrawString("Password", (FontOf "Tahoma" 13), (Brush "#303134"), 315, 298)
    $g.FillRectangle((Brush "#ffffff"), 425, 294, 200, 24)
    $g.DrawString("*****", (FontOf "Tahoma" 13), (Brush "#303134"), 432, 298)
    Draw-Button $g 450 356 84 30 "Login" $true
    Draw-Button $g 542 356 84 30 "Cancel" $false
}

New-Bitmap 1200 760 (Join-Path $screenshots "dashboard.png") {
    param($g, $w, $h)
    $g.Clear([System.Drawing.ColorTranslator]::FromHtml("#d7d0c1"))
    Draw-Window $g 42 36 1110 670 "LedgerFox - Financial Manager"
    $g.FillRectangle((Brush "#dad3c5"), 44, 72, 166, 632)
    foreach ($item in @("Dashboard","Customers","Transactions","Categories","Reports","Backup","Settings")) {
        $i = [array]::IndexOf(@("Dashboard","Customers","Transactions","Categories","Reports","Backup","Settings"), $item)
        Draw-Button $g 62 (104 + $i * 42) 128 30 $item ($item -eq "Dashboard")
    }
    $g.DrawString("Financial Dashboard", (FontOf "Tahoma" 28 ([System.Drawing.FontStyle]::Bold)), (Brush "#303134"), 240, 100)
    $cards = @(
        @("Current Balance", '$2,450.00'), @("Receivable", '$1,800.00'), @("Payable", '$1,243.44'),
        @("Monthly Income", '$4,250.00'), @("Monthly Expenses", '$2,493.44')
    )
    for ($i=0; $i -lt $cards.Count; $i++) {
        $x = 240 + (($i % 3) * 286)
        $y = 154 + ([math]::Floor($i / 3) * 88)
        $g.FillRectangle((Brush "#ffffff"), $x, $y, 250, 62)
        $g.DrawRectangle((Pen "#8d8679"), $x, $y, 250, 62)
        $g.DrawString($cards[$i][0], (FontOf "Tahoma" 13), (Brush "#6a6255"), $x + 14, $y + 10)
        $g.DrawString($cards[$i][1], (FontOf "Tahoma" 22 ([System.Drawing.FontStyle]::Bold)), (Brush "#303134"), $x + 14, $y + 30)
    }
    Draw-Table $g 240 360 840 250 @("Date","Type","Description","Amount") @(
        @("04/12/2026","Income","Office supply invoice",'$2,450.00'),
        @("04/25/2026","Expense","Office rent",'$1,250.00'),
        @("05/02/2026","Income","Design retainer",'$1,800.00'),
        @("05/07/2026","Expense","Utility bill",'$318.44')
    )
}

New-Bitmap 1200 760 (Join-Path $screenshots "customers.png") {
    param($g, $w, $h)
    $g.Clear([System.Drawing.ColorTranslator]::FromHtml("#d7d0c1"))
    Draw-Window $g 76 50 1040 650 "Customers"
    $g.DrawString("Customers", (FontOf "Tahoma" 28 ([System.Drawing.FontStyle]::Bold)), (Brush "#303134"), 108, 102)
    $g.FillRectangle((Brush "#ffffff"), 812, 104, 190, 28)
    Draw-Button $g 1012 103 74 30 "Search" $false
    Draw-Table $g 108 154 978 260 @("ID","Name","Company","Phone","Email") @(
        @("CUS0001","Avery Brooks","Northstar Office Supply","(555) 014-1201","avery@northstar.example"),
        @("CUS0002","Marina Costa","Costa Design Studio","(555) 014-2449","marina@costadesign.example"),
        @("CUS0003","Rafael Stone","Stone Hardware","(555) 014-8871","billing@stonehardware.example")
    )
    $g.DrawString("Name", (FontOf "Tahoma" 13), (Brush "#303134"), 112, 450)
    $g.FillRectangle((Brush "#ffffff"), 190, 446, 250, 28)
    $g.DrawString("Avery Brooks", (FontOf "Tahoma" 13), (Brush "#303134"), 198, 452)
    $g.DrawString("Company", (FontOf "Tahoma" 13), (Brush "#303134"), 500, 450)
    $g.FillRectangle((Brush "#ffffff"), 590, 446, 300, 28)
    $g.DrawString("Northstar Office Supply", (FontOf "Tahoma" 13), (Brush "#303134"), 598, 452)
    foreach ($item in @("New","Edit","Save","Delete","Print List")) {
        $i = [array]::IndexOf(@("New","Edit","Save","Delete","Print List"), $item)
        Draw-Button $g (112 + $i * 96) 578 84 30 $item ($item -eq "Save")
    }
}

New-Bitmap 1200 760 (Join-Path $screenshots "transactions.png") {
    param($g, $w, $h)
    $g.Clear([System.Drawing.ColorTranslator]::FromHtml("#d7d0c1"))
    Draw-Window $g 76 50 1040 650 "Transactions"
    $g.DrawString("Transactions", (FontOf "Tahoma" 28 ([System.Drawing.FontStyle]::Bold)), (Brush "#303134"), 108, 102)
    Draw-Button $g 926 103 84 30 "Filter" $false
    Draw-Table $g 108 154 978 260 @("ID","Type","Description","Category","Amount","Paid") @(
        @("TRN0001","income","Office supply invoice","Sales",'$2,450.00',"Yes"),
        @("TRN0002","income","Design retainer","Consulting",'$1,800.00',"No"),
        @("TRN0003","expense","Office rent","Rent",'$1,250.00',"Yes"),
        @("TRN0004","expense","Utility bill","Utilities",'$318.44',"No")
    )
    foreach ($field in @("Type","Category","Amount","Description","Due Date","Customer ID","Paid")) {
        $i = [array]::IndexOf(@("Type","Category","Amount","Description","Due Date","Customer ID","Paid"), $field)
        $x = 112 + (($i % 3) * 300)
        $y = 450 + ([math]::Floor($i / 3) * 48)
        $g.DrawString($field, (FontOf "Tahoma" 13), (Brush "#303134"), $x, $y)
        $g.FillRectangle((Brush "#ffffff"), $x + 106, $y - 4, 170, 28)
    }
    Draw-Button $g 112 622 84 30 "New" $false
    Draw-Button $g 204 622 84 30 "Edit" $false
    Draw-Button $g 296 622 84 30 "Save" $true
    Draw-Button $g 388 622 100 30 "Mark Paid" $false
}

New-Bitmap 1200 760 (Join-Path $screenshots "reports.png") {
    param($g, $w, $h)
    $g.Clear([System.Drawing.ColorTranslator]::FromHtml("#d7d0c1"))
    Draw-Window $g 120 70 960 620 "Reports"
    $g.DrawString("Reports", (FontOf "Tahoma" 28 ([System.Drawing.FontStyle]::Bold)), (Brush "#303134"), 160, 122)
    $g.FillRectangle((Brush "#ffffff"), 160, 188, 300, 300)
    $g.DrawRectangle((Pen "#8d8679"), 160, 188, 300, 300)
    $reports = @("Cash flow report","Monthly summary","Receivables report","Payables report","Customer statement","Expense by category")
    for ($i=0; $i -lt $reports.Count; $i++) {
        if ($i -eq 0) { $g.FillRectangle((Brush "#c66a2b"), 162, 190 + ($i * 44), 296, 40) }
        $brush = if ($i -eq 0) { Brush "#fff4df" } else { Brush "#303134" }
        $g.DrawString($reports[$i], (FontOf "Tahoma" 15), $brush, 178, 200 + ($i * 44))
    }
    $g.FillRectangle((Brush "#ffffff"), 520, 188, 460, 300)
    $g.DrawRectangle((Pen "#8d8679"), 520, 188, 460, 300)
    $g.DrawString("LedgerFox - Cash Flow Report", (FontOf "Consolas" 18 ([System.Drawing.FontStyle]::Bold)), (Brush "#303134"), 548, 214)
    $g.DrawString('Income       $4,250.00' + "`n" + 'Expenses     $2,493.44' + "`n" + 'Net Cash     $1,756.56', (FontOf "Consolas" 17), (Brush "#303134"), 548, 270)
    Draw-Button $g 520 522 110 32 "Preview" $true
    Draw-Button $g 642 522 92 32 "Print" $false
}

Write-Host "LedgerFox assets generated in $assets and $screenshots"
