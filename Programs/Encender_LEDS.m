clear a;
clear all
close all
t=0:1:1000;
a = arduino('COM9', 'Mega2560','Libraries', 'I2C');  % Usa tu puerto correcto

LED1 = 'D22';
LED2 = 'D24';
while true

     writeDigitalPin(a, LED1, 1);
     writeDigitalPin(a, LED2, 0);
     fprintf('\t LED1 \n');
     pause(0.5);
     writeDigitalPin(a, LED1, 0);
     writeDigitalPin(a, LED2, 1);
     fprintf('\t LED2 \n');
     pause(0.5);

end