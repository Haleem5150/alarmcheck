function m = analyzeAudio(x, fs, burstGapMin)
% Pulse/burst detection and fundamental frequency from a mono signal.
% burstGapMin: a silence longer than this (s) starts a new burst (assumption).
if nargin < 3, burstGapMin = 0.5; end
x = x(:);
env = movmean(abs(x), max(1, round(0.010*fs)));   % 10 ms smoothing
on  = env > 0.2*max(env);
d   = diff([0; double(on); 0]);
i0  = find(d == 1);
i1  = find(d == -1) - 1;

if isempty(i0)
    m = struct('pulseDur',NaN,'pulsesPerBurst',NaN,'f0',NaN);
    return
end

m.pulseDur = (i1 - i0 + 1)/fs;          % approximate, +/- the smoothing window

if numel(i0) > 1
    gaps = (i0(2:end) - i1(1:end-1) - 1)/fs;
    grp  = cumsum([true; gaps > burstGapMin]);
    m.pulsesPerBurst = accumarray(grp, 1)';
else
    m.pulsesPerBurst = 1;
end

seg  = x(i0(1):i1(1));
n    = numel(seg);
w    = 0.5 - 0.5*cos(2*pi*(0:n-1)'/max(n-1,1));
nfft = 8*2^nextpow2(n);
X    = abs(fft(seg.*w, nfft));
half = X(1:nfft/2+1);
f    = (0:nfft/2)'*fs/nfft;
[~,k] = max(half);
m.f0 = f(k);
end