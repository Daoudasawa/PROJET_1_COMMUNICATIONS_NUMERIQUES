function [r, N0] = canal_bbag(x, EbN0_dB, m)
% CANAL_BBAG  Ajoute un bruit blanc gaussien complexe pour un Eb/N0 donne.
%   Hypotheses : Es = 1 (constellation normalisee) et sum|g|^2 = 1  =>  Eb = 1/m.
%   x : signal emis ; EbN0_dB : Eb/N0 en dB ; m = log2(M)
%   r : x + w ;  N0 = 1/(m*gamma_b) = variance TOTALE du bruit complexe par echantillon
    gamma_b = 10^(EbN0_dB/10);
    N0 = 1 / (m * gamma_b);
    w  = sqrt(N0/2) * (randn(size(x)) + 1j*randn(size(x)));   % N0/2 sur Re et sur Im
    r  = x + w;
end
