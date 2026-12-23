/* ============================================================
 * startup_stm32f103.s —— GNU as 语法的启动文件 (Cortex-M3, F103中密度)
 * 任务: 上电后 设置栈顶 -> 复制.data -> 清零.bss -> 调main
 * (Keil里这些由 startup_stm32f10x_md.s(ARM语法)+库自动完成,
 *  GCC路线必须自带, 看懂它=看懂单片机如何"开始运行C程序")
 * ============================================================ */
    .syntax unified
    .cpu cortex-m3
    .thumb

    .global g_pfnVectors
    .global Default_Handler
    .global Reset_Handler

/* ---------- 复位入口 ---------- */
    .section .isr_vector,"a",%progbits
    .type g_pfnVectors,%object
g_pfnVectors:
    .word _estack               /* 0x00: 初始栈顶 (链接脚本给出) */
    .word Reset_Handler         /* 0x04: 复位向量 */
    .word NMI_Handler
    .word HardFault_Handler
    .word MemManage_Handler
    .word BusFault_Handler
    .word UsageFault_Handler
    .word 0
    .word 0
    .word 0
    .word 0
    .word SVC_Handler
    .word DebugMon_Handler
    .word 0
    .word PendSV_Handler
    .word SysTick_Handler
    /* 外部中断 IRQ0..IRQ42 (F103中密度共43个), 全部先指向死循环 */
    .rept 43
    .word Default_Handler
    .endr
    .size g_pfnVectors, .-g_pfnVectors

/* ---------- Reset: C环境搭建 ---------- */
    .section .text.Reset_Handler
    .type Reset_Handler,%function
Reset_Handler:
    /* 1) 复制 .data 段: Flash(_sidata) -> RAM(_sdata.._edata) */
    ldr r0, =_sdata
    ldr r1, =_edata
    ldr r2, =_sidata
copy_loop:
    cmp r0, r1
    bge zero_bss
    ldr r3, [r2], #4
    str r3, [r0], #4
    b copy_loop
    /* 2) 清零 .bss 段 (_sbss.._ebss) */
zero_bss:
    ldr r0, =_sbss
    ldr r1, =_ebss
    movs r2, #0
bss_loop:
    cmp r0, r1
    bge call_main
    str r2, [r0], #4
    b bss_loop
call_main:
    bl main
    b .                      /* main不该返回, 返回则死循环 */
    .size Reset_Handler, .-Reset_Handler

/* ---------- 弱定义: 未实现的中断都进死循环 ---------- */
    .section .text.Default_Handler,"ax",%progbits
Default_Handler:
    b .
    .size Default_Handler, .-Default_Handler

    .weak NMI_Handler
    .thumb_set NMI_Handler,Default_Handler
    .weak HardFault_Handler
    .thumb_set HardFault_Handler,Default_Handler
    .weak MemManage_Handler
    .thumb_set MemManage_Handler,Default_Handler
    .weak BusFault_Handler
    .thumb_set BusFault_Handler,Default_Handler
    .weak UsageFault_Handler
    .thumb_set UsageFault_Handler,Default_Handler
    .weak SVC_Handler
    .thumb_set SVC_Handler,Default_Handler
    .weak DebugMon_Handler
    .thumb_set DebugMon_Handler,Default_Handler
    .weak PendSV_Handler
    .thumb_set PendSV_Handler,Default_Handler
    .weak SysTick_Handler
    .thumb_set SysTick_Handler,Default_Handler
