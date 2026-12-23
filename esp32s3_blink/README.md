# ESP32-S3 工程包 (Arduino框架 + Wokwi仿真)

## 目录结构

```
D:\esp32\
 ├─ bin\arduino-cli.exe        命令行IDE核心(编译/烧录/库管理)
 ├─ cfg.yaml                   配置(数据目录全部指D盘, 避开中文路径)
 ├─ data\                      esp32核心板包安装位置
 ├─ downloads\                 19个依赖包缓存(共1.2GB, 装完可留作离线备份)
 └─ projects\esp32s3_blink\    ← 你真正用的工程文件夹
     ├─ esp32s3_blink.ino        源码: LED闪烁+串口+按键读取
     ├─ diagram.json             Wokwi连线图(GPIO5→330Ω→LED)
     ├─ wokwi.toml               VSCode插件用的固件指向
     └─ build\                   编译产物(.bin/.elf)
```

## ✅ 本机验证记录（2026-12-23）

- 核心: esp32:esp32@3.3.13 已装（含 Xtensa/RISC-V 双工具链、esptool 5.3.1、openocd）
- 编译: `exit=0` → Sketch uses 303668 bytes (23%) of program storage space
- 产物: `build\esp32s3_blink.ino.bin/.elf/.merged.bin` + bootloader(0x0)/partitions(0x8000)/nvs(0x9000)/app(0x10000)
- **重要**: 一切 arduino-cli 调用都走 `D:\esp32\cli.cmd`（它自动设置数据目录环境变量）。
  直接调 exe 会退回 C 盘中文路径安装 → Xtensa 链接器报 `cannot find -lesp_phy: Invalid argument`

## 三条命令走天下

```bat
:: 1. 编译（先cd进工程, --build-path是相对当前目录的）
cd /d D:\esp32\projects\esp32s3_blink
D:\esp32\cli.cmd compile --fqbn esp32:esp32:esp32s3 --build-path build --export-binaries .

:: 2. 烧录（板子到手, Type-C插上, 设备管理器看COM号）
D:\esp32\cli.cmd upload --fqbn esp32:esp32:esp32s3 -p COMx .

:: 3. 串口监视（板子跑起来后看 printf 输出）
D:\esp32\cli.cmd monitor -p COMx --timestamp --config serial_monitor.dtr=false
```

手动烧录（upload失败时用底层 esptool 直刷）：

```bat
D:\esp32\data\packages\esp32\tools\esptool_py\5.3.1\esptool.exe --chip esp32s3 -p COMx -b 921600 --before default_reset --after hard_reset write_flash 0x0 build\esp32s3_blink.ino.bin 0x8000 build\esp32s3_blink.ino.partitions.bin 0x10000 build\esp32s3_blink.ino.bin
```
（更省事: 直接 `write_flash 0x0 build\esp32s3_blink.ino.merged.bin` —— 整片镜像一个文件）

## Wokwi 在线仿真（现在就能玩, 零安装）

1. 打开 https://wokwi.com/projects/new/esp32-s3-devkitc-1 （直连可用）
2. 把 `esp32s3_blink.ino` 内容粘进代码区
3. 点 Run → LED 500ms 闪烁，右下串口终端滚动打印；**按住板上 BOOT 键**（仿真里鼠标点）看 `button=0`
4. 进阶：改引脚号、改闪烁间隔，立即生效

## 用本地编译的固件仿真（验证本地链路100%可用）

装 VSCode → 扩展搜 **Wokwi Simulator** → 打开本文件夹 → F1 "Wokwi: Start Simulator"
（wokwi.toml 已指向 build\ 里的产物, 本地编译→本地仿真闭环）

## 和 STM32 工程对照着学（重点体会）

| 概念 | STM32寄存器版 | ESP32 Arduino版 |
|------|--------------|-----------------|
| 时钟 | 手动开 RCC_APB2ENR | `pinMode` 里库帮你开了 |
| GPIO | CRH 4bit位域操作 | 一行 `pinMode(5, OUTPUT)` |
| 主循环 | while(1) 死磕 | loop() 背后是 FreeRTOS 任务 |
| 延时 | nop循环硬等 | `delay()` 让出CPU(tick中断调度) |
| 串口 | USART+寄存器/库 | `Serial.begin(115200)` 直接走USB |

## S3板子到货后

- 买 **ESP32-S3-DevKitC-1 (N16R8, Type-C)** 约¥20-25
- S3 原生USB：插上即串口，**不需要CH340驱动**（经典款ESP32才要装驱动）
- 第一次烧录若报波特率错，加参数 `--fqbn esp32:esp32:esp32s3:UploadSpeed=921600`

## 下一步练习阶梯

1. 把 BOOT 键(GPIO0)做成"长按3秒切换闪烁频率" → 状态机思维
2. 仿真加 DHT11 → 移植你51项目的温湿度逻辑（数据手册读时序的部分直接复用）
3. WiFi联网（Wokwi支持仿真WiFi）→ MQTT上传 → 接到你做过的那个网页上
