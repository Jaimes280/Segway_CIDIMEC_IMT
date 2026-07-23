
clear all
close all
a = arduino('COM8','Mega2560','Libraries','rotaryEncoder');
input1 = 'D10';
input2 = 'D9';
enable = 'D8';
ppr=3300;
encoder = rotaryEncoder(a,'D2','D3',ppr);

disp("empezando escalar")
while true 
    writePWMVoltage(a, enable, 5);
    writeDigitalPin(a, input1, 0);
    writeDigitalPin(a, input2, 1);
    vel=readSpeed(encoder)*(130/36.8182);
    disp(vel)
    %vel=vel*(300/2.4643e+04); 
    %disp(vel)   
end
disp("Terminado")