@echo off
REM ============================================================
REM  build.bat - double-click to compile, same as pressing F7 in Keil
REM  output: blink.hex / blink.bin / blink.elf
REM ============================================================
set TC=D:\arm-gcc\xpack-arm-none-eabi-gcc-15.2.1-1.1\bin
cd /d "%~dp0"
set FLAGS=-mcpu=cortex-m3 -mthumb -O1 -Wall -ffunction-sections -fdata-sections

echo [1/4] compile main.c ...
"%TC%\arm-none-eabi-gcc" %FLAGS% -c main.c -o main.o        || goto :err
echo [2/4] compile startup_stm32f103.s ...
"%TC%\arm-none-eabi-gcc" %FLAGS% -c startup_stm32f103.s -o startup.o || goto :err
echo [3/4] link blink.elf ...
"%TC%\arm-none-eabi-gcc" %FLAGS% -T stm32f103.ld -Wl,--gc-sections -Wl,-Map=blink.map main.o startup.o -o blink.elf -specs=nosys.specs || goto :err
echo [4/4] make hex/bin ...
"%TC%\arm-none-eabi-objcopy" -O ihex   blink.elf blink.hex  || goto :err
"%TC%\arm-none-eabi-objcopy" -O binary  blink.elf blink.bin  || goto :err
echo.
echo ============ FLASH / RAM usage ============
"%TC%\arm-none-eabi-size" blink.elf
echo.
echo SUCCESS: blink.hex is ready.  (close this window)
pause
exit /b 0

:err
echo.
echo BUILD FAILED, read the error above.
pause
exit /b 1
