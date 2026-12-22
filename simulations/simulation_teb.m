% SIMULATION_TEB  Seance 3 : courbes de TEB/TES, comparaison a la theorie, tableau final.
rng(2026);
L = 8; Rs = 100e3; Fs = L*Rs;
EbN0 = 0:2:14;  gam = 10.^(EbN0/10);
Q = @(x) 0.5*erfc(x/sqrt(2));
TEB_bpsk_qpsk = Q(sqrt(2*gam));
TEB_16qam     = 0.75*Q(sqrt(0.8*gam));          % = 2(sqrtM-1)/(sqrtM log2 sqrtM) Q(...), cours p. 145
mods    = {'BPSK','QPSK','16QAM'};
filtres = {'NRZ',0; 'RRC',0.25; 'RRC',0.5; 'RRC',0.75};
noms    = {'NRZ','RRC 0,25','RRC 0,5','RRC 0,75'};
rac  = fileparts(fileparts(mfilename('fullpath')));
dirF = fullfile(rac,'resultats','figures'); dirT = fullfile(rac,'resultats','tableaux');
dirD = fullfile(rac,'resultats','donnees');
for d = {dirF, dirT, dirD}, if ~exist(d{1},'dir'), mkdir(d{1}); end, end

%% B99 de chaque filtre (meme protocole qu'en seance 1)
sref = mapping(randi([0 1],1,2*20000), 'QPSK');  B99 = zeros(1,4);
for j = 1:4
    [x, g] = emetteur(sref, L, filtres{j,1}, filtres{j,2});
    B99(j) = calcul_b99(x(numel(g):end-numel(g)), Fs);
end

%% Simulations : 3 modulations x 4 filtres
R = cell(3,4);  T = table();
for i = 1:3
    for j = 1:4
        R{i,j} = simulation_ber(mods{i}, filtres{j,1}, filtres{j,2}, EbN0);
        r = R{i,j};
        T = [T; table(repmat(string(mods{i}),8,1), repmat(string(noms{j}),8,1), EbN0(:), ...
            r.nErrB(:), r.nBits(:), r.TEB(:), r.TES(:), r.TEBmax(:), repmat(B99(j)/1e3,8,1), ...
            'VariableNames', {'Modulation','Filtre','EbN0_dB','ErreursBits','Bits','TEB','TES','TEBmax95','B99_kHz'})]; %#ok<AGROW>
        fprintf('%s / %s termine\n', mods{i}, noms{j});
    end
end
writetable(T, fullfile(dirT,'seance3_teb_complet.csv'));  save(fullfile(dirD,'seance3_teb.mat'), 'R', 'T', 'B99');

%% Figure 1 : 3 modulations, RRC 0,25, contre la theorie
figure; hold on;
th = {TEB_bpsk_qpsk, TEB_bpsk_qpsk, TEB_16qam};
for i = 1:3
    tracer(EbN0, R{i,2}, mods{i});
end
semilogy(EbN0, TEB_bpsk_qpsk, 'k--', 'DisplayName', 'Theorie BPSK/QPSK : Q(sqrt(2\gamma_b))');
semilogy(EbN0, TEB_16qam,     'm--', 'DisplayName', 'Theorie 16-QAM : 3/4 Q(sqrt(0,8\gamma_b))');
mise_en_forme('TEB, RRC \alpha = 0,25 : simulation vs theorie');
exportgraphics(gcf, fullfile(dirF,'teb_3modulations_rrc025.png'), 'Resolution', 200);

%% Figure 2 : QPSK, NRZ vs RRC (3 roll-offs)
figure; hold on;
for j = 1:4, tracer(EbN0, R{2,j}, ['QPSK ', noms{j}]); end
semilogy(EbN0, TEB_bpsk_qpsk, 'k--', 'DisplayName', 'Theorie Q(sqrt(2\gamma_b))');
mise_en_forme('QPSK : influence du filtre sur le TEB (synchronisation parfaite)');
exportgraphics(gcf, fullfile(dirF,'teb_qpsk_filtres.png'), 'Resolution', 200);

%% Tableau QPSK : TEB, erreurs, bits, B99
Tq = T(T.Modulation == "QPSK", :);  disp(Tq);
writetable(Tq, fullfile(dirT,'seance3_tableau_qpsk.csv'));

%% --- fonctions locales ---
function tracer(x, r, nom)
    ok = r.nErrB > 0;
    h = semilogy(x(ok), r.TEB(ok), '-o', 'DisplayName', nom);
    if any(~ok)   % zero erreur : borne 3/N, marqueur distinct, jamais 0 en echelle log
        semilogy(x(~ok), r.TEBmax(~ok), 'v', 'Color', h.Color, 'HandleVisibility', 'off');
    end
end
function mise_en_forme(titre)
    plot(NaN, NaN, 'kv', 'DisplayName', 'borne 95 % (0 erreur) : 3/N');
    set(gca, 'YScale', 'log'); grid on; ylim([1e-7 1]);
    xlabel('E_b/N_0 (dB)'); ylabel('TEB'); title(titre); legend('Location', 'southwest');
end
