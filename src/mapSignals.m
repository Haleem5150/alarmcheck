function T = mapSignals(sig, lim)
P = string(fieldnames(sig));
n = zeros(1,numel(P));  f = n;
for k = 1:numel(P)
    n(k) = mode(sig.(P(k)).audio.pulsesPerBurst);
    f(k) = round(sig.(P(k)).light.flash_Hz, 1);
end

check = strings(0,1);  pri = strings(0,1);  res = strings(0,1);
skip = isfield(lim,'requireDistinct') && isempty(lim.requireDistinct);

% 1 and 2: distinctness checks (contain no limits)
check(end+1,1) = "Audio burst patterns distinct";
pri(end+1,1)   = "all";
res(end+1,1)   = pickRes(skip, numel(unique(n)) == numel(P));

check(end+1,1) = "Visual flash behaviour distinct";
pri(end+1,1)   = "all";
res(end+1,1)   = pickRes(skip, numel(unique(f)) == numel(P));

% 3: colour against the configured expectation
for k = 1:numel(P)
    got = sig.(P(k)).light.colour;
    e   = getExp(lim, P(k));
    check(end+1,1) = "Colour = " + got;
    pri(end+1,1)   = P(k);
    if isempty(e), res(end+1,1) = "NOT CONFIGURED";
    elseif strcmpi(got, e), res(end+1,1) = "PASS";
    else, res(end+1,1) = "FAIL"; end
end

T = table(check, pri, res, 'VariableNames', {'Check','Priority','Result'});
end

function r = pickRes(skip, ok)
if skip, r = "NOT CONFIGURED";
elseif ok, r = "PASS";
else, r = "FAIL"; end
end

function e = getExp(lim, p)
e = [];
if isfield(lim,'light') && isfield(lim.light,p) && isfield(lim.light.(p),'colour')
    e = lim.light.(p).colour;
end
end