# STM32 第一个GPIO工程 —— PC13 板载LED闪烁

## 环境信息（本机已装好）

- 工具链：xPack GNU Arm Embedded GCC **15.2.1**，位于 `D:\arm-gcc\xpack-arm-none-eabi-gcc-15.2.1-1.1\bin`
  （**必须纯英文路径**——用户名含中文会导致 ld 找不到 multilib 库文件，2026-12-20 实测踩坑）
- 安装包备份：`stm32_env\downloads\xpack-gcc.zip`（335MB，GitHub xPack release）
- 为什么不是 Keil MDK：armkeil.blob/keilpack CDN 在直连+全部68个代理节点下均不可达（微软CDN封锁），
  经 Clash 规则排查确认 `windows.net → DIRECT`，无官方源可用，故采用功能等价的开源 ARM GCC 路线
- 编译时若出现 `_close/_lseek is not implemented` 警告：**无害**，是 nosys 桩函数的例行提示，本工程未用stdio

> 建议把 `D:\arm-gcc\xpack-arm-none-eabi-gcc-15.2.1-1.1\bin` 加入系统 PATH（可选），
> 或直接用 `bash build.sh`（脚本已写死路径，开箱即用）。


> 51 → STM32 的第一步。全程 **纯寄存器、零库依赖**，让你看清 STM32 与 51 最本质的三个差异：
> ① 外设要先**开时钟**才能操作；② 引脚要先**配置模式**才能用；③ 程序运行前要有一段**启动代码**搬数据、清BSS、建栈。

## 文件结构

| 文件 | 作用 |
|------|------|
| `main.c` | 业务逻辑：开GPIOC时钟 → 配置PC13推挽输出 → 循环翻转ODR |
| `startup_stm32f103.s` | 启动文件(GNU语法)：向量表 + 复制.data + 清零.bss + 跳转main |
| `stm32f103.ld` | 链接脚本：FLASH 64K@0x08000000、RAM 20K@0x20000000、栈顶`_estack` |
| `build.sh` | 一键编译脚本（git bash 运行） |
| `blink.hex/.bin/.elf` | 编译产物（build后生成） |

## 编译

```bash
cd stm32_env/stm32_blink
bash build.sh
```

预期输出 `arm-none-eabi-size` 统计表和 `OK: blink.hex 已生成`。

## 烧录（板子到手后，三选一）

**A. ST-Link V2 + OpenOCD（推荐，命令行一把梭）**
```bash
openocd -f interface/stlink.cfg -f target/stm32f1x.cfg \
        -c "program blink.hex verify reset exit"
```
接线：SWDIO=A37脚位(板载SWD两个触点)、SWCLK、GND、3.3V 四根线。

**B. 板载USB走DFU bootloader（不用任何调试器）**
Blue Pill 跳线帽 BOOT0=1、RESET、插USB → `dfu-util -a 0 -s 0x08000000 -D blink.bin` → 跳线帽回 BOOT0=0。

**C. 串口ISP（TTL模块+stm32flash）**
BOOT0=1 上电，`stm32flash -w blink.hex -g 0 /dev/ttyS9`。

## 无硬件先验证：Proteus 仿真

1. Proteus 8 里放 **STM32F103C6**（元件库搜 STM32F1 即可找到；C6/C8 内核相同，本程序不涉及大容量差异）
2. 双击芯片 → Program File 选 `blink.elf`（Proteus 吃 elf 更好）→ Clock Frequency 填 **8MHz**
3. 引脚 **PC13** 接一个 LED（阴极经 330Ω 到 PC13，阳极接 3.3V —— 低电平点亮）
4. 运行仿真 → LED 约 0.5s 周期闪烁

## 对照学习：这段代码在 51 上长什么样？

| 步骤 | 51 (你写过) | STM32 (本工程) |
|------|------------|----------------|
| 时钟 | 不用配 | `RCC_APB2ENR |= 1<<4` |
| 方向 | 准双向IO直接写 | `GPIOC_CRH` 配4bit模式 |
| 输出 | `LED = ~LED;` | `GPIOC_ODR ^= 1<<13;` |

下一步(W2)：换成 HAL 库写法 + CubeMX 生成，对比寄存器版理解"库帮你做了什么"。
