function r = evaluate(value, lim)
if isempty(lim)
    r = "NOT CONFIGURED";
    return
end
if isscalar(lim), lim = [lim lim]; end
if isnan(value)
    r = "NO DATA";
elseif value >= lim(1) && value <= lim(2)
    r = "PASS";
else
    r = "FAIL";
end
end