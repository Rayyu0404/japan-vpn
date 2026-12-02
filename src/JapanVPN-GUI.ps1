# Japan VPN — 圖形介面版（VPN Gate 免費公益線路 + Windows 內建 L2TP/IPsec）
param([string]$Snapshot, [string]$AppIcon)

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$ConnName = 'VPNGate-Japan'
$ApiUrl   = 'http://www.vpngate.net/api/iphone/'

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Japan VPN" Width="960" Height="680" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" ResizeMode="NoResize" WindowStartupLocation="CenterScreen"
        FontFamily="Segoe UI Variable Text, Segoe UI, Microsoft JhengHei UI" UseLayoutRounding="True"
        TextOptions.TextFormattingMode="Display">
  <Window.Resources>
    <Style x:Key="Card" TargetType="Border">
      <Setter Property="Background" Value="White"/>
      <Setter Property="CornerRadius" Value="12"/>
      <Setter Property="Padding" Value="18"/>
      <Setter Property="BorderBrush" Value="#E5E5EA"/>
      <Setter Property="BorderThickness" Value="1"/>
    </Style>
    <Style x:Key="Pill" TargetType="Button">
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Height" Value="44"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bd" CornerRadius="10" Background="{TemplateBinding Background}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="bd" Property="Opacity" Value="0.88"/></Trigger>
              <Trigger Property="IsPressed" Value="True"><Setter TargetName="bd" Property="Opacity" Value="0.7"/></Trigger>
              <Trigger Property="IsEnabled" Value="False"><Setter TargetName="bd" Property="Opacity" Value="0.45"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Link" TargetType="Button">
      <Setter Property="Foreground" Value="#007AFF"/>
      <Setter Property="FontSize" Value="12"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="bd" Background="Transparent" Padding="0,2"><ContentPresenter/></Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="bd" Property="Opacity" Value="0.7"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Seg" TargetType="RadioButton">
      <Setter Property="FontSize" Value="12"/>
      <Setter Property="Foreground" Value="#1C1C1E"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="RadioButton">
            <Border x:Name="b" CornerRadius="7" Padding="16,4" Background="Transparent">
              <ContentPresenter HorizontalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsChecked" Value="True">
                <Setter TargetName="b" Property="Background" Value="White"/>
                <Setter TargetName="b" Property="Effect">
                  <Setter.Value><DropShadowEffect BlurRadius="4" ShadowDepth="1" Opacity="0.15"/></Setter.Value>
                </Setter>
              </Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="ListBoxItem">
      <Setter Property="HorizontalContentAlignment" Value="Stretch"/>
      <Setter Property="FocusVisualStyle" Value="{x:Null}"/>
      <Setter Property="Margin" Value="0,1"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ListBoxItem">
            <Border x:Name="b" CornerRadius="8" Padding="10,8" Background="Transparent"><ContentPresenter/></Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#F2F2F7"/></Trigger>
              <Trigger Property="IsSelected" Value="True"><Setter TargetName="b" Property="Background" Value="#E3EEFF"/></Trigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style TargetType="ScrollBar">
      <Setter Property="Width" Value="8"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="ScrollBar">
            <Track x:Name="PART_Track" IsDirectionReversed="True">
              <Track.Thumb>
                <Thumb>
                  <Thumb.Template>
                    <ControlTemplate TargetType="Thumb"><Border CornerRadius="3" Background="#C7C7CC" Margin="1,2"/></ControlTemplate>
                  </Thumb.Template>
                </Thumb>
              </Track.Thumb>
            </Track>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="WinBtn" TargetType="Button">
      <Setter Property="Width" Value="30"/>
      <Setter Property="Height" Value="26"/>
      <Setter Property="FontFamily" Value="Segoe Fluent Icons, Segoe MDL2 Assets"/>
      <Setter Property="FontSize" Value="10"/>
      <Setter Property="Foreground" Value="#6E6E73"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border x:Name="b" CornerRadius="7" Background="Transparent">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
            <ControlTemplate.Triggers>
              <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Background" Value="#E5E5EA"/></Trigger>
              <MultiTrigger>
                <MultiTrigger.Conditions>
                  <Condition Property="IsMouseOver" Value="True"/>
                  <Condition Property="Tag" Value="close"/>
                </MultiTrigger.Conditions>
                <Setter TargetName="b" Property="Background" Value="#FF3B30"/>
                <Setter Property="Foreground" Value="White"/>
              </MultiTrigger>
            </ControlTemplate.Triggers>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
    </Style>
    <Style x:Key="Hdr" TargetType="TextBlock">
      <Setter Property="FontSize" Value="11"/>
      <Setter Property="Foreground" Value="#8E8E93"/>
      <Setter Property="Cursor" Value="Hand"/>
    </Style>
  </Window.Resources>

  <Grid>
    <Border Margin="16" CornerRadius="14" Background="#F5F5F7">
      <Border.Effect><DropShadowEffect BlurRadius="28" ShadowDepth="6" Direction="270" Opacity="0.22"/></Border.Effect>
    </Border>
    <Border Margin="16" CornerRadius="14" Background="#F5F5F7" BorderBrush="#D1D1D6" BorderThickness="1">
      <Grid>
        <Grid.RowDefinitions><RowDefinition Height="46"/><RowDefinition Height="*"/></Grid.RowDefinitions>

        <Grid x:Name="TitleBar" Background="Transparent">
          <StackPanel Orientation="Horizontal" Margin="20,0" VerticalAlignment="Center">
            <Image x:Name="AppIcon" Width="18" Height="18" Margin="0,0,8,0" RenderOptions.BitmapScalingMode="HighQuality"/>
            <TextBlock Text="Japan VPN" VerticalAlignment="Center" FontWeight="SemiBold" FontSize="13" Foreground="#3A3A3C"/>
          </StackPanel>
          <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,12,0">
            <Button x:Name="BtnMin" Style="{StaticResource WinBtn}" Content="&#xE921;" ToolTip="最小化"/>
            <Button x:Name="BtnClose" Style="{StaticResource WinBtn}" Tag="close" Content="&#xE8BB;" Margin="4,0,0,0" ToolTip="關閉（會自動中斷 VPN）"/>
          </StackPanel>
        </Grid>

        <Grid Grid.Row="1" Margin="18,2,18,18">
          <Grid.ColumnDefinitions><ColumnDefinition Width="300"/><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>

          <StackPanel Grid.Column="0">
            <Border Style="{StaticResource Card}">
              <StackPanel>
                <StackPanel Orientation="Horizontal">
                  <Ellipse x:Name="StatusDot" Width="10" Height="10" Fill="#C7C7CC" VerticalAlignment="Center"/>
                  <TextBlock x:Name="StatusText" Text="未連線" FontSize="24" FontWeight="SemiBold" Margin="10,0,0,0" Foreground="#1C1C1E"/>
                </StackPanel>
                <TextBlock x:Name="ServerText" Text="從右側選一條線路，或直接按連線自動挑選" Foreground="#8E8E93" FontSize="12" Margin="0,6,0,0" TextWrapping="Wrap"/>
                <Border Height="1" Background="#E5E5EA" Margin="0,16"/>
                <Grid>
                  <Grid.ColumnDefinitions><ColumnDefinition Width="64"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                  <Grid.RowDefinitions><RowDefinition/><RowDefinition/></Grid.RowDefinitions>
                  <TextBlock Text="IP 位址" Foreground="#8E8E93" FontSize="12"/>
                  <TextBlock x:Name="IpText" Grid.Column="1" Text="—" FontSize="13" Foreground="#1C1C1E" HorizontalAlignment="Right"/>
                  <TextBlock Grid.Row="1" Text="所在地" Foreground="#8E8E93" FontSize="12" Margin="0,8,0,0"/>
                  <TextBlock x:Name="LocText" Grid.Row="1" Grid.Column="1" Text="—" FontSize="13" Foreground="#1C1C1E" HorizontalAlignment="Right" Margin="0,8,0,0"/>
                </Grid>
                <Button x:Name="ConnectBtn" Style="{StaticResource Pill}" Background="#007AFF" Content="連線" Margin="0,20,0,0"/>
                <TextBlock x:Name="MsgText" Foreground="#FF3B30" FontSize="12" TextWrapping="Wrap" Margin="0,8,0,0"/>
                <Button x:Name="FixBtn" Style="{StaticResource Link}" Content="一直連不上（錯誤 809）？點此修復" HorizontalAlignment="Left" Visibility="Collapsed"/>
              </StackPanel>
            </Border>

            <Border Style="{StaticResource Card}" Margin="0,14,0,0">
              <StackPanel>
                <TextBlock Text="即時傳輸" FontWeight="SemiBold" FontSize="14" Foreground="#1C1C1E"/>
                <Grid Margin="0,12,0,0">
                  <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition/></Grid.ColumnDefinitions>
                  <StackPanel>
                    <TextBlock Text="↓ 下載" Foreground="#007AFF" FontSize="11" FontWeight="SemiBold"/>
                    <TextBlock x:Name="DownText" Text="0 B/s" FontSize="22" FontWeight="SemiBold" Foreground="#1C1C1E"/>
                  </StackPanel>
                  <StackPanel Grid.Column="1">
                    <TextBlock Text="↑ 上傳" Foreground="#34C759" FontSize="11" FontWeight="SemiBold"/>
                    <TextBlock x:Name="UpText" Text="0 B/s" FontSize="22" FontWeight="SemiBold" Foreground="#1C1C1E"/>
                  </StackPanel>
                </Grid>
                <Border CornerRadius="8" Background="#F7F8FA" Margin="0,14,0,0" Padding="0,6">
                  <Canvas x:Name="Chart" Height="70" ClipToBounds="True">
                    <Polygon x:Name="DownArea" Fill="#22007AFF"/>
                    <Polyline x:Name="DownLine" Stroke="#007AFF" StrokeThickness="1.8" StrokeLineJoin="Round"/>
                    <Polyline x:Name="UpLine" Stroke="#34C759" StrokeThickness="1.8" StrokeLineJoin="Round"/>
                  </Canvas>
                </Border>
                <Grid Margin="0,12,0,0">
                  <TextBlock x:Name="TotalText" Text="本次 ↓ 0 B · ↑ 0 B" Foreground="#8E8E93" FontSize="12"/>
                  <TextBlock x:Name="TimeText" Text="00:00:00" Foreground="#8E8E93" FontSize="12" HorizontalAlignment="Right"/>
                </Grid>
              </StackPanel>
            </Border>
          </StackPanel>

          <Border Grid.Column="2" Style="{StaticResource Card}" Padding="14,16,8,12">
            <Grid>
              <Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
              <Grid Margin="4,0,10,0">
                <StackPanel Orientation="Horizontal" VerticalAlignment="Center">
                  <TextBlock Text="線路" FontSize="20" FontWeight="SemiBold" Foreground="#1C1C1E"/>
                  <TextBlock x:Name="CountText" Text="" FontSize="12" Foreground="#8E8E93" VerticalAlignment="Bottom" Margin="8,0,0,3"/>
                </StackPanel>
                <StackPanel Orientation="Horizontal" HorizontalAlignment="Right" VerticalAlignment="Center">
                  <Button x:Name="RefreshBtn" Style="{StaticResource Link}" Content="↻ 重新整理" Margin="0,0,14,0" VerticalAlignment="Center"/>
                  <Border Background="#E9E9EE" CornerRadius="9" Padding="2">
                    <StackPanel Orientation="Horizontal">
                      <RadioButton x:Name="SegJP" Style="{StaticResource Seg}" Content="日本" IsChecked="True" GroupName="seg"/>
                      <RadioButton x:Name="SegAll" Style="{StaticResource Seg}" Content="全部國家" GroupName="seg"/>
                    </StackPanel>
                  </Border>
                </StackPanel>
              </Grid>

              <Grid Grid.Row="1" Margin="14,14,22,4">
                <Grid.ColumnDefinitions><ColumnDefinition Width="52"/><ColumnDefinition Width="*"/><ColumnDefinition Width="70"/><ColumnDefinition Width="130"/><ColumnDefinition Width="60"/></Grid.ColumnDefinitions>
                <TextBlock Text="地區" Style="{StaticResource Hdr}" Cursor="Arrow"/>
                <TextBlock x:Name="HdrScore" Grid.Column="1" Text="線路 · 推薦排序 ▾" Style="{StaticResource Hdr}"/>
                <TextBlock x:Name="HdrPing" Grid.Column="2" Text="延遲" Style="{StaticResource Hdr}"/>
                <TextBlock x:Name="HdrSpeed" Grid.Column="3" Text="頻寬" Style="{StaticResource Hdr}"/>
                <TextBlock x:Name="HdrUsers" Grid.Column="4" Text="在線" Style="{StaticResource Hdr}"/>
              </Grid>

              <ListBox x:Name="ServerList" Grid.Row="2" BorderThickness="0" Background="Transparent" Padding="0,0,6,0"
                       ScrollViewer.HorizontalScrollBarVisibility="Disabled">
                <ListBox.ItemTemplate>
                  <DataTemplate>
                    <Grid>
                      <Grid.ColumnDefinitions><ColumnDefinition Width="52"/><ColumnDefinition Width="*"/><ColumnDefinition Width="70"/><ColumnDefinition Width="130"/><ColumnDefinition Width="60"/></Grid.ColumnDefinitions>
                      <Border CornerRadius="5" Background="#EFEFF4" HorizontalAlignment="Left" VerticalAlignment="Center" Padding="7,2">
                        <TextBlock Text="{Binding CC}" FontSize="11" FontWeight="SemiBold" Foreground="#3A3A3C"/>
                      </Border>
                      <StackPanel Grid.Column="1" VerticalAlignment="Center">
                        <TextBlock Text="{Binding Host}" FontSize="13" Foreground="#1C1C1E"/>
                        <TextBlock Text="{Binding Sub}" FontSize="11" Foreground="#8E8E93" Margin="0,1,0,0"/>
                      </StackPanel>
                      <StackPanel Grid.Column="2" Orientation="Horizontal" VerticalAlignment="Center">
                        <Ellipse Width="6" Height="6" Fill="{Binding PingColor}" Margin="0,0,6,0"/>
                        <TextBlock Text="{Binding PingText}" FontSize="12" Foreground="#3A3A3C"/>
                      </StackPanel>
                      <StackPanel Grid.Column="3" VerticalAlignment="Center">
                        <TextBlock Text="{Binding SpeedText}" FontSize="12" Foreground="#1C1C1E"/>
                        <Grid Width="110" Height="4" HorizontalAlignment="Left" Margin="0,4,0,0">
                          <Border Background="#E5E5EA" CornerRadius="2"/>
                          <Border Background="#007AFF" CornerRadius="2" HorizontalAlignment="Left" Width="{Binding Bar}"/>
                        </Grid>
                      </StackPanel>
                      <TextBlock Grid.Column="4" Text="{Binding Sessions}" FontSize="12" Foreground="#3A3A3C" VerticalAlignment="Center"/>
                    </Grid>
                  </DataTemplate>
                </ListBox.ItemTemplate>
              </ListBox>

              <TextBlock x:Name="UpdatedText" Grid.Row="3" Margin="6,10,0,0" FontSize="11" Foreground="#8E8E93"
                         Text="雙擊線路即可直接連線 · 線路來源：VPN Gate（筑波大學公益專案）"/>
            </Grid>
          </Border>
        </Grid>
      </Grid>
    </Border>
  </Grid>
