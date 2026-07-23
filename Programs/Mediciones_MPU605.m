clear a;
clear all
close all
t=0:1:1000;
a = arduino('COM8', 'Mega2560','Libraries', 'I2C');  % Usa tu puerto correcto

% Crear objeto MPU6050
%imu = i2csensor(a, 'I2CAddress', '0x68');  % Dirección por defecto del MPU6050
writeDigitalPin(a, 'D8', 1); 
imu = mpu6050(a);
%imu = mpu6050(a,Name,Value)
SCLPin = "D21";
SDAPin = "D20";
y_ant = 0;
alpha = 0.05;
while true
    acc = readAcceleration(imu);  % [accX, accY, accZ] en m/s^2
    
    % Cálculo de inclinaciones
    accX = acc(1);
    accY = acc(2);
    accZ = acc(3);
    
    
    pitch = atan2(-accX, sqrt(accY^2 + accZ^2)) * 180 / pi;
    %pitch_filtered = ema_filter(pitch, 0.001);
    % Filtro EMA
    pitch_filtered = alpha * pitch + (1 - alpha) * y_ant;
    y_ant= pitch_filtered;
    % Mostrar pitchd
    fprintf('\tPitch: %.2f°\n', pitch_filtered);

    
end


