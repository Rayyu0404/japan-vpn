# Japan VPN

一個 Windows 小工具：一鍵連線到 [VPN Gate](https://www.vpngate.net/) 的免費公益 VPN 線路（預設列出日本線路），並即時顯示傳輸速度。

- 不需要安裝任何軟體，使用 Windows 內建的 L2TP/IPsec
- 列出所有線路的延遲、頻寬與在線人數，可排序、可切換「日本／全部國家」
- 即時下載／上傳速度與 60 秒曲線圖、本次連線流量與時間
- 關閉視窗時自動中斷 VPN

> 本專案是獨立的第三方工具，**與 VPN Gate、筑波大學、SoftEther Corporation 沒有任何關係**，也未經其背書。

## 下載與使用

1. 到 [Releases](../../releases) 下載 `Japan-VPN.exe`
2. 雙擊執行。第一次可能出現「Windows 已保護您的電腦」（程式沒有付費數位簽章），按「其他資訊 → 仍要執行」
3. 選一條線路後按「連線」，或直接雙擊線路

**需求**：Windows 10 / 11。

**如果每條線路都出現錯誤 809**：表示路由器的 NAT 擋住了 L2TP。點畫面上的「點此修復」（需要管理員權限，會把登錄值 `HKLM\SYSTEM\CurrentControlSet\Services\PolicyAgent\AssumeUDPEncapsulationContextOnSendRule` 設為 `2`），重新開機後再試。

## 使用前請先了解

### VPN Gate 的使用規範與紀錄

線路來自 VPN Gate —— 筑波大學的學術實驗專案，伺服器由世界各地的志願者提供。使用前請閱讀並遵守：

- [VPN Gate 概要](https://www.vpngate.net/en/about_overview.aspx)
- [Anti-Abuse Policy（防濫用政策）](https://www.vpngate.net/en/about_abuse.aspx)
- [FAQ](https://www.vpngate.net/en/about_faq.aspx)

重點：

- **VPN Gate 會留紀錄。** 依其防濫用政策，連線紀錄（包含你的真實來源 IP、連線時間、流量，以及造訪的網域）會保存三個月以上；各志願伺服器也會保存封包標頭紀錄。在有法律依據時，這些紀錄可能提供給執法單位。**VPN Gate 不是匿名服務**，請勿用於任何違法或濫用用途。
- 除了官方伺服器之外，線路由志願者營運。瀏覽一般網站沒有問題，但建議不要在連線時登入網路銀行等重要帳號。
- 這是學術實驗，線路可能隨時消失，服務不保證持續。

### 其他網站的條款與當地法律

- 部分影音網站的服務條款限制或禁止使用 VPN 觀看，請自行確認並遵守你所使用網站的條款。
- 請遵守你所在地區關於 VPN 使用的法律。

### 本工具連到的網路服務

| 服務 | 用途 |
|---|---|
| `http://www.vpngate.net/api/iphone/` | 取得公開的 VPN Gate 線路清單（每次開啟或按「重新整理」時） |
| `https://api.country.is/` | 顯示你目前的 IP 與所在國家（[country.is](https://country.is)，開源、免金鑰） |
| 你選擇的 VPN Gate 伺服器 | VPN 連線本身 |

本工具不收集、不上傳任何使用者資料。

## 從原始碼建置

```powershell
powershell -ExecutionPolicy Bypass -File src\build.ps1
```

會在專案根目錄產生 `Japan VPN.exe`（使用 Windows 內建的 .NET Framework `csc.exe` 編譯，不需安裝其他工具）。

| 檔案 | 說明 |
|---|---|
| `src/JapanVPN-GUI.ps1` | 主程式（PowerShell + WPF 介面） |
| `src/Launcher.cs` | exe 啟動器，內嵌主程式與圖示 |
| `src/build.ps1` | 產生圖示並編譯 exe |
| `src/JapanVPN.ps1` | 文字選單版（舊版） |

## 授權

[MIT](LICENSE)。VPN Gate 線路與其服務的使用，仍須遵守 VPN Gate 自身的規範。
