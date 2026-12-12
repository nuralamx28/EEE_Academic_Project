#include <Wire.h>
#include <QMC5883LCompass.h>
#include "BluetoothSerial.h"

QMC5883LCompass compass;
BluetoothSerial SerialBT;

#define BUZZER 25  

int offsetX = 0, offsetY = 0, offsetZ = 0;

void setup() {
  Serial.begin(115200);
  SerialBT.begin("ESP32_Magnet");

  Wire.begin();
  compass.init();

  pinMode(BUZZER, OUTPUT);

  // 🔥 Calibration (startup এ)
  long sumX = 0, sumY = 0, sumZ = 0;

  for (int i = 0; i < 100; i++) {
    compass.read();
    sumX += compass.getX();
    sumY += compass.getY();
    sumZ += compass.getZ();
    delay(50);
  }

  offsetX = sumX / 100;
  offsetY = sumY / 100;
  offsetZ = sumZ / 100;
}

void loop() {

  compass.read();

  float x = compass.getX() - offsetX;
  float y = compass.getY() - offsetY;
  float z = compass.getZ() - offsetZ;

  float B = sqrt(x*x + y*y + z*z);

  String status;


  if (B < 1500) {
    status = "SAFE";
    digitalWrite(BUZZER, LOW);   
  }
  else if (B < 3200) {
    status = "UNSAFE";
    
    
    digitalWrite(BUZZER, HIGH);
    delay(300);
    digitalWrite(BUZZER, LOW);
    delay(100);
  }
  else {
    // Danger mode
  for(int i = 0; i < 15; i++) {   // 20 bar fast beep
    digitalWrite(BUZZER, HIGH);
    delay(50);   // ON time (50ms)
    digitalWrite(BUZZER, LOW);
    delay(10);   // OFF time (50ms)
    status = "DANGER";
  }

  }

  // 📡 Send data to App
  SerialBT.print(B);
  SerialBT.print(",");
  SerialBT.println(status);

  Serial.print("B: ");
  Serial.print(B);
  Serial.print(" Status: ");
  Serial.println(status);

  delay(1000);
}