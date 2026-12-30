function [x, fs] = synthAudio(nPulses, nBursts, f0, pulseDur, pulseGap, burstGap, snr_dB)
fs = 44100;
t = (0:1/fs:pulseDur-1/fs)';
ramp = min(1, min(t, pulseDur-t)/0.01);              % 10 ms rise/fall
pulse = ramp .* sin(2*pi*f0*t);
gap = zeros(round(pulseGap*fs), 1);
burst = repmat([pulse; gap], nPulses, 1);
burst = burst(1:end-numel(gap));                      % drop trailing gap
x = repmat([burst; zeros(round(burstGap*fs),1)], nBursts, 1);
if nargin >= 7 && isfinite(snr_dB)
    x = x + 10^(-snr_dB/20) * sqrt(mean(pulse.^2)) * randn(size(x));
end
end