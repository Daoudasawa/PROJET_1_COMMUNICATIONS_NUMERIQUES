% SIMULATION_DIMENSIONNEMENT  Seance 4 : contraintes, efficacite spectrale, sensibilite au retard.
%   Prerequis : avoir execute simulation_teb (fichier resultats/donnees/seance3_teb.mat).
rng(2026);
Rs = 100e3;  Rb_lim = 200e3;  B_lim = 150e3;  TEB_lim = 1e-3;  iref = 5;   % EbN0 = 0:2:14 -> 8 dB
mods = {'BPSK','QPSK','16QAM'};  mm = [1 2 4];
noms = {'NRZ','RRC 0,25','RRC 0,5','RRC 0,75'};  alph = [0 0.25 0.5 0.75];
rac  = fileparts(fileparts(mfilename('fullpath')));
dirF = fullfile(rac,'resultats','figures'); dirT = fullfile(rac,'resultats','tableaux');
dirD = fullfile(rac,'resultats','donnees');
fich = fullfile(dirD,'seance3_teb.mat');
if ~isfile(fich), error('Executer simulation_teb avant simulation_dimensionnement.'); end
S = load(fich);                                          % R, T, B99
Q = @(x) 0.5*erfc(x/sqrt(2));

%% 1) Contraintes sur les 12 configurations
Td = table();
for i = 1:3
    for j = 1:4
        r = S.R{i,j};  Rb = mm(i)*Rs;  B = S.B99(j);
        if r.nErrB(iref) > 0, teb = r.TEB(iref); else, teb = r.TEBmax(iref); end   % borne si 0 erreur
        c1 = Rb >= Rb_lim;  c2 = B <= B_lim;  c3 = teb <= TEB_lim;
        Td = [Td; table(string(mods{i}), string(noms{j}), Rb/1e3, B/1e3, teb, ...
            c1, c2, c3, c1&&c2&&c3, Rb/B, 'VariableNames', ...
            {'Modulation','Filtre','Rb_kbps','B99_kHz','TEB_8dB','Rb_ok','B99_ok','TEB_ok','Admissible','eta_bps_Hz'})]; %#ok<AGROW>
    end
end
disp(Td);  writetable(Td, fullfile(dirT,'seance4_contraintes.csv'));

%% 2) Eb/N0 theorique requis pour TEB = 1e-3
gQ = fzero(@(e) Q(sqrt(2*10^(e/10))) - TEB_lim, [0 12]);
g16 = fzero(@(e) 0.75*Q(sqrt(0.8*10^(e/10))) - TEB_lim, [0 15]);
fprintf('Eb/N0 requis pour TEB = 1e-3 : BPSK/QPSK %.2f dB, 16-QAM %.2f dB\n', gQ, g16);

%% 3) Sensibilite au retard pour les configurations admissibles (QPSK, 8 dB)
deltas = [-2 -1 0 1 2];  Ts_ = table();
for a = [0.25 0.5 0.75]
    teb = teb_decalage(a, deltas, 8, 1e6);
    Ts_ = [Ts_; table(a, teb(1), teb(2), teb(3), teb(4), teb(5), 'VariableNames', ...
        {'alpha','TEB_m2','TEB_m1','TEB_0','TEB_p1','TEB_p2'})]; %#ok<AGROW>
end
disp(Ts_);  writetable(Ts_, fullfile(dirT,'seance4_sensibilite_retard.csv'));

%% 4) Figure : plan (B99, Rb) avec les contraintes
figure; hold on;
for k = 1:height(Td)
    ok = Td.Admissible(k);
    plot(Td.B99_kHz(k), Td.Rb_kbps(k), 'o', 'MarkerSize', 8, 'MarkerFaceColor', ok*[0 0.6 0] + ~ok*[0.8 0 0], ...
        'MarkerEdgeColor', 'k');
    text(Td.B99_kHz(k)+8, Td.Rb_kbps(k)+10, sprintf('%s %s', Td.Modulation(k), Td.Filtre(k)), 'FontSize', 7);
end
xline(B_lim/1e3, 'r--', 'B_{99} = 150 kHz'); yline(Rb_lim/1e3, 'r--', 'R_b = 200 kbit/s');
grid on; xlabel('B_{99} (kHz)'); ylabel('R_b (kbit/s)');
title('Configurations : vert = admissible (3 contraintes), rouge = rejetee');
exportgraphics(gcf, fullfile(dirF,'dimensionnement_plan_debit_bande.png'), 'Resolution', 200);

%% --- fonction locale ---
function teb = teb_decalage(alpha, deltas, EbN0, bitsMax)
    L = 8; m = 2; G = 10; Kinfo = 6000; Ktot = Kinfo + 2*G;
    nerr = zeros(size(deltas));  nb = 0;
    while nb < bitsMax
        bits = randi([0 1], 1, m*Ktot);
        [x, g] = emetteur(mapping(bits, 'QPSK'), L, 'RRC', alpha);
        r = canal_bbag(x, EbN0, m);
        u = m*G+1 : m*(G+Kinfo);
        for k = 1:numel(deltas)
            bh = demapping(recepteur(r, g, L, Ktot, deltas(k)), 'QPSK');
            nerr(k) = nerr(k) + sum(bh(u) ~= bits(u));
        end
        nb = nb + m*Kinfo;
    end
    teb = nerr / nb;
end
