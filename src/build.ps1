# 重新產生圖示並編譯 "Japan VPN.exe"（放在上一層資料夾）
$ErrorActionPreference = 'Stop'
$src = $PSScriptRoot
$out = Join-Path (Split-Path $src) 'Japan VPN.exe'
Add-Type -AssemblyName System.Drawing

function New-IconPng([int]$s) {
    $bmp = New-Object Drawing.Bitmap $s, $s
    $g = [Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $r = $s * 0.22; $m = [math]::Max(0, $s * 0.02); $w = $s - 2 * $m
    $path = New-Object Drawing.Drawing2D.GraphicsPath
    $path.AddArc($m, $m, 2*$r, 2*$r, 180, 90)
    $path.AddArc($m + $w - 2*$r, $m, 2*$r, 2*$r, 270, 90)
    $path.AddArc($m + $w - 2*$r, $m + $w - 2*$r, 2*$r, 2*$r, 0, 90)
    $path.AddArc($m, $m + $w - 2*$r, 2*$r, 2*$r, 90, 90)
    $path.CloseFigure()
    $grad = New-Object Drawing.Drawing2D.LinearGradientBrush (New-Object Drawing.PointF 0,0), (New-Object Drawing.PointF $s,$s), ([Drawing.Color]::FromArgb(255,52,146,255)), ([Drawing.Color]::FromArgb(255,94,92,230))
    $g.FillPath($grad, $path)

    # 地球
    $c = $s / 2; $R = $s * 0.29
    $pen = New-Object Drawing.Pen ([Drawing.Color]::White), ([math]::Max(1.2, $s * 0.05))
    $g.DrawEllipse($pen, $c - $R, $c - $R, 2*$R, 2*$R)
    $thin = New-Object Drawing.Pen ([Drawing.Color]::FromArgb(235,255,255,255)), ([math]::Max(1, $s * 0.035))
    $g.DrawEllipse($thin, $c - $R*0.45, $c - $R, $R*0.9, 2*$R)
    $clip = New-Object Drawing.Drawing2D.GraphicsPath; $clip.AddEllipse($c - $R, $c - $R, 2*$R, 2*$R)
    $g.SetClip($clip)
    $g.DrawLine($thin, $c - $R, $c, $c + $R, $c)
    if ($s -ge 32) {
        $g.DrawLine($thin, $c - $R, $c - $R*0.5, $c + $R, $c - $R*0.5)
        $g.DrawLine($thin, $c - $R, $c + $R*0.5, $c + $R, $c + $R*0.5)
    }
    $g.ResetClip(); $g.Dispose()
    $ms = New-Object IO.MemoryStream
    $bmp.Save($ms, [Drawing.Imaging.ImageFormat]::Png); $bmp.Dispose()
    return ,$ms.ToArray()
}

# 多尺寸 ICO（內含 PNG）
$sizes = 16, 24, 32, 48, 64, 128, 256
$pngs = foreach ($z in $sizes) { ,(New-IconPng $z) }
$ico = New-Object IO.MemoryStream
$bw = New-Object IO.BinaryWriter $ico
$bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
    $z = $sizes[$i]; $b = if ($z -ge 256) { 0 } else { $z }
    $bw.Write([byte]$b); $bw.Write([byte]$b); $bw.Write([byte]0); $bw.Write([byte]0)
    $bw.Write([uint16]1); $bw.Write([uint16]32)
    $bw.Write([uint32]$pngs[$i].Length); $bw.Write([uint32]$offset)
    $offset += $pngs[$i].Length
}
foreach ($p in $pngs) { $bw.Write($p) }
$bw.Flush()
[IO.File]::WriteAllBytes("$src\icon.ico", $ico.ToArray())

# 腳本存成 UTF-8 BOM（PowerShell 5.1 才讀得懂中文）
$gui = "$src\JapanVPN-GUI.ps1"
$text = [IO.File]::ReadAllText($gui, [Text.Encoding]::UTF8)
[IO.File]::WriteAllText("$src\app.ps1", $text, (New-Object Text.UTF8Encoding $true))

$csc = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $csc /nologo /target:winexe /codepage:65001 /win32icon:"$src\icon.ico" `
    /reference:System.Windows.Forms.dll `
    /resource:"$src\app.ps1",app.ps1 /resource:"$src\icon.ico",icon.ico `
    /out:"$out" "$src\Launcher.cs"
if ($LASTEXITCODE -ne 0) { throw "compile failed" }
Remove-Item "$src\app.ps1"
"Built: $out"
