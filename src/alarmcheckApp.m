function alarmcheckApp
P = ["high","medium","low"];
files.audio = strings(1,3);
files.light = strings(1,3);
limFile = "limits.json";
sig = struct();  T = table();  lim = struct();

fig = uifigure('Name','AlarmCheck','Position',[100 100 860 680]);
g = uigridlayout(fig,[10 3]);
g.RowHeight   = {40,28,28,28,28,28,32,'1x','1x',24};
g.ColumnWidth = {130,'1x','1x'};

w = uilabel(g,'WordWrap','on','FontColor',[0.7 0 0], ...
    'Text',['Measures alarm signal characteristics only. Contains no normative ' ...
            'limits and does not certify compliance.']);
place(w,1,[1 3]);

aBtn = gobjects(1,3);  lBtn = gobjects(1,3);
for k = 1:3
    h = uilabel(g,'Text',upper(P(k)),'FontWeight','bold');
    place(h,k+1,1);
    aBtn(k) = uibutton(g,'Text','Audio file (.wav)', ...
        'ButtonPushedFcn',@(~,~) pick(k,"audio"));
    place(aBtn(k),k+1,2);
    lBtn(k) = uibutton(g,'Text','Light trace (.csv: R G B)', ...
        'ButtonPushedFcn',@(~,~) pick(k,"light"));
    place(lBtn(k),k+1,3);
end

h = uilabel(g,'Text','Light fs (Hz)');         place(h,5,1);
fsField = uieditfield(g,'numeric','Value',100); place(fsField,5,2);
limBtn = uibutton(g,'Text','Limits: limits.json','ButtonPushedFcn',@pickLimits);
place(limBtn,5,3);

h = uilabel(g,'Text','Min burst gap (s)');     place(h,6,1);
gapField = uieditfield(g,'numeric','Value',0.5); place(gapField,6,2);

runBtn = uibutton(g,'Text','Run analysis','ButtonPushedFcn',@runAnalysis);
place(runBtn,7,[1 2]);
expBtn = uibutton(g,'Text','Export report','Enable','off','ButtonPushedFcn',@exportReport);
place(expBtn,7,3);

tblM = uitable(g,'ColumnName',{'Priority','Parameter','Measured'});
place(tblM,8,[1 3]);
tblT = uitable(g);
place(tblT,9,[1 3]);
status = uilabel(g,'Text','Select files, then run.');
place(status,10,[1 3]);

    function pick(k, kind)
        if kind == "audio", flt = {'*.wav;*.flac;*.mp3'}; else, flt = {'*.csv'}; end
        [f,d] = uigetfile(flt);
        if isequal(f,0), return; end
        files.(kind)(k) = string(fullfile(d,f));
        if kind == "audio", aBtn(k).Text = f; else, lBtn(k).Text = f; end
    end

    function pickLimits(~,~)
        [f,d] = uigetfile('*.json');
        if isequal(f,0), return; end
        limFile = string(fullfile(d,f));
        limBtn.Text = "Limits: " + f;
    end

    function runAnalysis(~,~)
        try
            lim = jsondecode(fileread(limFile));
            M = strings(0,3);
            for k = 1:3
                if files.audio(k) == "" || files.light(k) == ""
                    error("Select an audio file and a light trace for %s.", P(k));
                end
                try
                    [x,fs] = audioread(files.audio(k));
                    x = mean(x,2);
                    rgb = readmatrix(files.light(k));
                    rgb = rgb(:,1:3);
                    rgb = rgb(~any(isnan(rgb),2),:);
                    if max(rgb(:)) > 1, rgb = rgb/255; end
                    a = analyzeAudio(x, fs, gapField.Value);
                    l = analyzeLight(rgb, fsField.Value);
                catch inner
                    error("%s: %s", P(k), inner.message);
                end
                sig.(P(k)).audio = a;
                sig.(P(k)).light = l;
                M = [M;
                    P(k),"Pulses per burst",   string(mode(a.pulsesPerBurst));
                    P(k),"Pulse duration (s)", string(round(mean(a.pulseDur),3));
                    P(k),"Dominant frequency (Hz)",   string(round(a.f0,1));
                    P(k),"Flash rate (Hz)",    string(round(l.flash_Hz,2));
                    P(k),"Duty cycle",         string(round(l.duty,2));
                    P(k),"Colour",             l.colour]; %#ok<AGROW>
            end
            T = mapSignals(sig, lim);
            tblM.Data = cellstr(M);
            tblT.Data = T;
            expBtn.Enable = 'on';
            status.Text = "Done.";
        catch ME
            uialert(fig, ME.message, 'Error');
        end
    end

    function exportReport(~,~)
        [f,d] = uiputfile('report.html');
        if isequal(f,0), return; end
        meta = struct('AudioFiles',strjoin(files.audio,"; "), ...
                      'LightFiles',strjoin(files.light,"; "), ...
                      'LightFs_Hz',fsField.Value, ...
                      'MinBurstGap_s',gapField.Value, ...
                      'LimitsFile',limFile);
        makeReport(sig, lim, T, meta, fullfile(d,f));
        status.Text = "Saved " + string(f);
    end
end

function place(h, r, c)
h.Layout.Row = r;
h.Layout.Column = c;
end