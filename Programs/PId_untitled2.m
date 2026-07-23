% Parámetros físicos
mc = 1.094;
mp = 0.825;
g = 9.78;
L = 0.11;
d1 = 1e-4;
d2 = 1e-4;

% Modelo de estado
A = [0, 0, 1, 0;
     0, 0, 0, 1;
     0, (g*mp)/mc, -d1/mc, -d2/(L*mc);
     0, g*(mc+mp)/(L*mc), -d1/(L*mc), -(d2*mc+d2*mp)/(L^2*mp*mc)];

B = [0;
     0;
     1/mc;
     1/(L*mc)];

C = [0 1 0 0];
D = 0;

% Lugar de polos o LQR (aquí usamos LQR)
Q = diag([100, 500, 1, 1]);  % Penaliza más el ángulo
R = 0.01;

K = lqr(A, B, Q, R);  % Ganancias óptimas

disp('Ganancias de control K:');
disp(K);