</Window>
'@

$win = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$ui = @{}
$xaml.SelectNodes('//*[@*[local-name()="Name"]]') | ForEach-Object {
    $n = $_.Attributes | Where-Object { $_.LocalName -eq 'Name' } | Select-Object -First 1
    $ui[$n.Value] = $win.FindName($n.Value)
}

# 視窗與工作列圖示（由 Japan VPN.exe 傳入）
if ($AppIcon -and (Test-Path $AppIcon)) {
    try {
        $img = New-Object Windows.Media.Imaging.BitmapImage
        $img.BeginInit(); $img.UriSource = New-Object Uri $AppIcon; $img.CacheOption = 'OnLoad'; $img.EndInit()
        $win.Icon = $img; $ui.AppIcon.Source = $img
    } catch {}
}

# ---------- helpers ----------
$bc = New-Object Windows.Media.BrushConverter
function B($c) { $bc.ConvertFromString($c) }

function Format-Bytes([double]$b) {
    if ($b -ge 1GB) { '{0:N2} GB' -f ($b / 1GB) }
    elseif ($b -ge 1MB) { '{0:N1} MB' -f ($b / 1MB) }
    elseif ($b -ge 1KB) { '{0:N0} KB' -f ($b / 1KB) }
    else { '{0:N0} B' -f $b }
}

