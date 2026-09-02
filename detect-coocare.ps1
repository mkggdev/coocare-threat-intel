#!/usr/bin/env pwsh
# CooCare / WinAppMgmt 远控残留检测脚本
# 用法: 管理员 PowerShell 运行  ./detect-coocare.ps1
# 空输出 = 干净

$ioc = @{
  Services = @("WinAppMgmt")
  Paths    = @("C:\ProgramData\WinAppMgmt", "C:\Program Files (x86)\StarSoftComm")
  Files    = @("BIOSUpdate2.exe", "BIOSUpdateDownloader0521.exe", "SNTool20220511.exe",
               "RemoteUpdate.exe", "eFixConfig.exe", "CooCare.exe", "CCSetup.exe",
               "Download.exe", "CheckUpdate.exe", "appmgr_w32.exe", "appmgr_w64.exe",
               "cchelper.exe", "WinAppMgmt.exe")
  RegKeys  = @("HKLM:\SYSTEM\CurrentControlSet\Services\WinAppMgmt")
}

$found = $false

Write-Host "[*] Checking services..."
foreach ($svc in $ioc.Services) {
  $s = Get-Service -Name $svc -ErrorAction SilentlyContinue
  if ($s) {
    Write-Host "[!] FOUND service: $($s.Name) -> $($s.DisplayName)"
    $found = $true
  }
}

Write-Host "[*] Checking directories..."
foreach ($p in $ioc.Paths) {
  if (Test-Path $p) {
    Write-Host "[!] FOUND path: $p"
    $found = $true
  }
}

Write-Host "[*] Checking files..."
foreach ($base in $ioc.Paths) {
  if (Test-Path $base) {
    Get-ChildItem $base -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object {
      if ($_.Name -in $ioc.Files) {
        Write-Host "[!] FOUND file: $($_.FullName)"
        $found = $true
      }
    }
  }
}

Write-Host "[*] Checking registry..."
foreach ($k in $ioc.RegKeys) {
  if (Test-Path $k) {
    Write-Host "[!] FOUND registry key: $k"
    $found = $true
  }
}

Write-Host ""
if ($found) {
  Write-Host "[!!] INFECTED/RESIDUAL DETECTED - see above. Refer to README.md cleanup steps." -ForegroundColor Red
  exit 1
} else {
  Write-Host "[OK] Clean. No CooCare/WinAppMgmt residue found." -ForegroundColor Green
  exit 0
}