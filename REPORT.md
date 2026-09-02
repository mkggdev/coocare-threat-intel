# WinAppMgmt / CooCare5 (科迈远控) 残留安全分析

**日期**: 2026-09-02
**类型**: 运行进程清理 - 可疑服务深入分析
**发现方式**: 启动项/服务精简审计
**风险等级**: 🔴 高(伪装系统服务的远控残留)

## 摘要

系统存在 `WinAppMgmt` 服务,伪装为 "Windows Application Management Service"(Windows 应用管理服务),实为 **StarSoftComm(中国)科迈 CooCare5 远程管理软件** 的组件。主程序已卸载,但服务注册 + 21MB 残留文件仍在,以 **LocalSystem(系统最高权限)+ AUTO_START** 方式注册。

## 关键证据

| 项 | 值 |
|----|-----|
| 服务名 | WinAppMgmt |
| 显示名 | Windows Application Management Service(伪装系统服务) |
| 二进制路径 | C:\ProgramData\WinAppMgmt\WinAppMgmt.exe |
| 启动类型 | AUTO_START(开机自启) |
| 运行账户 | LocalSystem(系统最高权限) |
| 签名 | StarSoftComm(China) Ltd. (GlobalSign EV 签名) |
| 主目录 | C:\Program Files (x86)\StarSoftComm\CooCare5\ (已空,主程序已卸载) |
| 残留大小 | 21MB (ProgramData\WinAppMgmt, 63 文件) |
| 安装日期 | 2021-09-29 |

## 组件分析

### 高危组件
| 文件 | 用途 |
|------|------|
| BIOSUpdate2.exe / BIOSUpdateDownloader0521.exe | BIOS 更新下载执行(可改固件) |
| SNTool20220511.exe | 读取机器序列号 |
| RemoteUpdate.exe | 远程更新执行 |
| eFixConfig.exe | 远程修复配置 |
| CooCare.exe | 科迈远控主程序(已随主目录移除) |
| CCSetup.exe / Download.exe / CheckUpdate.exe | 远程下发安装/更新 |

### 关键配置
- `cchelper/eservice5.ini` — 服务连接配置(含远控服务器地址)
- `client.ini` — installdate=2021-09-29, runutils=1
- `Config/Function.xml` — 功能清单

## 行为评估

1. **伪装性**: 服务显示名 "Windows Application Management Service" 刻意模仿微软系统服务,普通用户难以辨别
2. **权限**: LocalSystem 账户 = Windows 最高权限,可读写任意文件、加载驱动、修改固件
3. **能力**: 含 BIOS 更新/序列号读取/远程执行模块,具备远程控制与硬件级操作能力
4. **持久化**: AUTO_START 开机自启,主程序卸载后服务注册未被清理
5. **当前状态**: 服务 Stopped,无进程运行,无网络连接,无关联计划任务——目前非活跃

## 来源推断

该机器为 HP Victus 游戏本。CooCare 通常随**企业/学校定制预装系统**或**二手电脑流转**时带入。2021-09-29 安装,距今近 5 年。主程序可能在某次清理中已卸载,但服务与 ProgramData 残留被遗漏。

## 处理方案

1. 停止并禁用 WinAppMgmt 服务
2. 删除服务注册(sc delete)
3. 删除 C:\ProgramData\WinAppMgmt 残留(21MB)
4. 删除 C:\Program Files (x86)\StarSoftComm 空目录
5. 复查无其他关联(已确认无计划任务/启动项/驱动)

## 报告路径
security/reports/20260902-winappmgmt-coocare/