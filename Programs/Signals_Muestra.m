% Parámetros
t = 0:0.01:10;
f = 18.0;  % ← Cada ciclo dura 0.5 segundos
u = sin(2*pi*f*t);

% Planta simulada (puedes reemplazar esto con tu planta real)
s = tf('s');
G = 5 / (s^2 + 4*s + 10);  % Ejemplo de planta de segundo orden

% Simulación de salida con lsim
y = lsim(G, u, t);

% Mostrar resultados
figure;
subplot(2,1,1)
plot(t, u, 'b', 'LineWidth', 1.5)
title('Entrada: Señal Senoidal')
xlabel('Tiempo [s]')
ylabel('u(t)')
grid on

subplot(2,1,2)
plot(t, y, 'r', 'LineWidth', 1.5)
title('Salida: Respuesta de la planta')
xlabel('Tiempo [s]')
ylabel('y(t)')
grid on