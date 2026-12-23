#!/bin/bash
# build.sh —— 一键编译烧录文件 (git bash 里运行: bash build.sh)
set -e
cd "$(dirname "$0")"

# 工具链必须放在纯英文路径(Windows下中文用户名会破坏ld的multilib搜索)
TC="/d/arm-gcc/xpack-arm-none-eabi-gcc-15.2.1-1.1/bin"
CROSS="$TC/arm-none-eabi"

FLAGS="-mcpu=cortex-m3 -mthumb -O1 -Wall -ffunction-sections -fdata-sections"

echo "[1/4] 编译 main.c"
"${CROSS}-gcc" $FLAGS -c main.c -o main.o

echo "[2/4] 编译 startup_stm32f103.s"
"${CROSS}-gcc" $FLAGS -c startup_stm32f103.s -o startup.o

echo "[3/4] 链接生成 blink.elf"
"${CROSS}-gcc" $FLAGS -T stm32f103.ld -Wl,--gc-sections -Wl,-Map=blink.map \
    main.o startup.o -o blink.elf -specs=nosys.specs

echo "[4/4] 转出烧录文件 blink.hex / blink.bin"
"${CROSS}-objcopy" -O ihex blink.elf blink.hex
"${CROSS}-objcopy" -O binary blink.elf blink.bin

echo "---- 空间占用 ----"
"${CROSS}-size" blink.elf
echo "OK: blink.hex 已生成"
