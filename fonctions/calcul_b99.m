function [B99, f, Pxx] = calcul_b99(x_utile, Fs)
% CALCUL_B99  DSP (Welch, centree) et largeur entre les quantiles 0,5 % et 99,5 % de puissance.
%   x_utile : signal sans transitoires de debut et de fin
    [Pxx, f] = pwelch(x_utile, hamming(1024), 512, 4096, Fs, 'centered');
    c = cumsum(Pxx);  c = c / c(end);                % puissance integree normalisee
    [cu, iu] = unique(c);
    f_lo = interp1(cu, f(iu), 0.005);
    f_hi = interp1(cu, f(iu), 0.995);
    B99  = f_hi - f_lo;
end
