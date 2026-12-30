function m = analyzeLight(rgb, fs)
% rgb: N x 3, values 0..1.  fs: samples per second.
lum = rgb * [0.2126; 0.7152; 0.0722];

if max(lum) < 1e-6
    m = struct('flash_Hz',0,'duty',0,'colour',"none");
    return
end

if (max(lum) - min(lum)) < 0.1*max(lum)       % no meaningful variation: steady
    on = true(size(lum));
    m.flash_Hz = 0;  m.duty = 1;
else
    on   = lum > 0.5*(max(lum) + min(lum));
    rise = find(diff(on) == 1)/fs;
    m.flash_Hz = 0;
    if numel(rise) > 1, m.flash_Hz = 1/mean(diff(rise)); end
    m.duty = mean(on);
end

c   = mean(rgb(on,:), 1);
hsv = rgb2hsv(c);
h = hsv(1)*360;  s = hsv(2);
% Rough hue bins of my own, NOT the standard's chromaticity definitions.
if s < 0.2,                    m.colour = "white";
elseif h < 20 || h >= 340,     m.colour = "red";
elseif h < 70,                 m.colour = "yellow";
elseif h < 170,                m.colour = "green";
elseif h < 200,                m.colour = "cyan";
elseif h < 260,                m.colour = "blue";
else,                          m.colour = "other"; end
end
