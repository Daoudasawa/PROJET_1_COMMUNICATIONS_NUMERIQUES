function syms = mapping(bits, modType)
% MAPPING  Bits -> symboles complexes (dictionnaire Gray, Es = 1).
%   bits    : vecteur de 0/1, longueur multiple de m = log2(M)
%   syms    : vecteur LIGNE de K = numel(bits)/m symboles
    [dict, m] = constellation_dict(modType);
    bits = bits(:).';
    if mod(numel(bits), m) ~= 0
        error('mapping:longueur', 'numel(bits) doit etre multiple de %d.', m);
    end
    B   = reshape(bits, m, []).';            % K x m, bit de poids fort en colonne 1
    idx = B * (2.^(m-1:-1:0)).';             % entier 0..M-1
    syms = dict(idx + 1);
    syms = syms(:).';
end
