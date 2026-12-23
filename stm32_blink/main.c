/* ============================================================
 * main.c —— STM32F103C8T6 第一个GPIO工程: 板载LED闪烁(PC13)
 * 纯寄存器版(不依赖任何库), 帮助建立"寄存器=硬件"的第一认知
 * 工具链: arm-none-eabi-gcc (xPack 15.2.1)
 * ============================================================ */
#include <stdint.h>

/* ---- 1. 把外设地址定义成可读的"寄存器名" ---- */
/* RCC 外设基址 0x40021000; APB2ENR 偏移 0x18: 外设时钟开关总闸 */
#define RCC_APB2ENR  (*(volatile uint32_t *)0x40021018)
/* GPIOC 外设基址 0x40011000 */
#define GPIOC_CRL    (*(volatile uint32_t *)0x40011000)  /* 管脚配置 低8位 PA0~PA7 */
#define GPIOC_CRH    (*(volatile uint32_t *)0x40011004)  /* 管脚配置 高8位 PA8~PA15 */
#define GPIOC_ODR    (*(volatile uint32_t *)0x4001100C)  /* 输出数据寄存器 */

/*
 * 为什么是 PC13?
 *  Blue Pill(F103C8T6最小系统板)板载LED接在PC13, 低电平点亮(灌电流)。
 * 复位后所有GPIO时钟默认关闭 —— 第一步必须开时钟, 否则寄存器写了没反应,
 * 这是STM32和51单片机最大的习惯差异(51不需要配时钟就能IO)。
 */

static void delay(volatile uint32_t n)
{
    while (n--) {
        __asm volatile("nop");
    }
}

int main(void)
{
    /* 2. 开 GPIOC 时钟: APB2ENR 第4位 IOPCEN = 1 */
    RCC_APB2ENR |= (1u << 4);

    /* 3. 配置 PC13 为 通用推挽输出, 速度2MHz
     *  CRH 每4bit管一个引脚: 管脚13 -> 位[23:20]
     *  4bit = CNF(高2位)|MODE(低2位)
     *  MODE=01(输出,2MHz) CNF=00(推挽) => 0b0001 = 0x1
     */
    GPIOC_CRH = (GPIOC_CRH & ~(0xFu << 20)) | (1u << 20);

    /* 4. 主循环: 翻转 ODR 第13位 */
    while (1) {
        GPIOC_ODR ^= (1u << 13);
        delay(2000000u);          /* 8MHz HSI下约0.5s */
    }
}
