# stm32-esp32-learning

嵌入式学习代码库

| 目录 | 内容 | 工具链 |
|------|------|--------|
| `stm32_blink/` | STM32F103 第一课：纯寄存器版 PC13 LED 闪烁（含启动文件+链接脚本，零库依赖） | arm-none-eabi-gcc 15.2.1 (xPack) |
| `esp32s3_blink/` | ESP32-S3 第一课：LED+串口+按键（含 Wokwi 仿真连线图） | arduino-cli + esp32 core 3.3.13 |

## 快速开始

**STM32**（需 arm-gcc 于 `D:\arm-gcc`）：双击 `stm32_blink/build.bat` → 生成 `blink.hex`

**ESP32-S3**：
```bat
cd esp32s3_blink
D:\esp32\cli.cmd compile --fqbn esp32:esp32:esp32s3 --build-path build --export-binaries .
```
或直接把 `.ino` 粘贴到 [wokwi.com](https://wokwi.com/projects/new/esp32-s3-devkitc-1) 在线仿真。

## 学习路线

51单片机(已完成: DS18B20温度报警, 模块化) → STM32(进行中) → ESP32(进行中) → FreeRTOS → (方向待定: 考研/嵌入式Linux)

仓库说明：随学习进度逐周添加工程目录（W2起按计划表推进：中断→定时器→UART→I2C/OLED...）
