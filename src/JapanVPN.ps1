# 日本 VPN 一键工具 (基于筑波大学 VPN Gate 免费公益项目)
# 使用 Windows 内置的 L2TP/IPsec，不需要安装任何软件。
param([switch]$ListOnly)

$ConnName = "VPNGate-Japan"
$ApiUrls  = @("http://www.vpngate.net/api/iphone/")

function Get-JapanServers {
    foreach ($url in $ApiUrls) {
        try {
            $raw = (Invoke-WebRequest -UseBasicParsing -TimeoutSec 25 $url).Content
            $lines = $raw -split "`r?`n" | Where-Object { $_ -and $_ -notmatch '^\*' }
            $lines[0] = $lines[0].TrimStart('#')
            $list = $lines | ConvertFrom-Csv
            return $list | Where-Object { $_.CountryShort -eq 'JP' } |
                Sort-Object { [int64]$_.Score } -Descending
        } catch { Write-Host "  获取服务器列表失败: $url" -ForegroundColor DarkYellow }
    }
    return @()
}

function Show-MyIP {
    try {
        $info = Invoke-RestMethod -TimeoutSec 10 "https://api.country.is/"
        Write-Host ("  当前 IP: {0}   国家/地区: {1}" -f $info.ip, $info.country) -ForegroundColor Cyan
        return $info.country
    } catch { Write-Host "  无法查询当前 IP" -ForegroundColor DarkYellow }
}

function Disconnect-JP {
    rasdial $ConnName /disconnect | Out-Null
    Write-Host "  已断开 VPN。" -ForegroundColor Green
}

function Connect-JP {
    Write-Host "  正在获取日本服务器列表..."
    $servers = @(Get-JapanServers)
    if ($servers.Count -eq 0) { Write-Host "  没有拿到任何日本服务器，请稍后再试。" -ForegroundColor Red; return }
    Write-Host ("  找到 {0} 台日本服务器，按评分依次尝试..." -f $servers.Count)

    rasdial $ConnName /disconnect 2>$null | Out-Null
    $saw809 = $false
    $i = 0
    foreach ($s in ($servers | Select-Object -First 10)) {
        $i++
        Write-Host ("  [{0}/10] {1}  ping {2}ms  速度 {3} Mbps ..." -f $i, $s.IP, $s.Ping, [math]::Round([int64]$s.Speed/1000000,1)) -NoNewline

        Remove-VpnConnection -Name $ConnName -Force -ErrorAction SilentlyContinue
        Add-VpnConnection -Name $ConnName -ServerAddress $s.IP -TunnelType L2tp `
            -L2tpPsk "vpn" -AuthenticationMethod MSChapv2 -EncryptionLevel Optional `
            -Force -WarningAction SilentlyContinue | Out-Null

        $out = rasdial $ConnName vpn vpn 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  成功!" -ForegroundColor Green
            Start-Sleep 2
            Show-MyIP | Out-Null
            Write-Host "  现在可以打开日本网站了。用完记得选 [2] 断开。" -ForegroundColor Green
            return
        }
        if ($LASTEXITCODE -eq 809) { $saw809 = $true }
        Write-Host ("  失败 (错误 {0})" -f $LASTEXITCODE) -ForegroundColor DarkGray
    }
    Write-Host "  前 10 台都没连上。" -ForegroundColor Red
    if ($saw809) {
        Write-Host "  出现错误 809：通常是你的路由器 NAT 导致 L2TP 被挡。" -ForegroundColor Yellow
        Write-Host "  请在菜单选 [4] 修复一次（需要管理员权限，修复后重启电脑）。" -ForegroundColor Yellow
    }
}

function Fix-NAT {
    $cmd = "Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\PolicyAgent' -Name AssumeUDPEncapsulationContextOnSendRule -Value 2 -Type DWord"
    Start-Process powershell -Verb RunAs -ArgumentList "-NoProfile -Command $cmd" -Wait
    Write-Host "  已写入设置。请重启电脑后再连接。" -ForegroundColor Green
}

if ($ListOnly) {
    Get-JapanServers | Select-Object -First 10 IP, Score, Ping, @{n='Mbps';e={[math]::Round([int64]$_.Speed/1000000,1)}}, NumVpnSessions | Format-Table
    return
}

while ($true) {
    Write-Host ""
    Write-Host "========= 日本 VPN 一键工具 (VPN Gate) =========" -ForegroundColor Magenta
    Write-Host "  [1] 连接日本 VPN"
    Write-Host "  [2] 断开 VPN"
    Write-Host "  [3] 查看当前 IP 所在地"
    Write-Host "  [4] 修复错误 809 (只需做一次, 需管理员)"
    Write-Host "  [Q] 退出"
    $c = Read-Host "请选择"
    switch ($c.ToUpper()) {
        '1' { Connect-JP }
        '2' { Disconnect-JP }
        '3' { Show-MyIP | Out-Null }
        '4' { Fix-NAT }
        'Q' { exit }
    }
}