$CountryNames = @{ JP='日本'; TW='台灣'; HK='香港'; CN='中國'; KR='韓國'; US='美國'; SG='新加坡'; TH='泰國'; VN='越南'; RU='俄羅斯'; GB='英國'; DE='德國' }

function Get-VpnIf {
    [Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() |
        Where-Object { $_.Name -eq $ConnName -and $_.OperationalStatus -eq 'Up' } | Select-Object -First 1
}

# 背景工作（避免卡住介面）
$script:Tasks = New-Object System.Collections.ArrayList
function Start-Bg([scriptblock]$Work, $Arg, [scriptblock]$Done) {
    $ps = [powershell]::Create()
    [void]$ps.AddScript($Work).AddArgument($Arg)
    [void]$script:Tasks.Add([pscustomobject]@{ PS = $ps; H = $ps.BeginInvoke(); Done = $Done })
}

# ---------- state ----------
$script:State   = 'idle'
$script:All     = @()
$script:SortKey = 'Score'
$script:CurSrv  = $null
$script:Dial    = $null
$script:DownHist = New-Object 'System.Collections.Generic.List[double]'
$script:UpHist   = New-Object 'System.Collections.Generic.List[double]'
$script:Base = $null; $script:Last = $null
$script:Watch = New-Object Diagnostics.Stopwatch
$script:Loaded = $false

function Set-State($s) {
    $script:State = $s
    switch ($s) {
        'idle'       { $ui.StatusDot.Fill = B '#C7C7CC'; $ui.StatusText.Text = '未連線';   $ui.ConnectBtn.Content = '連線';     $ui.ConnectBtn.Background = B '#007AFF' }
        'connecting' { $ui.StatusDot.Fill = B '#FF9F0A'; $ui.StatusText.Text = '連線中…'; $ui.ConnectBtn.Content = '取消';     $ui.ConnectBtn.Background = B '#8E8E93' }
        'connected'  { $ui.StatusDot.Fill = B '#34C759'; $ui.StatusText.Text = '已連線';   $ui.ConnectBtn.Content = '中斷連線'; $ui.ConnectBtn.Background = B '#FF3B30' }
    }
}

function Show-Msg($text, [switch]$Info) {
    $ui.MsgText.Text = $text
    $ui.MsgText.Foreground = if ($Info) { B '#8E8E93' } else { B '#FF3B30' }
}

function Update-IP {
    $ui.IpText.Text = '查詢中…'; $ui.LocText.Text = '…'
    # country.is：開源、免金鑰的 IP 國家查詢服務 (https://country.is)
    Start-Bg { Invoke-RestMethod -TimeoutSec 10 'https://api.country.is/' } $null {
        param($r)
        if ($r -and $r.ip) {
            $ui.IpText.Text = $r.ip
            $name = $CountryNames[[string]$r.country]; if (-not $name) { $name = $r.country }
            $ui.LocText.Text = $name
        } else { $ui.IpText.Text = '—'; $ui.LocText.Text = '查詢失敗' }
    }
}

# ---------- server list ----------
function Update-List {
    $items = $script:All
    if ($ui.SegJP.IsChecked) { $items = $items | Where-Object { $_.CC -eq 'JP' } }
    $items = switch ($script:SortKey) {
        'Ping'     { $items | Sort-Object PingVal }
        'Speed'    { $items | Sort-Object SpeedVal -Descending }
        'Sessions' { $items | Sort-Object SessVal }
        default    { $items | Sort-Object ScoreVal -Descending }
    }
    $ui.ServerList.ItemsSource = @($items)
    $ui.CountText.Text = "共 $(@($items).Count) 條"
    $labels = @{ Score = 'HdrScore'; Ping = 'HdrPing'; Speed = 'HdrSpeed'; Sessions = 'HdrUsers' }
    $base   = @{ HdrScore = '線路 · 推薦排序'; HdrPing = '延遲'; HdrSpeed = '頻寬'; HdrUsers = '在線' }
    foreach ($k in $base.Keys) {
        $on = ($labels[$script:SortKey] -eq $k)
        $ui[$k].Text = $base[$k] + $(if ($on) { ' ▾' } else { '' })
        $ui[$k].Foreground = if ($on) { B '#007AFF' } else { B '#8E8E93' }
    }
}

function Import-Servers($raw) {
    $lines = @($raw -split "`r?`n" | Where-Object { $_ -and $_ -notmatch '^\*' })
    $lines[0] = $lines[0].TrimStart('#')
    $rows = @($lines | ConvertFrom-Csv | Where-Object { $_.IP -and $_.CountryShort })
    $max = ($rows | ForEach-Object { [double]$_.Speed } | Measure-Object -Maximum).Maximum
    if (-not $max) { $max = 1 }
    $script:All = foreach ($r in $rows) {
        $ping = 0; [void][int]::TryParse($r.Ping, [ref]$ping)
        $pv = if ($ping -gt 0) { $ping } else { 9999 }
        $mbps = [double]$r.Speed / 1e6
        $days = [math]::Floor([double]$r.Uptime / 86400000)
        $cn = $CountryNames[$r.CountryShort]; if (-not $cn) { $cn = $r.CountryLong }
        [pscustomobject]@{
            CC = $r.CountryShort; Host = $r.HostName; IP = $r.IP
            Sub = "$($r.IP) · $cn · 已運行 $days 天"
            PingVal = $pv
            PingText = if ($ping -gt 0) { "$ping ms" } else { '—' }
            PingColor = if ($ping -le 0) { '#C7C7CC' } elseif ($ping -lt 30) { '#34C759' } elseif ($ping -lt 80) { '#FF9F0A' } else { '#FF3B30' }
            SpeedVal = $mbps
            SpeedText = '{0:N1} Mbps' -f $mbps
            Bar = [string][int][math]::Max(3, [math]::Round($mbps * 1e6 / $max * 110))
            SessVal = [int]$r.NumVpnSessions
            Sessions = [string]$r.NumVpnSessions
            ScoreVal = [int64]$r.Score
        }
    }
    Update-List
    $ui.UpdatedText.Text = "更新於 $(Get-Date -Format 'HH:mm') · 雙擊線路即可直接連線 · 來源：VPN Gate（筑波大學公益專案）"
}

function Update-Servers {
    $ui.CountText.Text = '正在取得線路…'
    $ui.RefreshBtn.IsEnabled = $false
    Start-Bg { param($u) (Invoke-WebRequest -UseBasicParsing -TimeoutSec 25 $u).Content } $ApiUrl {
        param($r)
        $ui.RefreshBtn.IsEnabled = $true
        if ($r) {
            try { Import-Servers $r; $script:Loaded = $true } catch { $ui.CountText.Text = '線路資料解析失敗' }
        } else { $ui.CountText.Text = '取得線路失敗，請按重新整理' }
    }
}

# ---------- connect / disconnect ----------
function Stop-Vpn {
    if ($script:Dial -and -not $script:Dial.HasExited) { try { $script:Dial.Kill() } catch {} }
    $script:Dial = $null
    Start-Process rasdial -ArgumentList "`"$ConnName`" /disconnect" -WindowStyle Hidden -Wait
}

function Start-Connect($srv) {
    if (-not $srv) { Show-Msg '目前沒有可用線路，請先重新整理。'; return }
    Show-Msg ''; $ui.FixBtn.Visibility = 'Collapsed'
    Stop-Vpn
    try {
        Remove-VpnConnection -Name $ConnName -Force -ErrorAction SilentlyContinue
        Add-VpnConnection -Name $ConnName -ServerAddress $srv.IP -TunnelType L2tp -L2tpPsk 'vpn' `
            -AuthenticationMethod MSChapv2 -EncryptionLevel Optional -Force -ErrorAction Stop -WarningAction SilentlyContinue | Out-Null
    } catch { Show-Msg "建立 VPN 設定失敗：$($_.Exception.Message)"; return }
    $script:CurSrv = $srv
    $ui.ServerText.Text = "正在連到 $($srv.Host)（$($srv.IP)）"
    $p = Start-Process rasdial -ArgumentList "`"$ConnName`" vpn vpn" -WindowStyle Hidden -PassThru
    $null = $p.Handle
    $script:Dial = $p
    $script:DialStart = Get-Date
    Set-State 'connecting'
}

function Disconnect-Now([string]$why = '') {
    Stop-Vpn
    Set-State 'idle'
    $ui.ServerText.Text = '從右側選一條線路，或直接按連線自動挑選'
    $ui.DownText.Text = '0 B/s'; $ui.UpText.Text = '0 B/s'
    $script:Watch.Reset()
    if ($why) { Show-Msg $why }
    Update-IP
}

function Complete-Connect {
    Set-State 'connected'
    $s = $script:CurSrv
    $ui.ServerText.Text = if ($s) { "$($s.Host) · $($s.IP)" } else { '已有 VPN 連線' }
    $script:DownHist.Clear(); $script:UpHist.Clear()
    $script:Base = $null; $script:Last = $null
    $script:Watch.Restart()
    Show-Msg '連線成功，可以打開日本網站了。' -Info
    Update-IP
}

$ErrMsg = @{
    809 = '伺服器沒回應（L2TP 可能被路由器擋住）。換一條線路試試；若每條都這樣，請點下方修復。'
    691 = '這條線路拒絕登入，換一條試試。'
    868 = '找不到伺服器，換一條試試。'
    800 = '無法建立連線，換一條試試。'
}

# ---------- chart ----------
function Update-Chart {
    $w = $ui.Chart.ActualWidth; $h = $ui.Chart.ActualHeight
    if ($w -le 0) { return }
    $vals = @($script:DownHist) + @($script:UpHist)
    $m = ($vals | Measure-Object -Maximum).Maximum
    $max = [math]::Max(4KB, $m * 1.2)
    $step = $w / 59
    foreach ($pair in @(@($script:DownHist, $ui.DownLine, $true), @($script:UpHist, $ui.UpLine, $false))) {
        $hist = $pair[0]
        $pts = New-Object Windows.Media.PointCollection
        $area = New-Object Windows.Media.PointCollection
        $n = $hist.Count
        if ($n -gt 0) { $area.Add((New-Object Windows.Point ($w - ($n - 1) * $step), $h)) }
        for ($i = 0; $i -lt $n; $i++) {
            $x = $w - ($n - 1 - $i) * $step
            $y = $h - 2 - ($hist[$i] / $max) * ($h - 8)
            $pt = New-Object Windows.Point $x, $y
            $pts.Add($pt); $area.Add($pt)
        }
        if ($n -gt 0) { $area.Add((New-Object Windows.Point $w, $h)) }
        $pair[1].Points = $pts
        if ($pair[2]) { $ui.DownArea.Points = $area }
    }
}

function Add-Sample($down, $up) {
    $script:DownHist.Add($down); $script:UpHist.Add($up)
    while ($script:DownHist.Count -gt 60) { $script:DownHist.RemoveAt(0); $script:UpHist.RemoveAt(0) }
    Update-Chart
}

# ---------- timers ----------
$fast = New-Object Windows.Threading.DispatcherTimer
$fast.Interval = [TimeSpan]::FromMilliseconds(200)
$fast.Add_Tick({
    for ($i = $script:Tasks.Count - 1; $i -ge 0; $i--) {
        $t = $script:Tasks[$i]
        if ($t.H.IsCompleted) {
            $script:Tasks.RemoveAt($i)
            $res = $null
            try { $out = $t.PS.EndInvoke($t.H); if ($out.Count -gt 0) { $res = $out[0] } } catch {}
            $t.PS.Dispose()
            try { & $t.Done $res } catch {}
        }
    }
    if ($script:State -eq 'connecting' -and $script:Dial) {
        if ($script:Dial.HasExited) {
            $code = $script:Dial.ExitCode; $script:Dial = $null
            if ($code -eq 0) { Complete-Connect }
            else {
                Set-State 'idle'
                $ui.ServerText.Text = '從右側選一條線路，或直接按連線自動挑選'
                $m = $ErrMsg[[int]$code]; if (-not $m) { $m = "連線失敗（錯誤 $code），換一條線路試試。" }
                Show-Msg $m
                if ($code -eq 809) { $ui.FixBtn.Visibility = 'Visible' }
            }
        } elseif (((Get-Date) - $script:DialStart).TotalSeconds -gt 40) {
            Disconnect-Now '連線逾時，換一條線路試試。'
        }
    }
})

$slow = New-Object Windows.Threading.DispatcherTimer
$slow.Interval = [TimeSpan]::FromSeconds(1)
$slow.Add_Tick({
    if ($script:State -ne 'connected') { return }
    $if = Get-VpnIf
    if (-not $if) { Disconnect-Now 'VPN 連線已中斷。'; return }
    try { $st = $if.GetIPStatistics(); $rx = [double]$st.BytesReceived; $tx = [double]$st.BytesSent } catch { return }
    $now = $script:Watch.Elapsed.TotalSeconds
    if (-not $script:Base) { $script:Base = @($rx, $tx); $script:Last = @($rx, $tx, $now); return }
    $dt = [math]::Max(0.2, $now - $script:Last[2])
    $down = [math]::Max(0, ($rx - $script:Last[0]) / $dt)
    $up   = [math]::Max(0, ($tx - $script:Last[1]) / $dt)
    $script:Last = @($rx, $tx, $now)
    $ui.DownText.Text = (Format-Bytes $down) + '/s'
    $ui.UpText.Text   = (Format-Bytes $up) + '/s'
    $ui.TotalText.Text = "本次 ↓ $(Format-Bytes ($rx - $script:Base[0])) · ↑ $(Format-Bytes ($tx - $script:Base[1]))"
    $ui.TimeText.Text = $script:Watch.Elapsed.ToString('hh\:mm\:ss')
    Add-Sample $down $up
})

# ---------- events ----------
$ui.TitleBar.Add_MouseLeftButtonDown({ $win.DragMove() })
$ui.BtnClose.Add_Click({ $win.Close() })
$ui.BtnMin.Add_Click({ $win.WindowState = 'Minimized' })

$ui.ConnectBtn.Add_Click({
    switch ($script:State) {
        'idle' {
            $srv = $ui.ServerList.SelectedItem
            if (-not $srv) { $srv = @($ui.ServerList.ItemsSource) | Select-Object -First 1 }
            Start-Connect $srv
        }
        'connecting' { Disconnect-Now }
        'connected'  { Disconnect-Now }
    }
})
$ui.ServerList.Add_MouseDoubleClick({
    $srv = $ui.ServerList.SelectedItem
    if ($srv) { Start-Connect $srv }
})
$ui.RefreshBtn.Add_Click({ Update-Servers })
$ui.SegJP.Add_Checked({ Update-List })
$ui.SegAll.Add_Checked({ Update-List })
$ui.HdrScore.Add_MouseLeftButtonUp({ $script:SortKey = 'Score'; Update-List })
$ui.HdrPing.Add_MouseLeftButtonUp({ $script:SortKey = 'Ping'; Update-List })
$ui.HdrSpeed.Add_MouseLeftButtonUp({ $script:SortKey = 'Speed'; Update-List })
$ui.HdrUsers.Add_MouseLeftButtonUp({ $script:SortKey = 'Sessions'; Update-List })

$ui.FixBtn.Add_Click({
    $msg = "這會修改一項 Windows 網路設定（允許 L2TP 穿過路由器 NAT），需要管理員權限，完成後要重新開機才會生效。`n`n要繼續嗎？"
    if ([Windows.MessageBox]::Show($msg, '修復錯誤 809', 'YesNo', 'Question') -eq 'Yes') {
        $cmd = "Set-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Services\PolicyAgent' -Name AssumeUDPEncapsulationContextOnSendRule -Value 2 -Type DWord"
        try {
            Start-Process powershell -Verb RunAs -WindowStyle Hidden -ArgumentList "-NoProfile -Command $cmd" -Wait
            [Windows.MessageBox]::Show('已完成。請重新開機後再連線。', '修復錯誤 809') | Out-Null
        } catch { Show-Msg '已取消（需要管理員權限）。' }
    }
})

$win.Add_Closing({
    $fast.Stop(); $slow.Stop()
    if ($script:State -ne 'idle') { Stop-Vpn }
})

# ---------- start ----------
Set-State 'idle'
if (Get-VpnIf) { Complete-Connect } else { Update-IP }
Update-Servers
$fast.Start(); $slow.Start()

if ($Snapshot) {
    # 測試用：在螢幕外開窗，等線路載入後輸出截圖
    $win.WindowStartupLocation = 'Manual'; $win.Left = -5000; $win.Top = 0
    $snap = New-Object Windows.Threading.DispatcherTimer
    $snap.Interval = [TimeSpan]::FromSeconds(1)
    $script:SnapTicks = 0
    $snap.Add_Tick({
        $script:SnapTicks++
        if (($script:Loaded -and $script:SnapTicks -ge 3) -or $script:SnapTicks -ge 30) {
            $snap.Stop()
            $rnd = New-Object Random 7
            for ($i = 0; $i -lt 60; $i++) { Add-Sample ([math]::Abs([math]::Sin($i / 6)) * 3MB + $rnd.Next(0, 600KB)) ($rnd.Next(20KB, 300KB)) }
            $ui.DownText.Text = '2.4 MB/s'; $ui.UpText.Text = '180 KB/s'
            $win.UpdateLayout()
            $c = $win.Content
            $bmp = New-Object Windows.Media.Imaging.RenderTargetBitmap ([int]($c.ActualWidth * 1.5)), ([int]($c.ActualHeight * 1.5)), 144, 144, ([Windows.Media.PixelFormats]::Pbgra32)
            $bmp.Render($c)
            $enc = New-Object Windows.Media.Imaging.PngBitmapEncoder
            $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bmp))
            $fs = [IO.File]::Create($Snapshot); $enc.Save($fs); $fs.Close()
            $win.Close()
        }
    })
    $snap.Start()
}

[void]$win.ShowDialog()
