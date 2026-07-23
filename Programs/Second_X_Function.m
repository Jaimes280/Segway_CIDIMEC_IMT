clear all
close all

t = 0:0.01:10;

u1 = 5*(square(2*pi*10*t,50)+1)/2;



figure;
subplot(3,1,1)
plot(t,u1)
title('Entrada: 1')
grid on
u2 = 5*(square(pi*10*t,50)+1)/2;
subplot(3,1,2)
plot(t,u2)
title('Entrada: 2')
grid on
u3 = 5*(square(pi*10*t,25)+1)/2;
subplot(3,1,3)
plot(t,u3)
title('Entrada: 3')
grid on