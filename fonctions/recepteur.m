function [syms_hat, z] = recepteur(r, g, L, K, delta)
% RECEPTEUR  Filtre adapte g*[-n], convolution complete, echantillonnage tous les L.
%   r : signal recu ; g : filtre d'emission ; L : suréchantillonnage ; K : nb de symboles
%   delta (optionnel, defaut 0) : decalage d'echantillonnage en echantillons (etude de l'oeil)
%   syms_hat : K symboles estimes (avant decision) ; z : sortie complete du filtre adapte
    if nargin < 5, delta = 0; end
    g_rx = conj(fliplr(g));
    z = conv(r, g_rx);                         % longueur numel(r) + length(g) - 1
    idx = (length(g) + delta) + (0:K-1)*L;     % 1er pic a length(g) (indexation MATLAB)
    if idx(1) < 1 || idx(end) > numel(z)
        error('recepteur:indices', 'Indices hors de z : ajouter des symboles de garde.');
    end
    syms_hat = z(idx);
end
