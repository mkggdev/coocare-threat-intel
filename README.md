# CooCare / WinAppMgmt 威胁情报与清除方案

伪装成 Windows 系统服务("Windows Application Management Service")的科迈(CooCare5)远控软件残留。

- **检测**: `detect-coocare.ps1`(管理员运行,空输出=干净)
- **清除**: 见 `README.md` 方案(停服务 → 删服务 → 删残留 → 清注册表)
- **报告**: 完整分析见 `REPORT.md`

## 快速开始

```bash
# 克隆
git clone https://github.com/makegogo-Gu/coocare-threat-intel.git
cd coocare-threat-intel

# 检测(Windows 管理员 PowerShell)
powershell -ExecutionPolicy Bypass -File detect-coocare.ps1
```

## 核心指标 (IOC)

| 类型 | 值 |
|------|-----|
| 服务名 | `WinAppMgmt` |
| 显示名 | Windows Application Management Service |
| 路径 | `C:\ProgramData\WinAppMgmt\` |
| 签名 | StarSoftComm(China) Ltd. |
| 关联目录 | `C:\Program Files (x86)\StarSoftComm\CooCare5\` |
| 高危文件 | BIOSUpdate2.exe / SNTool20220511.exe / CooCare.exe / RemoteUpdate.exe |
| 启动类型 | AUTO_START @ LocalSystem |
| 安装痕迹 | 2021-09-29 (client.ini) |

详见 `REPORT.md`。