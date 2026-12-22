% SIMULATION_RECEPTEUR  Seance 2 : bruit, recepteur, test sans bruit, IES, constellations recues.
rng(2026);
L = 8; Rs = 100e3; Fs = L*Rs;
mods    = {'BPSK','QPSK','16QAM'};  mm = [1 2 4];
filtres = {'NRZ',0; 'RRC',0.25; 'RRC',0.5; 'RRC',0.75};
noms    = {'NRZ','RRC 0,25','RRC 0,5','RRC 0,75'};
rac  = fileparts(fileparts(mfilename('fullpath')));
dirF = fullfile(rac,'resultats','figures'); dirT = fullfile(rac,'resultats','tableaux');
if ~exist(dirF,'dir'), mkdir(dirF); end, if ~exist(dirT,'dir'), mkdir(dirT); end

%% 1) Verification de la puissance du bruit (Pw mesuree vs N0)
[x, ~] = emetteur(mapping(randi([0 1],1,2*50000),'QPSK'), L, 'RRC', 0.25);
Tb = table();
for e = 0:2:14
    [r, N0] = canal_bbag(x, e, 2);  w = r - x;
    Tb = [Tb; table(e, N0, mean(abs(w).^2), mean(real(w).^2), mean(imag(w).^2), ...
        'VariableNames', {'EbN0_dB','N0_theorique','Pw_mesuree','VarRe','VarIm'})]; %#ok<AGROW>
end
disp(Tb); writetable(Tb, fullfile(dirT,'seance2_puissance_bruit.csv'));

%% 2) Test sans bruit : TEB, erreur maximale et IES residuelle, 12 000 bits
Tn = table();
for i = 1:3
    for j = 1:4
        bits = randi([0 1], 1, 12000);  K = 12000/mm(i);
        s = mapping(bits, mods{i});
        [x, g] = emetteur(s, L, filtres{j,1}, filtres{j,2});
        [sh, ~] = recepteur(x, g, L, K);
        nerr = sum(demapping(sh, mods{i}) ~= bits);
        Ng = numel(g);  h = conv(g, conj(fliplr(g)));
        kmax = floor((Ng-1)/L);  kk = [-kmax:-1, 1:kmax];   % vide pour NRZ (kmax = 0)
        if isempty(kk), ies = 0; else, ies = max(abs(h(Ng + kk*L))) / h(Ng); end
        Tn = [Tn; table(string(mods{i}), string(noms{j}), nerr, max(abs(sh - s)), ies, ...
            'VariableNames', {'Modulation','Filtre','Erreurs','ErreurMaxSymbole','IES_residuelle'})]; %#ok<AGROW>
    end
end
disp(Tn); writetable(Tn, fullfile(dirT,'seance2_sans_bruit.csv'));

%% 3) Reponse globale echantillonnee h = g * g_rx (RRC 0,25 et NRZ)
figure; tiledlayout(1,2);
for j = [2 1]
    [~, g] = emetteur(1, L, filtres{j,1}, filtres{j,2});  Ng = numel(g);
    h = conv(g, conj(fliplr(g)));
    nexttile; stem(1:numel(h), real(h), '.'); hold on;
    kk = -floor((Ng-1)/L):floor((Ng-1)/L);
    plot(Ng + kk*L, real(h(Ng + kk*L)), 'ro');
    xline(Ng, 'k--'); grid on;
    xlabel('Indice MATLAB n'); ylabel('h[n]');
    title([noms{j}, ' : pic en n = ', num2str(Ng), ' (ro : instants kL)']);
end
exportgraphics(gcf, fullfile(dirF,'reponse_globale.png'), 'Resolution', 200);

%% 4) Constellations recues a 0, 6 et 12 dB (RRC 0,25)
for i = 2:3
    figure; tiledlayout(1,3);
    for e = [0 6 12]
        bits = randi([0 1], 1, 12000);  K = 12000/mm(i);
        s = mapping(bits, mods{i});  [x, g] = emetteur(s, L, 'RRC', 0.25);
        [r, ~] = canal_bbag(x, e, mm(i));
        sh = recepteur(r, g, L, K);
        nexttile; plot(real(sh), imag(sh), '.', 'MarkerSize', 4); hold on;
        d = constellation_dict(mods{i}); plot(real(d), imag(d), 'r+', 'MarkerSize', 10);
        grid on; axis equal; xlabel('I'); ylabel('Q');
        title(sprintf('%s, E_b/N_0 = %d dB', mods{i}, e));
    end
    exportgraphics(gcf, fullfile(dirF, ['constellations_recues_', mods{i}, '.png']), 'Resolution', 200);
end
