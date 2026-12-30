% Test values below are arbitrary, NOT taken from the standard.
rng(1);
cfg.high   = struct('n',5,'b',2,'f0',600,'fl',2.0,'duty',0.5,'rgb',[1 0 0]);
cfg.medium = struct('n',3,'b',2,'f0',500,'fl',0.6,'duty',0.5,'rgb',[1 0.9 0]);
cfg.low    = struct('n',1,'b',2,'f0',400,'fl',0,  'duty',1,  'rgb',[1 0.9 0]);

P = string(fieldnames(cfg));
for k = 1:numel(P)
    c = cfg.(P(k));
    [x, fsA] = synthAudio(c.n, c.b, c.f0, 0.15, 0.15, 1.0, 30);
    [v, fsL] = synthLight(c.fl, c.duty, c.rgb, 10);
    sig.(P(k)).audio = analyzeAudio(x, fsA, 0.5);
    sig.(P(k)).light = analyzeLight(v, fsL);

    assert(all(sig.(P(k)).audio.pulsesPerBurst == c.n), char(P(k)+": pulse count"));
    assert(abs(sig.(P(k)).audio.f0 - c.f0) < 10,        char(P(k)+": f0"));
    assert(abs(mean(sig.(P(k)).audio.pulseDur) - 0.15) < 0.02, char(P(k)+": pulse duration"));
    assert(abs(sig.(P(k)).light.flash_Hz - c.fl) < 0.1, char(P(k)+": flash rate"));
end
assert(sig.high.light.colour == "red");
assert(sig.low.light.colour == "yellow");

% mapping: distinct signals should pass
lim.light.high.colour = "red";
lim.light.medium.colour = "yellow";
lim.light.low.colour = "yellow";
T = mapSignals(sig, lim);
assert(all(T.Result == "PASS"));

% mapping: make medium identical to low, distinctness must FAIL
bad = sig;  bad.medium = sig.low;
T2 = mapSignals(bad, lim);
assert(any(T2.Result == "FAIL"));

% empty limits -> NOT CONFIGURED
empty.light.high.colour = [];
empty.light.medium.colour = [];
empty.light.low.colour = [];
T3 = mapSignals(sig, empty);
assert(any(T3.Result == "NOT CONFIGURED"));

% reports: one with the empty limits file, one with demo limits
if ~exist("reports","dir"), mkdir("reports"); end
meta = struct('AudioFile',"synthetic",'AudioFs_Hz',44100, ...
              'LightSource',"synthetic RGB trace",'LightFs_Hz',100);
limE = jsondecode(fileread("limits.json"));
makeReport(sig, limE, mapSignals(sig, limE), meta, fullfile("reports","report_empty.html"));

limD = limE;                                   % demo: medium f0 should FAIL
limD.audio.high.f0_Hz   = [550 650];
limD.audio.medium.f0_Hz = [550 650];
makeReport(sig, limD, mapSignals(sig, limD), meta, fullfile("reports","report_demo.html"));

disp("All tests passed");