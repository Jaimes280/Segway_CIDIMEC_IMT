clear;
clear all;
close all;

a = arduino('COM9', 'Mega2560', 'Libraries', {'I2C'});

% MPU6050
imu = mpu6050(a);

% Pines motores
M1_IN1 = 'D7'; M1_IN2 = 'D8';
M2_IN1 = 'D6'; M2_IN2 = 'D5';
EPWM   = 'D9';

% PID – Ganancias más agresivas
%Kp = 100.479;
%Ki = 10977.5569;
%Kd = 5.014958;

Kp = 85;
Ki = 0.3;
Kd = 4.0;

setpoint = 0;
error_ant = 0;
integral = 0;
y_ant = 0;
alpha = 0.5;    % Respuesta muy rápida al ángulo
dt = 0.002;     % Alta frecuencia de control (500 Hz)

disp("🚀 Control en modo ultra-rápido activado...");

while true
    % Lectura y filtro
    acc = readAcceleration(imu);
    accX = acc(1); accY = acc(2); accZ = acc(3);
    pitch = atan2(-accX, sqrt(accY^2 + accZ^2)) * 180 / pi;
    pitch_filtered = alpha * pitch + (1 - alpha) * y_ant;
    y_ant = pitch_filtered;

    % PID
    error = setpoint - pitch_filtered;
    integral = integral + error * dt;
    derivative = (error - error_ant) / dt;
    control_signal = Kp * error + Ki * integral + Kd * derivative;
    error_ant = error;

    % Saturación
    control_signal = max(min(control_signal, 255), -255);

    % Dirección del motor
    if control_signal > 0
        writeDigitalPin(a, M1_IN1, 1); writeDigitalPin(a, M1_IN2, 0);
        writeDigitalPin(a, M2_IN1, 1); writeDigitalPin(a, M2_IN2, 0);
    elseif control_signal < 0
        writeDigitalPin(a, M1_IN1, 0); writeDigitalPin(a, M1_IN2, 1);
        writeDigitalPin(a, M2_IN1, 0); writeDigitalPin(a, M2_IN2, 1);
    else
        writeDigitalPin(a, M1_IN1, 0); writeDigitalPin(a, M1_IN2, 0);
        writeDigitalPin(a, M2_IN1, 0); writeDigitalPin(a, M2_IN2, 0);
    end

    % PWM
    pwm = abs(control_signal) / 255;
    if pwm < 0.12
        pwm = 0;
    end
    if pwm > 0.5
        pwm =0.5;
    end
    writePWMDutyCycle(a, EPWM, pwm);

    % Mostrar (comentable si interfiere)
    fprintf('Pitch: %.2f° | PWM: %.2f | %s\n', ...
        pitch_filtered, pwm, ...
        ternary(control_signal >= 0, 'adelante', 'atrás'));

    pause(dt);  % Muestreo rápido
end

% Función ternaria
function out = ternary(cond, trueVal, falseVal)
    if cond
        out = trueVal;
    else
        out = falseVal;
    end
end