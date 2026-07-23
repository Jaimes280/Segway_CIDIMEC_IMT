clear all
close all

% Arduino y sensores
a = arduino('COM9', 'Mega2560', 'Libraries', {'rotaryEncoder','I2C'});
mpu = mpu6050(a);

% Pines del encoder
encoder2 = rotaryEncoder(a, 'D18', 'D2', 7);

% Pines de motores
%enableMotor1 = "D8";  motor1Pin1 = "D31";  motor1Pin2 = "D30";
%enableMotor2 = "D9";  motor2Pin1 = "D32";  motor2Pin2 = "D33";
motor1Pin1 = 'D7'; motor1Pin2 = 'D8';
motor2Pin1 = 'D6'; motor2Pin2 = 'D5';
EPWM   = 'D9';
% Ganancias PD
Kp = 5.0;   % proporcional
Kd = 0.78;   % derivativa
SP = 0;     % referencia de ángulo (°)

% Filtros y estado
alpha = 0.7;
y_ant = 0;
dy_ant = 0;
x3ant = 0;
dt = 0.01;
startTime = datetime('now');

% Visualización
linea_PV = animatedline('Color','g','LineWidth',4);
linea_SP = animatedline('Color','b','LineWidth',2);
linea_U  = animatedline('Color','r','LineWidth',2);
ax = gca;
ax.YLim = [-100 255];

disp("🧠 Controlador PD (rápido, directo, sin modelo) ACTIVADO...");

while true
    tic;

    % Lectura del ángulo (θ) y velocidad angular (θ̇)
    acc = readAcceleration(mpu);
    gyro = readAngularVelocity(mpu);
    pitch = atan2(-acc(1), sqrt(acc(2)^2 + acc(3)^2)) * 180/pi;
    pitch_filtered = alpha * pitch + (1 - alpha) * y_ant;
    d_pitch = (pitch_filtered - y_ant) / dt;
    d_pitch_filtered = alpha * d_pitch + (1 - alpha) * dy_ant;
    y_ant = pitch_filtered;
    dy_ant = d_pitch_filtered;

    % Control PD
    error = SP - pitch_filtered;
    u = Kp * error - Kd * d_pitch_filtered;

    % Saturación de u
    u = max(min(u, 255), -255);

    % PWM proporcional
    pwm = abs(u);
    if pwm < 20
        pwm = 0;
    elseif pwm > 200
        pwm = 200;
    end
    voltage = map(pwm, 0, 255, 0, 5);  % convertir a voltaje PWM 0–5 V

    % Dirección del motor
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

    % Enviar PWM a motores
    writePWMVoltage(a, EPWM, voltage);
    %writePWMVoltage(a, enableMotor2, voltage);

    % Mostrar datos
    t = datetime('now') - startTime;
    addpoints(linea_SP, datenum(t), voltage);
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