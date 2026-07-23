clear a;
clear all
close all
   t=0:1:1000;
   a = arduino('COM8', 'Mega2560','Libraries','rotaryEncoder');
   n=[];
   i=1;
   M1_IN1 = 'D7';
   M1_IN2 = 'D8';
   M2_IN1 = 'D6';
   M2_IN2 = 'D5';
   EPWM = 'D9';

   ENC_M1 = 'D3';
   ENC_M2 = 'D2';

   marcas = 22;                           % Agujeros en el disco
   tiempo_muestreo = 1;                   % Duración de muestreo en segundos
   % Medir pulsos durante 1 segundo
   while(true)
     %rpm = readSpeed(encoder);
     %n(i)=rpm;
     %print
     i=i+1;
     writeDigitalPin(a, M1_IN1, 1);
     writeDigitalPin(a, M1_IN2, 0);
     writeDigitalPin(a, M2_IN1, 1);
     writeDigitalPin(a, M2_IN2, 0);
     writePWMDutyCycle(a,EPWM,0.5);

     rpm_actual = medirRPM(a, ENC_M2, marcas, tiempo_muestreo);
     fprintf('RPM: %.2f\n', rpm_actual);
   end