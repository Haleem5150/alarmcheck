function makeReport(sig, lim, T, meta, outFile)
P = string(fieldnames(sig));
rows = strings(0,5);     % priority, parameter, measured, limit, result

for k = 1:numel(P)
    a = sig.(P(k)).audio;  l = sig.(P(k)).light;
    rows = [rows;
        addRow(P(k), "Pulses per burst",   mode(a.pulsesPerBurst), getLim(lim,"audio",P(k),"pulsesPerBurst"));
        addRow(P(k), "Pulse duration (s)", mean(a.pulseDur),       getLim(lim,"audio",P(k),"pulseDur_s"));
        addRow(P(k), "Dominant frequency (Hz)",   a.f0,                   getLim(lim,"audio",P(k),"f0_Hz"));
        addRow(P(k), "Flash rate (Hz)",    l.flash_Hz,             getLim(lim,"light",P(k),"flash_Hz"));
        addRow(P(k), "Duty cycle",         l.duty,                 getLim(lim,"light",P(k),"duty"))]; %#ok<AGROW>
end

res = [rows(:,5); string(T.Result)];
nP = sum(res=="PASS");  nF = sum(res=="FAIL");  nN = sum(res=="NOT CONFIGURED");
nO = numel(res) - nP - nF - nN;

status = "no status field in limits file";
if isfield(lim,'x_status'), status = string(lim.x_status); end

h = strings(0,1);
h(end+1) = "<html><head><meta charset='utf-8'><title>Alarm measurement report</title>";
h(end+1) = "<style>body{font-family:sans-serif;max-width:900px;margin:2em auto}" + ...
    "table{border-collapse:collapse;width:100%;margin-bottom:1.5em}" + ...
    "td,th{border:1px solid #bbb;padding:4px 8px;text-align:left}" + ...
    ".PASS{background:#d8f0d8}.FAIL{background:#f6d0d0}.NC{background:#eee}" + ...
    ".warn{border:2px solid #b00;padding:8px;margin-bottom:1em}</style></head><body>";
h(end+1) = "<h1>Alarm signal measurement report</h1>";
h(end+1) = "<div class='warn'><b>Limits file status:</b> " + esc(status) + "<br>" + ...
    "This tool measures alarm signal characteristics. It does not contain the normative " + ...
    "limits of IEC 60601-1-8 and does not certify compliance.</div>";
h(end+1) = "<p>Generated " + string(datetime("now","Format","yyyy-MM-dd HH:mm")) + "</p>";

h(end+1) = "<h2>Recording conditions</h2><table>";
fn = string(fieldnames(meta));
for k = 1:numel(fn)
    h(end+1) = "<tr><th>" + esc(fn(k)) + "</th><td>" + esc(string(meta.(fn(k)))) + "</td></tr>"; %#ok<AGROW>
end
h(end+1) = "</table>";

h(end+1) = "<h2>Summary</h2><p>" + nP + " pass, " + nF + " fail, " + nN + ...
    " not configured, " + nO + " other</p>";

h(end+1) = "<h2>Per-parameter results</h2><table><tr><th>Priority</th><th>Parameter</th>" + ...
    "<th>Measured</th><th>Limit</th><th>Result</th></tr>";
for r = 1:size(rows,1)
    h(end+1) = "<tr><td>" + rows(r,1) + "</td><td>" + rows(r,2) + "</td><td>" + rows(r,3) + ...
        "</td><td>" + rows(r,4) + "</td><td class='" + cls(rows(r,5)) + "'>" + rows(r,5) + "</td></tr>"; %#ok<AGROW>
end
h(end+1) = "</table>";

h(end+1) = "<h2>Signal mapping</h2><table><tr><th>Check</th><th>Priority</th><th>Result</th></tr>";
for r = 1:height(T)
    h(end+1) = "<tr><td>" + esc(string(T.Check(r))) + "</td><td>" + esc(string(T.Priority(r))) + ...
        "</td><td class='" + cls(string(T.Result(r))) + "'>" + string(T.Result(r)) + "</td></tr>"; %#ok<AGROW>
end
h(end+1) = "</table></body></html>";

fid = fopen(outFile, "w", "n", "UTF-8");
fprintf(fid, "%s\n", strjoin(h, newline));
fclose(fid);
end

function L = getLim(lim, grp, pri, name)
L = [];
if isfield(lim,grp) && isfield(lim.(grp),pri) && isfield(lim.(grp).(pri),name)
    L = lim.(grp).(pri).(name);
end
if isscalar(L), L = [L L]; end
end

function r = addRow(pri, name, val, L)
res = evaluate(val, L);
if isempty(L), ls = "not configured";
else, ls = sprintf("%g to %g", L(1), L(2)); end
r = [pri, name, string(sprintf("%.3g", val)), string(ls), res];
end

function c = cls(r)
if r == "PASS", c = "PASS";
elseif r == "FAIL", c = "FAIL";
else, c = "NC"; end
end

function s = esc(s)
s = replace(replace(replace(s,"&","&amp;"),"<","&lt;"),">","&gt;");
end