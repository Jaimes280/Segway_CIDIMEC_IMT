clear all
close all

% Inicialización del Arduino y MPU6050
a = arduino('COM9', 'Mega2560', 'Libraries', {'I2C'});
mpu = mpu6050(a);

% Pines de motor (actualizados)
M1_IN1 = 'D7'; M1_IN2 = 'D8';
M2_IN1 = 'D6'; M2_IN2 = 'D5';
EPWM   = 'D9';
ENC_M1 = 'D3'; ENC_M2 = 'D2';  % (no usados en esta versión)

% 🎯 Ley de control PD suavizada
Kp = 3.0;   % antes 10.5 → menos agresivo
Kd = 10.5;   % antes 1.8 → más amortiguación
SP = 0;     % Setpoint (equilibrio en 0°)

% Filtros y tiempo
alpha = 0.6;
y_ant = 0;
dy_ant = 0;
dt = 0.01;

% Visualización
startTime = datetime('now');
linea_PV = animatedline('Color','g','LineWidth',4);
linea_U  = animatedline('Color','r','LineWidth',2);
ax = gca;
ax.YLim = [-100 255];

disp("🧘 Controlador PD SUAVIZADO activado...");

while true
    tic;

    % Leer sensores
    acc = readAcceleration(mpu);
    gyro = readAngularVelocity(mpu);
    pitch = atan2(-acc(1), sqrt(acc(2)^2 + acc(3)^2)) * 180/pi;

    % Filtros
    pitch_filtered = alpha * pitch + (1 - alpha) * y_ant;
    d_pitch = (pitch_filtered - y_ant) / dt;
    d_pitch_filtered = alpha * d_pitch + (1 - alpha) * dy_ant;
    y_ant = pitch_filtered;
    dy_ant = d_pitch_filtered;

    % Control PD
    error = SP - pitch_filtered;
    u = Kp * error - Kd * d_pitch_filtered;

    % Zona neutra (evita microoscilaciones)
    if abs(u) < 5
        u = 0;
    end

    % Saturación control
    u = max(min(u, 255), -255)/3.5;

    % PWM proporcional
    pwm = abs(u);
    if pwm < 30    % zona muerta ampliada
        pwm = 0;
    elseif pwm > 180   % límite PWM más suave
        pwm = 180;
    end
    duty = pwm / 255;

    % Dirección
    if u > 0
        writeDigitalPin(a, M1_IN1, 1); writeDigitalPin(a, M1_IN2, 0);
        writeDigitalPin(a, M2_IN1, 1); writeDigitalPin(a, M2_IN2, 0);
    elseif u < 0
        writeDigitalPin(a, M1_IN1, 0); writeDigitalPin(a, M1_IN2, 1);
        writeDigitalPin(a, M2_IN1, 0); writeDigitalPin(a, M2_IN2, 1);
    else
        writeDigitalPin(a, M1_IN1, 0); writeDigitalPin(a, M1_IN2, 0);
        writeDigitalPin(a, M2_IN1, 0); writeDigitalPin(a, M2_IN2, 0);
        duty = 0;
    end

    % PWM compartido
    writePWMDutyCycle(a, EPWM, duty);

    % Visualización
    t = datetime('now') - startTime;
    addpoints(linea_PV, datenum(t), pitch_filtered);
    addpoints(linea_U,  datenum(t), u);
    ax.XLim = datenum([t - seconds(15), t]);
    datetick('x', 'keeplimits');
    drawnow;

    % Consola
    fprintf("θ: %+6.2f° | θ̇: %+6.2f | u: %+6.2f | PWM: %.2f %%\n", ...
        pitch_filtered, d_pitch_filtered, u, duty * 100);

    pause(dt);
end