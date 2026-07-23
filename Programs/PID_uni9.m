clear all
close all

% Arduino y sensores
a = arduino('COM9', 'Mega2560');
mpu = mpu6050(a);

% Pines del encoder
%encoder2 = rotaryEncoder(a, 'D18', 'D2', 7);

% Pines de motores (NO TOCAR)
motor1Pin1 = 'D7'; motor1Pin2 = 'D8';
motor2Pin1 = 'D6'; motor2Pin2 = 'D5';
EPWM   = 'D9';

% Ganancias PID
Kp = 5.8;     % Proporcional
Kd = 4.53928;     % Aumentado para frenar oscilaciones
Ki = 0.01023;     % Reducción para evitar sobreacumulación
SP = 0;       % Referencia de ángulo (°)

% Filtros y estado
alpha = 0.8;    % Suavizado más fuerte
y_ant = 0;
dy_ant = 0;
int_error = 0;  % Acumulador para el término integral
u_ant = 0;      % Para limitar variación de control
dt = 0.01;
startTime = datetime('now');

% Parámetro de rampa (limitador de velocidad de PWM)
max_d_pwm = 10;  % Máximo cambio de PWM por paso (suaviza impulso)
pwm_actual = 0;

% Visualización
linea_PV = animatedline('Color','g','LineWidth',4);
linea_SP = animatedline('Color','b','LineWidth',2);
linea_U  = animatedline('Color','r','LineWidth',2);
ax = gca;
ax.YLim = [-100 255];

disp("🧠 Controlador PID mejorado con amortiguación ACTIVADO...");

while true
    tic;

    % === Sensado ===
    acc = readAcceleration(mpu);
    gyro = readAngularVelocity(mpu);
    pitch = atan2(-acc(1), sqrt(acc(2)^2 + acc(3)^2)) * 180/pi;
    pitch_filtered = alpha * pitch + (1 - alpha) * y_ant;
    d_pitch = (pitch_filtered - y_ant) / dt;
    d_pitch_filtered = alpha * d_pitch + (1 - alpha) * dy_ant;
    y_ant = pitch_filtered;
    dy_ant = d_pitch_filtered;

    % === PID ===
    error = SP - pitch_filtered;
    int_error = int_error + error * dt;
    u = Kp * error + Ki * int_error - Kd * d_pitch_filtered;

    % Anti-windup
    if u > 255 || u < -255
        int_error = int_error - error * dt;
    end

    % Saturación de u
    u = max(min(u, 255), -255);

    % Limitar variación brusca del control (delta_u)
    delta_u_max = 50;
    du = u - u_ant;
    du = max(min(du, delta_u_max), -delta_u_max);
    u = u_ant + du;
    u_ant = u;

    % PWM proporcional
    pwm = abs(u);
    pwm = min(max(pwm, 0), 200);  % rango 0–200

    % Aplicar rampa en PWM (rate limiter)
    
    pwm_actual = pwm;

    voltage = map(pwm_actual, 0, 255, 0, 5);

    % === Dirección del motor ===
    if u > 0
        writeDigitalPin(a, motor1Pin1, 1); writeDigitalPin(a, motor1Pin2, 0);
        writeDigitalPin(a, motor2Pin1, 1); writeDigitalPin(a, motor2Pin2, 0);
    elseif u < 0
        writeDigitalPin(a, motor1Pin1, 0); writeDigitalPin(a, motor1Pin2, 1);
        writeDigitalPin(a, motor2Pin1, 0); writeDigitalPin(a, motor2Pin2, 1);
    else
        writeDigitalPin(a, motor1Pin1, 0); writeDigitalPin(a, motor1Pin2, 0);
        writeDigitalPin(a, motor2Pin1, 0); writeDigitalPin(a, motor2Pin2, 0);
        voltage = 0;
    end

    if u > 30
        writeDigitalPin(a, motor1Pin1, 0); writeDigitalPin(a, motor1Pin2, 1);
        writeDigitalPin(a, motor2Pin1, 0); writeDigitalPin(a, motor2Pin2, 1);
    elseif u < -30
        writeDigitalPin(a, motor1Pin1, 1); writeDigitalPin(a, motor1Pin2, 0);
        writeDigitalPin(a, motor2Pin1, 1); writeDigitalPin(a, motor2Pin2, 0);
    end

    if u > 150
        u = 120;
    elseif u < -150
        u = -120;
    end

    % Enviar PWM a motores
    writePWMVoltage(a, EPWM, voltage);

    % === Visualización ===
    t = datetime('now') - startTime;
    addpoints(linea_SP, datenum(t), SP);
    addpoints(linea_PV, datenum(t), pitch_filtered);
    addpoints(linea_U,  datenum(t), u);
    ax.XLim = datenum([t - seconds(15), t]);
    datetick('x', 'keeplimits');
    drawnow;    

    fprintf("θ: %+6.2f° | θ̇: %+6.2f | u: %+6.2f | PWM: %.1f V\n", ...
        pitch_filtered, d_pitch_filtered, u, voltage);

    pause(dt);
end

% Función auxiliar para mapear valores
function out = map(x, in_min, in_max, out_min, out_max)
    out = (x - in_min) * (out_max - out_min) / (in_max - in_min) + out_min;
end
