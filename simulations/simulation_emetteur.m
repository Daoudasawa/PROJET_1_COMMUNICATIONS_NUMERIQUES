% SIMULATION_EMETTEUR  Seance 1 : debits, constellations, mapping/demapping, filtres, DSP, B99.
rng(2026);
Rs = 100e3; Ts = 1/Rs; L = 8; Fs = L*Rs; Te = 1/Fs;
mods = {'BPSK','QPSK','16QAM'};
rac  = fileparts(fileparts(mfilename('fullpath')));
dirF = fullfile(rac,'resultats','figures'); dirT = fullfile(rac,'resultats','tableaux');
if ~exist(dirF,'dir'), mkdir(dirF); end
if ~exist(dirT,'dir'), mkdir(dirT); end
fprintf('Ts = %.2f us, Fs = %.0f kHz, Te = %.3f us\n', Ts*1e6, Fs/1e3, Te*1e6);

%% 1) Debits, Es, reciprocite, propriete de Gray (verifications numeriques)
T = table();
for i = 1:3
    [dict, m] = constellation_dict(mods{i});  M = 2^m;
    Es = mean(abs(dict).^2);
    tous = dec2bin(0:M-1) - '0';                         % M x m, tous les mots
    b    = reshape(tous.', 1, []);
    ok   = isequal(demapping(mapping(b, mods{i}), mods{i}), b);
    dmin = inf;                                          % distance minimale
    for a = 1:M, for c = a+1:M, dmin = min(dmin, abs(dict(a)-dict(c))); end, end
    hmax = 0;                                            % Hamming max entre voisins
    for a = 1:M, for c = a+1:M
        if abs(abs(dict(a)-dict(c)) - dmin) < 1e-9
            hmax = max(hmax, sum(dec2bin(bitxor(a-1, c-1)) == '1'));
        end
    end, end
    T = [T; table(string(mods{i}), M, m, m*Rs/1e3, Es, ok, hmax, ...
        'VariableNames', {'Modulation','M','m','Rb_kbps','Es','Reciprocite','HammingVoisins'})]; %#ok<AGROW>
    figure; plot(real(dict), imag(dict), 'o', 'MarkerFaceColor','b'); grid on; axis equal;
    for k = 1:M
        text(real(dict(k))+0.04, imag(dict(k))+0.04, dec2bin(k-1, m));
    end
    xlabel('I (Re)'); ylabel('Q (Im)'); title(['Constellation Gray ', mods{i}, ' (E_s = 1)']);
    exportgraphics(gcf, fullfile(dirF, ['constellation_', mods{i}, '.png']), 'Resolution', 200);
end
disp(T); writetable(T, fullfile(dirT, 'seance1_debits_es.csv'));

%% 2) Filtres : reponses impulsionnelles et 10 premiers symboles mis en forme
filtres = {'NRZ',0; 'RRC',0.25; 'RRC',0.5; 'RRC',0.75};
noms    = {'NRZ','RRC a=0,25','RRC a=0,5','RRC a=0,75'};
K = 20000;
bits = randi([0 1], 1, 2*K);
syms = mapping(bits, 'QPSK');
figure; tiledlayout(2,2);
for i = 1:4
    [x, g] = emetteur(syms, L, filtres{i,1}, filtres{i,2});
    nexttile; stem(0:numel(g)-1, g, '.'); grid on;
    xlabel('n (echantillons)'); ylabel('g[n]'); title([noms{i}, ', N_g = ', num2str(numel(g))]);
    fprintf('%s : length(g)=%d, sum|g|^2=%.6f, length(x)=%d (attendu %d)\n', ...
        noms{i}, numel(g), sum(abs(g).^2), numel(x), K*L+numel(g)-1);
end
exportgraphics(gcf, fullfile(dirF,'reponses_impulsionnelles.png'), 'Resolution', 200);
figure; tiledlayout(2,2);
for i = 1:4
    [x, ~] = emetteur(syms(1:10), L, filtres{i,1}, filtres{i,2});
    nexttile; t = (0:numel(x)-1)*Te*1e6;
    plot(t, real(x), t, imag(x)); grid on; legend('Re','Im');
    xlabel('Temps (\mus)'); ylabel('Amplitude'); title(['10 symboles QPSK, ', noms{i}]);
end
exportgraphics(gcf, fullfile(dirF,'dix_symboles_mis_en_forme.png'), 'Resolution', 200);

%% 3) DSP (Welch) et B99 -- sequence longue, transitoires exclus
res = table();
figure; hold on;
for i = 1:4
    [x, g] = emetteur(syms, L, filtres{i,1}, filtres{i,2});
    Ng = numel(g);
    x_utile = x(Ng : end-Ng);                              % exclusion des transitoires
    [B99, f, Pxx] = calcul_b99(x_utile, Fs);
    plot(f/1e3, 10*log10(Pxx/max(Pxx)));
    if i == 1, Bth = NaN; else, Bth = (1+filtres{i,2})*Rs; end
    res = [res; table(string(noms{i}), B99/1e3, Bth/1e3, ...
        'VariableNames', {'Filtre','B99_kHz','Bth_kHz'})]; %#ok<AGROW>
end
grid on; xlabel('Frequence (kHz)'); ylabel('DSP normalisee (dB)');
title('DSP de x, Welch (R_s = 100 ksymb/s, F_s = 800 kHz)'); legend(noms); ylim([-80 5]);
exportgraphics(gcf, fullfile(dirF,'dsp_filtres.png'), 'Resolution', 200);
disp(res); writetable(res, fullfile(dirT,'seance1_b99.csv'));
