#include <Wire.h>
#include <LiquidCrystal_I2C.h>

// 16x2 I2C LCD (address 0x27)
LiquidCrystal_I2C lcd(0x27, 16, 2);

// Pin configuration
int sensor1 = 2;   // Inlet flow sensor  (interrupt pin)
int sensor2 = 3;   // Outlet flow sensor (interrupt pin)
int greenLED = 8;  // Normal indicator
int redLED = 9;    // Leak indicator

// Pulse counters (updated inside interrupts)
volatile int count1 = 0;
volatile int count2 = 0;

void setup() {
  pinMode(sensor1, INPUT);
  pinMode(sensor2, INPUT);
  pinMode(greenLED, OUTPUT);
  pinMode(redLED, OUTPUT);

  attachInterrupt(digitalPinToInterrupt(sensor1), pulse1, RISING);
  attachInterrupt(digitalPinToInterrupt(sensor2), pulse2, RISING);

  lcd.init();
  lcd.backlight();
}

void loop() {
  count1 = 0;
  count2 = 0;

  // Count pulses for 1 second
  delay(1000);

  lcd.clear();
  lcd.setCursor(0, 0);
  lcd.print("S1:");
  lcd.print(count1);

  lcd.setCursor(0, 1);
  lcd.print("S2:");
  lcd.print(count2);

  // Threshold = 5 pulses
  if (abs(count1 - count2) <= 5) {
    lcd.setCursor(8, 0);
    lcd.print("OK");
    digitalWrite(greenLED, HIGH);
    digitalWrite(redLED, LOW);
  } else {
    lcd.setCursor(8, 0);
    lcd.print("LEAK");
    digitalWrite(greenLED, LOW);
    digitalWrite(redLED, HIGH);
    delay(300);
    digitalWrite(redLED, LOW);
    delay(300);
  }
}

void pulse1() { count1++; }
void pulse2() { count2++; }
