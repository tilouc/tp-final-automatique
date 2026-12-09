function [MG_dB, Mphi, w180, wc, gain_dB, phase] = marges_bo(num, den, w)
L = polyval(num, 1i*w) ./ polyval(den, 1i*w);
gain_dB = 20*log10(abs(L));
phase = unwrap(angle(L)) * 180/pi;
k = find(gain_dB(1:end-1) >= 0 & gain_dB(2:end) < 0, 1);
wc = interp1(gain_dB(k:k+1), w(k:k+1), 0);
Mphi = 180 + interp1(w(k:k+1), phase(k:k+1), wc);
k = find(phase(1:end-1) > -180 & phase(2:end) <= -180, 1);
if isempty(k)
    MG_dB = Inf; w180 = NaN;
else
    w180 = interp1(phase(k:k+1), w(k:k+1), -180);
    MG_dB = -interp1(w(k:k+1), gain_dB(k:k+1), w180);
end
end
