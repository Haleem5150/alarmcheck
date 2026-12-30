rng(1);
if ~exist("data","dir"), mkdir("data"); end
cfg.high   = struct('n',5,'f0',600,'fl',2.0,'duty',0.5,'rgb',[1 0 0]);
cfg.medium = struct('n',3,'f0',500,'fl',0.6,'duty',0.5,'rgb',[1 0.9 0]);
cfg.low    = struct('n',1,'f0',400,'fl',0,  'duty',1,  'rgb',[1 0.9 0]);
P = string(fieldnames(cfg));
for k = 1:numel(P)
    c = cfg.(P(k));
    [x, fs] = synthAudio(c.n, 2, c.f0, 0.15, 0.15, 1.0, 30);
    audiowrite(fullfile("data", "test_" + P(k) + ".wav"), 0.9*x/max(abs(x)), fs);
    rgb = synthLight(c.fl, c.duty, c.rgb, 10);
    writematrix(rgb, fullfile("data", "test_" + P(k) + ".csv"));
end
disp("Wrote data/test_*.wav and data/test_*.csv");