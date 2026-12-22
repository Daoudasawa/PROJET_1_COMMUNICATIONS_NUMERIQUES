function [dict, m] = constellation_dict(modType)
% CONSTELLATION_DICT  Dictionnaire Gray normalise (Es = 1).
%   dict(i+1) = symbole associe au mot binaire de valeur i (bit de poids fort en premier).
%   modType : 'BPSK' | 'QPSK' | '16QAM'
    switch upper(modType)
        case 'BPSK'
            m = 1;
            dict = [-1, +1];                         % 0 -> -1, 1 -> +1
        case 'QPSK'
            m = 2;                                   % mot b1 b0 : I <- b1, Q <- b0
            dict = [-1-1j, -1+1j, +1-1j, +1+1j] / sqrt(2);   % 00 01 10 11
        case '16QAM'
            m = 4;                                   % mot b3 b2 b1 b0 : I <- b3b2, Q <- b1b0
            ax = [-3, -1, +3, +1];                   % codes Gray 00 01 10 11 -> amplitude
            dict = zeros(1, 16);
            for i = 0:3
                for q = 0:3
                    dict(4*i + q + 1) = (ax(i+1) + 1j*ax(q+1)) / sqrt(10);
                end
            end
        otherwise
            error('constellation_dict:modType', 'Modulation inconnue : %s', modType);
    end
end
