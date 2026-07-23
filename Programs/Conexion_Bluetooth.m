clear all
close all
device = bluetooth("HC-05", 1);
configureTerminator(device, "LF");
disp("Esperando datos Bluetooth...");
figure;
hold on;
grid on;

t = [];
enc1 = [];
enc2 = [];
sens1 = [];
sens2 = [];
startTime = tic;

while true
    try
        data = readline(device);
        disp(data)
        values = str2double(strsplit(data, ','));
        
        if numel(values) == 2
            elapsedTime = toc(startTime);
            
            t = [t elapsedTime];
            enc1 = [enc1 values(1)];
            enc2 = [enc2 values(2)];
            %sens1 = [sens1 values(3)];
            %sens2 = [sens2 values(4)];
            clf;
            

            subplot(2,2,3);
            plot(t, data, 'g'); hold on;
            title("Sensor Frontal");
            xlabel("Tiempo (s)");
            ylabel("Valor");
            %legend("Sensor");
            hold off;
            grid on;



            drawnow;
        end
    catch
        disp("Error al recibir datos");
    end
end