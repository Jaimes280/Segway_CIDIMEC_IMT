#include <Wire.h>
#include <Adafruit_MPU6050.h>
#include <Adafruit_Sensor.h>
#include <math.h>

Adafruit_MPU6050 mpu;

void setup() {
  Serial.begin(9600);
  while (!Serial)
    delay(10);  // Espera al puerto serial

  // Inicializa I2C y el sensor MPU6050
  if (!mpu.begin()) {
    Serial.println("No se pudo encontrar el MPU6050");
    while (1) delay(10);
  }

  Serial.println("MPU6050 listo");
  delay(1000);
}

void loop() {
  sensors_event_t a, g, temp;
  mpu.getEvent(&a, &g, &temp);

  float accX = a.acceleration.x;
  float accY = a.acceleration.y;
  float accZ = a.acceleration.z;

  // Cálculo de inclinaciones
  float roll  = atan2(accY, accZ) * 180.0 / PI;
  float pitch = atan2(-accX, sqrt(accY * accY + accZ * accZ)) * 180.0 / PI;


  Serial.print("°\tPitch: ");
  Serial.print(pitch);
  Serial.println("°");

  delay(100);
}