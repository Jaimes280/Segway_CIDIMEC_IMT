#include <Wire.h>
#include <Adafruit_MPU6050.h>
#include <Adafruit_Sensor.h>
#include <math.h>

Adafruit_MPU6050 mpu;

#include <SoftwareSerial.h>
SoftwareSerial btSerial(19, 18);  // RX, TX
volatile int encoder1_count = 0;
volatile int encoder2_count = 0;
  float alpha=0.122;
  float y_ant=0;
  float pitch_filtered=0;
  float d=0;
void encoder1() { encoder1_count++; }
void encoder2() { encoder2_count++; }
//attachInterrupt(digitalPinToInterrupt(ENC_A1), encoder1, RISING);
//attachInterrupt(digitalPinToInterrupt(ENC_A2), encoder2, RISING);

void setup(){
  btSerial.begin(9600);
  Serial.begin(9600);
    while (!Serial)
    delay(10);  // Espera al puerto serial

  // Inicializa I2C y el sensor MPU6050
  if (!mpu.begin()) {
    Serial.println("No se pudo encontrar el MPU6050");
    while (1) delay(10);
  }

  }

unsigned long lastTime = 0;
unsigned long currentTime = 0;
unsigned long elapsedTime = 0;

void loop() {
  // Leer sensores MPU6050  
  sensors_event_t a, g, temp;
  mpu.getEvent(&a, &g, &temp);

  float accX = a.acceleration.x;
  float accY = a.acceleration.y;
  float accZ = a.acceleration.z;

  // Cálculo de inclinaciones
  float roll  = atan2(accY, accZ) * 180.0 / PI;
  float pitch = atan2(-accX, sqrt(accY * accY + accZ * accZ)) * 180.0 / PI;


  // Temporización
  currentTime = millis();
  elapsedTime = currentTime - lastTime;

  if (elapsedTime >= 50) {
    // Calcular RPM desde los encoders
//    float rpm1 = (encoder1_count * 60.0) / PPR;  
//    float rpm2 = (encoder2_count * 60.0) / PPR;
    pitch_filtered = alpha * pitch + (1 - alpha) * y_ant;
    y_ant= pitch_filtered;
    // Enviar datos por Bluetooth

    btSerial.print(0);
    btSerial.print(",");
    btSerial.println(pitch);


    Serial.println(pitch);

    
    // Reiniciar contadores
    encoder1_count = 0;
    encoder2_count = 0;

    // Actualizar tiempo
    lastTime = currentTime;
  }
}