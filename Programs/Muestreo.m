clc;
clear all
close all

% Señal senoidal con 0.5 s por ciclo → f = 2 Hz
t = 0:0.01:10;
f = 18.0;  % ← Cada ciclo dura 0.5 segundos
u = sin(2*pi*f*t);
y_encoder = zeros(1, length(u));

pause(2);
a = arduino('COM9', 'Mega2560','Libraries','rotaryEncoder');

% Pines motores y encoder
M1_IN1 = 'D7'; M1_IN2 = 'D8';
M2_IN1 = 'D6'; M2_IN2 = 'D5';
EPWM   = 'D9';
ENC_M2 = 'D2';

marcas = 22;
tiempo_muestreo = 0.01;

disp("Iniciando señal senoidal de 2 Hz (0.5 s por oscilación)...")

for i = 1:length(u)
    % Dirección según signo de la señal
    if u(i) >= 0
        writeDigitalPin(a, M1_IN1, 1);
        writeDigitalPin(a, M1_IN2, 0);
        writeDigitalPin(a, M2_IN1, 1);
        writeDigitalPin(a, M2_IN2, 0);
    else
        writeDigitalPin(a, M1_IN1, 0);
        writeDigitalPin(a, M1_IN2, 1);
        writeDigitalPin(a, M2_IN1, 0);
        writeDigitalPin(a, M2_IN2, 1);
    end

    % PWM proporcional a |u(i)|
    duty = abs(u(i));
    writePWMDutyCycle(a, EPWM, duty);

    % Medición de RPM
    rpm_actual = medirRPM(a, ENC_M2, marcas, tiempo_muestreo);
    y_encoder(i) = rpm_actual;

    fprintf('t=%.2f  u=%.2f  RPM=%.2f\n', t(i), u(i), rpm_actual);
    pause(tiempo_muestreo);
end

disp("Finalizado.")
save('datos_segway_senoidal_2hz.mat', 't', 'u', 'y_encoder')
