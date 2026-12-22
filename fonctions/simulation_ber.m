function res = simulation_ber(modType, filterType, alpha, EbN0_dB, opts)
% SIMULATION_BER  TEB et TES par Monte-Carlo, avec le critere d'arret du sujet.
%   Pour chaque Eb/N0 : on simule des blocs de 12 000 bits tant que
%   (erreurs binaires < 200) ET (bits simules < 1e6) ; le plafond est donc arrondi au bloc.
%   opts (facultatif) : L, blockBits, minErr, maxBits.
%   res : struct avec vecteurs EbN0_dB, nErrB, nBits, nErrS, nSyms, TEB, TES, TEBmax
%   TEBmax = 3/nBits : borne superieure approx. a 95 % (a utiliser si nErrB = 0).
    if nargin < 5, opts = struct(); end
    d = struct('L', 8, 'blockBits', 12000, 'minErr', 200, 'maxBits', 1e6);
    f = fieldnames(d);
    for i = 1:numel(f), if ~isfield(opts, f{i}), opts.(f{i}) = d.(f{i}); end, end
    [~, m] = constellation_dict(modType);
    K = opts.blockBits / m;
    n = numel(EbN0_dB);
    res = struct('EbN0_dB', EbN0_dB(:).', 'nErrB', zeros(1,n), 'nBits', zeros(1,n), ...
                 'nErrS', zeros(1,n), 'nSyms', zeros(1,n));
    for ie = 1:n
        while res.nErrB(ie) < opts.minErr && res.nBits(ie) < opts.maxBits
            bits = randi([0 1], 1, opts.blockBits);
            s    = mapping(bits, modType);
            [x, g] = emetteur(s, opts.L, filterType, alpha);
            r    = canal_bbag(x, EbN0_dB(ie), m);
            sh   = recepteur(r, g, opts.L, K);
            bh   = demapping(sh, modType);
            [eb, es] = calcul_teb(bits, bh, m);
            res.nErrB(ie) = res.nErrB(ie) + eb;   res.nBits(ie) = res.nBits(ie) + opts.blockBits;
            res.nErrS(ie) = res.nErrS(ie) + es;   res.nSyms(ie) = res.nSyms(ie) + K;
        end
    end
    res.TEB    = res.nErrB ./ res.nBits;
    res.TES    = res.nErrS ./ res.nSyms;
    res.TEBmax = 3 ./ res.nBits;
end
