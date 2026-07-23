function RPM = medirRPM(a, pin, marcas_por_vuelta, duracion_seg)
% medirRPM - Mide la velocidad angular en RPM con sensor tipo FC-33
%
% Uso:
%   RPM = medirRPM(a, pin, marcas_por_vuelta, duracion_seg)
%
% Parámetros:
%   a                  : objeto Arduino (creado previamente)
%   pin                : pin digital (por ejemplo, 'D2')
%   marcas_por_vuelta  : número de agujeros o marcas en el disco
%   duracion_seg       : tiempo en segundos para medir pulsos
%
% Retorno:
%   RPM                : velocidad angular calculada

    pulsos = 0;
    anterior = 0;
    t_inicio = tic;

    while toc(t_inicio) < duracion_seg
        valor = readDigitalPin(a, pin);
        if valor == 1 && anterior == 0
            pulsos = pulsos + 1;
        end
        anterior = valor;
        pause(0.001);  % Antirrebote
    end

    % Calcular RPM
    RPM = (pulsos / marcas_por_vuelta) * (60 / duracion_seg);
end
