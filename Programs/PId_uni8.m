clear all;
close all;

% Inicializa Arduino y sensores
a = arduino('COM9', 'Mega2560', 'Libraries', {'I2C'});
mpu = mpu6050(a);

% Pines de motores
M1_IN1 = 'D7'; M1_IN2 = 'D8';
M2_IN1 = 'D6'; M2_IN2 = 'D5';
EPWM   = 'D9';

% Valores iniciales de control
Kp = 10.0;
Kd = 0.50;
SP = 0;
alpha = 0.6;
y_ant = 0;
dy_ant = 0;
dt = 0.01;

% GUI sliders
f = figure('Name','PD Controller','Position',[100 100 400 200]);
slider_Kp = uicontrol('Style','slider','Min',0,'Max',10,'Value',Kp,...
    'Position',[60 120 300 20]);
slider_Kd = uicontrol('Style','slider','Min',0,'Max',10,'Value',Kd,...
    'Position',[60 70 300 20]);
text_Kp = uicontrol('Style','text','Position',[60 140 200 20],'String',sprintf('Kp: %.2f',Kp));
text_Kd = uicontrol('Style','text','Position',[60 90 200 20],'String',sprintf('Kd: %.2f',Kd));

% Gráficas
startTime = datetime('now');
linea_PV = animatedline('Color','g','LineWidth',2);
linea_U  = animatedline('Color','r','LineWidth',2);
ax = gca;
ax.YLim = [-100 255];

disp("🚀 Control PD continuo con sliders activo...");

while ishandle(f)
    tic;

    % Lectura sensores
    acc = readAcceleration(mpu);
    gyro = readAngularVelocity(mpu);
    pitch = atan2(-acc(1), sqrt(acc(2)^2 + acc(3)^2)) * 180/pi;

    % Filtros
    pitch_filtered = alpha * pitch + (1 - alpha) * y_ant;
    d_pitch = (pitch_filtered - y_ant) / dt;
    d_pitch_filtered = alpha * d_pitch + (1 - alpha) * dy_ant;
    y_ant = pitch_filtered;
    dy_ant = d_pitch_filtered;

    % Leer Kp y Kd de sliders
    Kp = get(slider_Kp, 'Value');
    Kd = get(slider_Kd, 'Value');
    set(text_Kp,'String',sprintf('Kp: %.2f',Kp));
    set(text_Kd,'String',sprintf('Kd: %.2f',Kd));

    % Control PD continuo
    error = SP - pitch_filtered;
    u = Kp * error - Kd * d_pitch_filtered;
    u = max(min(u, 255), -255);  % saturación

    % Dirección basada en signo de u
    forward = u >= 0;

    % PWM proporcional
    pwm = abs(u);
    pwm = min(max(pwm, 20), 220)/2;  % rango útil
    duty = pwm / 255;

    % Señales sin apagado
    writeDigitalPin(a, M1_IN1, forward);
    writeDigitalPin(a, M1_IN2, ~forward);
    writeDigitalPin(a, M2_IN1, forward);
    writeDigitalPin(a, M2_IN2, ~forward);
    writePWMDutyCycle(a, EPWM, duty);

    % Visualización
    t = datetime('now') - startTime;
    addpoints(linea_PV, datenum(t), pitch_filtered);
    addpoints(linea_U,  datenum(t), u);
    ax.XLim = datenum([t - seconds(15), t]);
    datetick('x', 'keeplimits');
    drawnow;

    pause(dt);
end