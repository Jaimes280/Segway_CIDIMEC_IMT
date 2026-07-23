clear all
close all

% Inicialización del Arduino y el MPU6050
a = arduino('COM9', 'Mega2560', 'Libraries', {'I2C'});
mpu = mpu6050(a);

% Pines de motor
%enableMotor1 = "D8";   motor1Pin1 = "D31";  motor1Pin2 = "D30";
%enableMotor2 = "D9";  motor2Pin1 = "D32";  motor2Pin2 = "D33";  % CAMBIO: D10 sí es PWM

motor1Pin1 = 'D7'; motor1Pin2 = 'D8';
motor2Pin1 = 'D6'; motor2Pin2 = 'D5';
EPWM   = 'D9';

% Ganancias PD optimizadas para peso de 1 kg y motores robustos
Kp = 10.5;   % proporcional
Kd = 1.8;    % derivativa
SP = 0;      % referencia: 0° (equilibrio)

% Filtro exponencial y tiempo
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

disp("🧠 Controlador PD para segway de 1kg ACTIVADO...");

while true
    tic;

    % Lectura del ángulo (pitch) y velocidad angular (gyro)
    acc = readAcceleration(mpu);
    gyro = readAngularVelocity(mpu);
    pitch = atan2(-acc(1), sqrt(acc(2)^2 + acc(3)^2)) * 180/pi;

    % Filtro sobre el ángulo
    pitch_filtered = alpha * pitch + (1 - alpha) * y_ant;
    d_pitch = (pitch_filtered - y_ant) / dt;
    d_pitch_filtered = alpha * d_pitch + (1 - alpha) * dy_ant;
    y_ant = pitch_filtered;
    dy_ant = d_pitch_filtered;

    % Control PD
    error = SP - pitch_filtered;
    u = Kp * error - Kd * d_pitch_filtered;

    % Saturación del control
    u = max(min(u, 255), -255);

    % PWM proporcional
    pwm = abs(u);
    if pwm < 25     % zona muerta más amplia por motor fuerte
        pwm = 0;
    elseif pwm > 220
        pwm = 220;  % saturación razonable para motores potentes
    end

    % Convertir PWM [0-255] a voltaje [0-5V]
    voltage = map(pwm, 0, 255, 0, 5);

    % Dirección de motores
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

    % Enviar PWM
    writePWMVoltage(a, enableMotor1, voltage);
    writePWMVoltage(a, enableMotor2, voltage);

    % Visualización
    t = datetime('now') - startTime;
    addpoints(linea_PV, datenum(t), pitch_filtered);
    addpoints(linea_U,  datenum(t), u);
    ax.XLim = datenum([t - seconds(15), t]);
    datetick('x', 'keeplimits');
    drawnow;

    % Consola
    fprintf("θ: %+6.2f° | θ̇: %+6.2f | u: %+6.2f | PWM: %.1f V\n", ...
        pitch_filtered, d_pitch_filtered, u, voltage);

    pause(dt);
end

% Función auxiliar para mapear valores (igual a Arduino map())
function out = map(x, in_min, in_max, out_min, out_max)
    out = (x - in_min) * (out_max - out_min) / (in_max - in_min) + out_min;
end