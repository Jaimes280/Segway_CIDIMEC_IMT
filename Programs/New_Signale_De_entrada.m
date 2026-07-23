clear all
close all
clc

% =============================================
% Señal con 5 pulsos cortos de diferentes magnitudes
% =============================================

% Tiempo (resolución alta para que los pulsos se vean limpios)
t = 0:0.001:20;          % desde 0 hasta 20 segundos

% Creamos la señal en cero
s = zeros(size(t));

% Duración del pulso (lapso pequeño) → puedes cambiarlo
ancho = 0.2;   % 0.2 segundos (muy pequeño)

% Agregamos cada escalón/pulso en su posición
s = s + 1*(t >= 1  & t < 1+ancho);   % magnitud 1  → empieza en t=1
s = s + 2*(t >= 4  & t < 4+ancho);   % magnitud 2  → empieza en t=4
s = s + 3*(t >= 7  & t < 7+ancho);   % magnitud 3  → empieza en t=7
s = s + 4*(t >= 10 & t < 10+ancho);  % magnitud 4  → empieza en t=10
s = s + 5*(t >= 13 & t < 13+ancho);  % magnitud 5  → empieza en t=13

% Graficamos
figure('Color','white');
plot(t, s, 'LineWidth', 3, 'Color', '#0072BD');
grid on;
xlim([0 18]);
ylim([-0.5 5.5]);
xlabel('Tiempo (segundos)');
ylabel('Amplitud');
title('Escalones/Pulsos de magnitud 1, 2, 3, 4 y 5 (duración pequeña)');