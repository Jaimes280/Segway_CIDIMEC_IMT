clear;
clear all;
close all;

% Configuración Arduino y sensor
a = arduino('COM9', 'Mega2560', 'Libraries', {'I2C'});
imu = mpu6050(a);

% Pines motores
M1_IN1 = 'D7'; M1_IN2 = 'D8';
M2_IN1 = 'D6'; M2_IN2 = 'D5';
EPWM   = 'D9';

% Variables
alpha = 0.5;
y_ant = 0;
dt = 0.01;  % 100 Hz para prueba

disp("🧪 Modo de prueba activado: control sin PID...");

while true
    % Leer y filtrar pitch
    acc = readAcceleration(imu);
    accX = acc(1); accY = acc(2); accZ = acc(3);
    pitch = atan2(-accX, sqrt(accY^2 + accZ^2)) * 180 / pi;
    pitch_filtered = alpha * pitch + (1 - alpha) * y_ant;
    y_ant = pitch_filtered;

    % Control simple por umbral
    if pitch_filtered > 5
        % Adelante
        writeDigitalPin(a, M1_IN1, 1); writeDigitalPin(a, M1_IN2, 0);
        writeDigitalPin(a, M2_IN1, 1); writeDigitalPin(a, M2_IN2, 0);
        sentido = 'adelante';
    elseif pitch_filtered < -5
        % Atrás
        writeDigitalPin(a, M1_IN1, 0); writeDigitalPin(a, M1_IN2, 1);
        writeDigitalPin(a, M2_IN1, 0); writeDigitalPin(a, M2_IN2, 1);
        sentido = 'atrás';
    else
        % Detenido
        writeDigitalPin(a, M1_IN1, 0); writeDigitalPin(a, M1_IN2, 0);
        writeDigitalPin(a, M2_IN1, 0); writeDigitalPin(a, M2_IN2, 0);
        sentido = 'detenido';
    end

    % PWM básico
    pwm = min(abs(pitch_filtered) / 20, 0.5);  % Normalización
    if pwm < 0.1
        pwm = 0;
    end
    writePWMDutyCycle(a, EPWM, pwm);

    % Mostrar info
    fprintf('Pitch: %.2f° | PWM: %.2f | %s\n', ...
        pitch_filtered, pwm, sentido);

    pause(dt);
end