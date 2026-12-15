# 机械革命 翼龙 15 Pro 黑苹果 EFI（Ryzen 7 8845H + RTX 4060 / macOS 26 Tahoe）

适用于 **机械革命 翼龙 15 Pro（MECHREVO Yilong 15 Pro，AMD Ryzen 7 8845H + NVIDIA GeForce RTX 4060 Laptop 独显直连）** 的黑苹果 OpenCore EFI 配置，已实测运行于 **macOS 26.7.3 (Tahoe)**。

> ⚠️ **使用前必读（三码已脱敏）**
> 本仓库 `EFI/OC/config.plist` 中的 `PlatformInfo -> Generic`（`SystemSerialNumber`、`MLB`、`SystemUUID`、`ROM`）已清空为占位符。
> **开机前请务必使用 [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) 或 OpenCore 官方 `macserial` 为 `MacBookPro16,2` 重新生成独享三码**（并在 [Apple 保修查询](https://checkcoverage.apple.com) 确认提示「无法验证序列号」未撞真机），并将 `ROM` 填入你本机主网卡（`en0`）的真实 MAC 地址。

---

## 硬件配置

| 组件 | 规格 / 说明 |
| :--- | :--- |
| **CPU** | AMD Ryzen 7 8845H (8C16T) |
| **独显 (dGPU)** | NVIDIA GeForce RTX 4060 Laptop GPU (8GB) — 配合 `nullmoth/nvidia-macos-driver` v3.4.1 |
| **核显 (iGPU)** | AMD Radeon 780M (RDNA 3) — 未驱动（走独显直连） |
| **屏幕** | 2560 × 1600 HiDPI @ 240Hz / 60Hz (eDP 内屏) |
| **Wi-Fi / 蓝牙** | **Intel Wi-Fi 6E AX210** (`ForbiddenItlwm` 0.7.0 + `IntelBluetoothFirmware` 2.5.0 + `BlueToolFixup` + `BTLEAdvFixup`) |
| **有线网卡** | Realtek RTL8111 (`RealtekRTL8111` 2.4.2) |
| **声卡 / 麦克风** | Conexant 内置音频（扬声器 & 麦克风正常） |
| **触控板 / 键盘** | VoodooI2C + VoodooI2CHID / VoodooPS2Controller |
| **SMBIOS** | `MacBookPro16,2` |
| **OpenCore** | `1.0.9` |
| **已测试系统** | macOS 26.7.3 (Build 25G342) |

---

## 功能支持状态

### ✅ 正常工作
- **显卡加速**：RTX 4060 独显直连，支持 **Metal 4**、硬件光追、**NVDEC 视频硬解（H.264 / HEVC / VP9 / AV1）**
- **屏幕与亮度**：2560×1600 HiDPI @ 240Hz 正常输出，支持快捷键调光与开机自动恢复记忆亮度
- **网络与隔空投送**：Wi-Fi、蓝牙、有线网、**AirDrop（`awdl0`）** 正常
- **苹果生态服务**：iCloud、App Store、**iMessage、FaceTime** 正常激活
- **外设与电源**：内置扬声器、内置麦克风、UVC 摄像头、I2C 触控板多指手势、电池电量显示、NVMe TRIM 均正常

### ❌ 已知限制 / 不支持
- **核显 Radeon 780M**：RDNA 3 核显暂无稳定日用驱动（需在 BIOS 保持独显直连模式）
- **真 S3 睡眠 / S4 深度休眠**：AMD 8845H 主板为 S0ix 架构，点击睡眠仅息屏待机（风扇仍转，按键秒亮）；**装入背包前务必彻底关机**，不要合盖直接塞包里
- **Apple Watch 自动解锁**：Intel AX210 + `ForbiddenItlwm` 当前尚未完整支持 Apple Watch 测距握手
- **部分高刷合成开销**：240Hz 下运行台前调度或重度毛玻璃网页时，`WindowServer` CPU 占用偏高（建议用 AltTab 替代台前调度，离电时可切 60Hz）

---

## 安装与配置步骤

### 1. BIOS 设置
- 开启 **独显直连（dGPU Only / Discrete Graphics）**
- 关闭 **Secure Boot**、**Fast Boot**

### 2. 生成并填入三码
编辑 `EFI/OC/config.plist` → `PlatformInfo` → `Generic`：
- `SystemSerialNumber`：替换为 `GenSMBIOS` 生成的 `MacBookPro16,2` 序列号
- `MLB`：替换为对应的 17 位主板序列号
- `SystemUUID`：替换为新生成的 UUID
- `ROM`：替换为本机有线网卡（`en0`）的 6 字节 MAC 地址

### 3. 安装 NVIDIA 显卡驱动本体
本仓库仅包含 OpenCore EFI 引导端配置，RTX 4060 驱动本体（`NVRM` / `NVRMFB` / `NVAccel` / `NVMTL`）安装在系统盘中，请前往官方项目下载 **`1401`** 安装（已验证版本 `v3.4.1`）：
- https://github.com/nullmoth/nvidia-macos-driver

### 4. 开机秒恢复亮度修复脚本（可选）
`scripts/backlight.sh` 是针对 `/Library/NullMoth/backlight.sh` 的修复版：
- 修复了原脚本用 `plutil` 读取默认 Apple NVRAM GUID 时带前缀导致取不到 `nullmoth-backlight` 的问题；
- 将开机等待 `NVRMFB` 的轮询间隔从 `2s` 缩短至 `0.2s`，实现进登录界面前即刻恢复上次亮度。

替换方式（安装完 `1401` 显卡驱动后执行）：
```bash
sudo cp -p /Library/NullMoth/backlight.sh /Library/NullMoth/backlight.sh.bak
sudo cp scripts/backlight.sh /Library/NullMoth/backlight.sh
sudo chmod 755 /Library/NullMoth/backlight.sh
sudo launchctl kickstart -k system/com.nullmoth.backlight
```

### 5. 推荐电源参数（防止写入 32GB 休眠文件与误唤醒）
```bash
sudo pmset -a hibernatemode 0 standby 0 autopoweroff 0 powernap 0 proximitywake 0 tcpkeepalive 0 womp 0
```

---

## 致谢

感谢以下优秀的开源项目与维护者：
- [Acidanthera](https://github.com/acidanthera) — OpenCore, Lilu, VirtualSMC, WhateverGreen, BrcmPatchRAM, RestrictEvents, NVMeFix, BrightnessKeys, VoodooPS2
- [nullmoth/nvidia-macos-driver](https://github.com/nullmoth/nvidia-macos-driver) — NVIDIA Turing/Ampere/Ada macOS Metal Driver
- [retropineaple/ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm) — Intel Wi-Fi AWDL / AirDrop & BTLEAdvFixup
- [OpenIntelWireless](https://github.com/OpenIntelWireless) — IntelBluetoothFirmware
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) — I2C Trackpad Driver
- [USBToolBox](https://github.com/USBToolBox) — USB Mapping
- [Mieze](https://github.com/Mieze/RTL8111_driver_for_OS_X) — RealtekRTL8111
- [1Revenger1](https://github.com/1Revenger1/ECEnabler) — ECEnabler
- [dhinakg](https://github.com/dhinakg/AMFIPass) — AMFIPass
