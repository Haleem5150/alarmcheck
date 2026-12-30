function plotPulses(file)
[x, fs] = audioread(file);
x = mean(x, 2);
env = movmean(abs(x), max(1, round(0.010*fs)));
on  = env > 0.2*max(env);
t = (0:numel(x)-1)'/fs;
plot(t, x, 'Color', [0.7 0.7 0.7]); hold on
plot(t, env, 'b');
area(t, double(on)*max(abs(x)), 'FaceAlpha', 0.2, 'EdgeColor', 'none');
xlabel('Time (s)'); title(file, 'Interpreter', 'none'); hold off
end