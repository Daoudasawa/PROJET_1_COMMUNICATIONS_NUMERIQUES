% SIMULATION_OEIL  Seance 2 : oeil QPSK, RRC 0,25, 8 dB et TEB pour des decalages de -2..+2 echantillons.
rng(2026);
L = 8; m = 2; EbN0 = 8; G = 10;           % G symboles de garde de chaque cote
Kinfo = 6000;  Ktot = Kinfo + 2*G;         % 6000 symboles = 12 000 bits utiles
rac  = fileparts(fileparts(mfilename('fullpath')));
dirF = fullfile(rac,'resultats','figures'); dirT = fullfile(rac,'resultats','tableaux');
if ~exist(dirF,'dir'), mkdir(dirF); end, if ~exist(dirT,'dir'), mkdir(dirT); end

bits = randi([0 1], 1, m*Ktot);
s = mapping(bits, 'QPSK');
[x, g] = emetteur(s, L, 'RRC', 0.25);  Ng = numel(g);
[r, ~] = canal_bbag(x, EbN0, m);
deltas = [-2 -1 0 1 2];  Te = table();
figure; tiledlayout(2,3);
for d = deltas
    [sh, z] = recepteur(r, g, L, Ktot, d);
    bh = demapping(sh, 'QPSK');
    u  = m*G+1 : m*(G+Kinfo);                         % bits utiles (hors garde)
    nerr = sum(bh(u) ~= bits(u));
    Te = [Te; table(d, nerr, numel(u), nerr/numel(u), ...
        'VariableNames', {'Decalage','Erreurs','Bits','TEB'})]; %#ok<AGROW>
    nexttile; diagramme_oeil(z, L, Ng + G*L, 200, d);
end
exportgraphics(gcf, fullfile(dirF,'oeil_qpsk_rrc025_8dB.png'), 'Resolution', 200);
disp(Te); writetable(Te, fullfile(dirT,'seance2_oeil_decalages.csv'));
% Pour un TEB statistiquement fiable, repeter sur plusieurs blocs (voir Seance 3).
