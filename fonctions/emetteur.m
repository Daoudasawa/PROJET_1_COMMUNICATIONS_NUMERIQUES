function [x, g] = emetteur(syms, L, filterType, alpha)
% EMETTEUR  Suréchantillonnage (L-1 zeros) + mise en forme (convolution complete).
%   syms       : K symboles (Es = 1)
%   filterType : 'NRZ' | 'RRC'      alpha : roll-off (RRC uniquement)
%   x          : signal bande de base, longueur K*L + length(g) - 1
%   g          : filtre d'emission normalise (sum |g|^2 = 1)
%   Toolbox : Signal Processing (rcosdesign) pour le RRC.
    syms = syms(:).';
    K = numel(syms);
    if strcmpi(filterType, 'NRZ')
        g = ones(1, L);
    elseif strcmpi(filterType, 'RRC')
        span = 10;                                   % 10 symboles -> 10*L+1 = 81 coeff.
        g = rcosdesign(alpha, span, L, 'sqrt');
    else
        error('emetteur:filtre', 'Filtre inconnu : %s', filterType);
    end
    g = g / sqrt(sum(abs(g).^2));                    % energie unitaire
    syms_up = zeros(1, K*L);
    syms_up(1:L:end) = syms;                         % symbole puis L-1 zeros
    x = conv(syms_up, g);                            % convolution complete
end
