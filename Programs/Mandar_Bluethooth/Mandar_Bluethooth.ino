#include <SoftwareSerial.h>
SoftwareSerial btSerial(19, 18);  // RX, TX
volatile int encoder1_count = 0;
volatile int encoder2_count = 0;
  float a=0;
  float b=0;
  float c=0;
  float d=0;
void encoder1() { encoder1_count++; }
void encoder2() { encoder2_count++; }
//attachInterrupt(digitalPinToInterrupt(ENC_A1), encoder1, RISING);
//attachInterrupt(digitalPinToInterrupt(ENC_A2), encoder2, RISING);

void setup(){
  btSerial.begin(9600);
  Serial.begin(9600);

  }
//int frontalRaw = analogRead(SENSOR_FRONTAL);
//int lateralRaw = analogRead(SENSOR_LATERAL);
//float rpm1 = (encoder1_count * 60.0) / PPR;  
//float rpm2 = (encoder2_count * 60.0) / PPR;

unsigned long lastTime = 0;
unsigned long currentTime = 0;
unsigned long elapsedTime = 0;

void loop() {
  // Leer sensores
  //int frontalRaw = analogRead(SENSOR_FRONTAL);
  //int lateralRaw = analogRead(SENSOR_LATERAL);

  // Temporización
  currentTime = millis();
  elapsedTime = currentTime - lastTime;

  if (elapsedTime >= 50) {
    // Calcular RPM desde los encoders
//    float rpm1 = (encoder1_count * 60.0) / PPR;  
//    float rpm2 = (encoder2_count * 60.0) / PPR;
    // Enviar datos por Bluetooth
    btSerial.print(a);
    btSerial.print(",");
    btSerial.print(b);
    btSerial.print(",");
    btSerial.print(c);
    btSerial.print(",");
    btSerial.println(d);
    a++;  
    b=b+5;
    c=c+10;
    d=d+20;
    Serial.println(a);
    Serial.println(b);
    Serial.println(c);
    Serial.println(d);
    
    // Reiniciar contadores
    encoder1_count = 0;
    encoder2_count = 0;

    // Actualizar tiempo
    lastTime = currentTime;
  }
}