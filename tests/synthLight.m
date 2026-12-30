function [rgb, fs] = synthLight(flash_Hz, duty, colour, dur_s)
fs = 100;
t = (0:1/fs:dur_s)';
if flash_Hz == 0
    on = ones(size(t));
else
    on = double(mod(t*flash_Hz, 1) < duty);
end
rgb = on * colour;                                    % colour = [r g b], 0..1
end