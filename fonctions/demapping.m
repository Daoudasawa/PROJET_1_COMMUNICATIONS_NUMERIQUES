function bits = demapping(syms_hat, modType)
% DEMAPPING  Symboles recus -> bits, par distance euclidienne minimale.
%   syms_hat : vecteur de K symboles complexes
%   bits     : vecteur LIGNE de K*m bits
    [dict, m] = constellation_dict(modType);
    syms_hat = syms_hat(:);                          % K x 1
    d2 = abs(syms_hat - dict(:).').^2;               % K x M (expansion implicite)
    [~, imin] = min(d2, [], 2);
    idx = imin - 1;
    B = zeros(numel(idx), m);
    for j = 1:m
        B(:, j) = bitget(idx, m - j + 1);            % poids fort en premier
    end
    bits = reshape(B.', 1, []);
end
