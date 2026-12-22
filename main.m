% MAIN  Point d'entree. Regenere les resultats sans intervention manuelle.
clear; clc; close all;
rac = fileparts(mfilename('fullpath'));
addpath(fullfile(rac,'fonctions'), fullfile(rac,'simulations'));
rng(2026);
simulation_emetteur;        % Seance 1
simulation_recepteur;       % Seance 2 : bruit, recepteur, sans bruit, constellations
simulation_oeil;            % Seance 2 : diagramme de l'oeil
simulation_teb;             % Seance 3 : courbes de TEB (long : plusieurs minutes)
simulation_dimensionnement;   % Seance 4 : contraintes, eta, sensibilite au retard
