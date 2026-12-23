/* esp32s3_blink.ino —— ESP32-S3 第一课
 * 目标: GPIO5 接的LED每0.5s闪烁 + 串口打印
 * 硬件: ESP32-S3-DevKitC(或任意S3板), 板上Wokwi仿真接LED到GPIO5
 * 说明: Arduino框架下 ESP32 的 digitalWrite 和51/STM32用法一致,
 *       但底层已经是 FreeRTOS: delay() 内部让出CPU给其他任务
 */

#define LED_PIN 5
#define BTN_PIN 0      // S3 板载 BOOT 键(GPIO0, 按下接地)

void setup() {
  Serial.begin(115200);              // USB口即原生串口(S3特性, 经典款要CH340)
  pinMode(LED_PIN, OUTPUT);
  pinMode(BTN_PIN, INPUT_PULLUP);
  Serial.println("Hello ESP32-S3! built with arduino-cli");
}

void loop() {
  digitalWrite(LED_PIN, HIGH);
  Serial.printf("LED ON  | button=%d | uptime=%lus\n",
                digitalRead(BTN_PIN), millis() / 1000);
  delay(500);                        // 按住BOOT键会打印 button=0
  digitalWrite(LED_PIN, LOW);
  delay(500);
}
