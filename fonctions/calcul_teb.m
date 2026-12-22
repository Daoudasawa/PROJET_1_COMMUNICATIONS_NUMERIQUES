function [nErrBits, nErrSyms] = calcul_teb(bits, bits_hat, m)
% CALCUL_TEB  Nombre de bits errones et de symboles errones (un symbole est faux
%   si au moins un de ses m bits est faux).
    if numel(bits) ~= numel(bits_hat)
        error('calcul_teb:longueur', 'bits et bits_hat doivent avoir la meme longueur.');
    end
    e = (bits(:).' ~= bits_hat(:).');
    nErrBits = sum(e);
    nErrSyms = sum(any(reshape(e, m, []), 1));
end
