# Projet 1 — Chaîne monoporteuse : filtrage, modulations et TEB
**INF 2104 – Communications numériques · M1 SRI · Université Joseph Ki-Zerbo (U-JKZ)**
Enseignant : Dr Désiré Guel — rendu à `guel.desire@gmail.com` (date à confirmer avec l'enseignant : le sujet indique le 30/12/2026)

## 1. Groupe et contributions
> À COMPLÉTER par le groupe (3 à 4 personnes). Ne rien inventer : écrire ce que chacun a réellement fait.

| Nom et prénom | Contribution |
|---|---|
| ⟦Nom 1⟧ | ⟦ex. : émetteur, mapping/demapping, DSP⟧ |
| ⟦Nom 2⟧ | ⟦ex. : canal, récepteur, œil⟧ |
| ⟦Nom 3⟧ | ⟦ex. : simulation du TEB, théorie⟧ |
| ⟦Nom 4⟧ | ⟦ex. : dimensionnement, rapport⟧ |

Nom du groupe / archive : `GroupeXX_Projet1.zip`

## 2. Version et dépendances
- **MATLAB R2024a ou ultérieure** (testé : ⟦à compléter avec ta version exacte après exécution⟧).
- **Signal Processing Toolbox** : indispensable (`rcosdesign`, `pwelch`, `hamming`).
- Communications Toolbox : **non requise** (recommandée seulement pour valider avec `qfunc`/`berawgn`).
- Fonctions de base uniquement pour le reste (`erfc`, `fzero`, `exportgraphics`, `xline`, `writetable`).

## 3. Structure
```
PROJET_1_COMMUNICATIONS_NUMERIQUES/
├── main.m                      point d'entrée : régénère tous les résultats
├── fonctions/
│   ├── constellation_dict.m    dictionnaires Gray normalisés (Es = 1)
│   ├── mapping.m               bits -> symboles
│   ├── demapping.m             symboles -> bits (distance euclidienne minimale)
│   ├── emetteur.m              suréchantillonnage + mise en forme NRZ/RRC
│   ├── canal_bbag.m            bruit blanc gaussien complexe, N0 = 1/(m*gamma_b)
│   ├── recepteur.m             filtre adapté, extraction à length(g) + delta
│   ├── calcul_teb.m            erreurs binaires et erreurs symboles
│   ├── simulation_ber.m        Monte-Carlo avec critère d'arrêt (200 erreurs / 1e6 bits)
│   ├── calcul_b99.m            DSP (Welch) et largeur B99
│   └── diagramme_oeil.m        diagramme de l'œil
├── simulations/
│   ├── simulation_emetteur.m       séance 1
│   ├── simulation_recepteur.m      séance 2 (bruit, sans bruit, constellations reçues)
│   ├── simulation_oeil.m           séance 2 (œil, décalages)
│   ├── simulation_teb.m            séance 3 (courbes de TEB et TES)
│   └── simulation_dimensionnement.m  séance 4
├── resultats/
│   ├── figures/    PNG générés
│   ├── tableaux/   CSV générés
│   └── donnees/    seance3_teb.mat
└── rapport/rapport_projet_1.md  (à exporter en PDF)
```

## 4. Exécution
1. Dézipper l'archive, ouvrir MATLAB, se placer dans le dossier `PROJET_1_COMMUNICATIONS_NUMERIQUES`.
2. Lancer :
   ```matlab
   main
   ```
   `main.m` ajoute les dossiers au chemin, fixe `rng(2026)` et exécute les séances 1 à 4 dans l'ordre. Aucune intervention manuelle.
3. Durée : `simulation_teb` est la plus longue (plusieurs minutes, 12 configurations × 8 points, jusqu'à 10⁶ bits par point). `simulation_dimensionnement` lit `resultats/donnees/seance3_teb.mat` : il faut donc que `simulation_teb` ait été exécuté avant (c'est le cas dans `main`).
4. Pour une séance seule (après `addpath('fonctions','simulations')`) : `simulation_emetteur`, `simulation_recepteur`, `simulation_oeil`, `simulation_teb`, `simulation_dimensionnement`.

## 5. Paramètres (conformes au sujet)
Rs = 100 ksymb/s (Ts = 10 µs) · L = 8 (Fs = 800 kHz, Te = 1,25 µs) · BPSK, QPSK, 16-QAM codage Gray (Es = 1) · NRZ (8 coeff.) et RRC (portée 10 symboles, 81 coeff.), α ∈ {0,25 ; 0,5 ; 0,75}, filtres normalisés à énergie 1 · Eb/N0 = 0:2:14 dB · blocs de 12 000 bits · arrêt à ≥ 200 erreurs ou 10⁶ bits (arrondi au bloc) · `rng(2026)`.

## 6. Où trouver les résultats
| Résultat | Fichier |
|---|---|
| Débits, Es, réciprocité, Gray | `resultats/tableaux/seance1_debits_es.csv` |
| B99 des filtres | `resultats/tableaux/seance1_b99.csv` |
| Puissance du bruit, test sans bruit | `seance2_puissance_bruit.csv`, `seance2_sans_bruit.csv` |
| Œil : TEB selon le décalage | `seance2_oeil_decalages.csv` |
| **TEB / TES complets (tableau CSV du sujet)** | `seance3_teb_complet.csv`, `seance3_tableau_qpsk.csv` |
| Contraintes, η, sensibilité au retard | `seance4_contraintes.csv`, `seance4_sensibilite_retard.csv` |
| Figures | `resultats/figures/*.png` (constellations, réponses impulsionnelles, DSP, réponse globale, œil, TEB, plan débit/bande) |

## 7. Reproductibilité
Chaque script fixe `rng(2026)` en début d'exécution ; deux exécutions successives de `main` sur la même version de MATLAB donnent les mêmes résultats. Une autre version de MATLAB ou une autre machine peut modifier légèrement les générateurs aléatoires et donc les TEB mesurés (écart attendu ≈ 1/√(nombre d'erreurs)).

## 8. Limites connues
- Synchronisation parfaite (sauf dans l'expérience de l'œil), canal BBAG sans évanouissement.
- À fort Eb/N0 (≥ 12 dB) aucun TEB n'est mesurable avec 10⁶ bits : une borne supérieure approchée à 95 % (3/N) est affichée à la place.
- Le critère B99 dépend de l'estimateur (Welch 1024/512/4096) ; la marge de RRC 0,75 sous 150 kHz est faible.

## 9. Références
- D. Guel, *Communications numériques*, U-JKZ, INF 2104 (`coursCommNum.pdf`).
- Sujet du Projet 1 (`ProjetN1_Communications_Numeriques_M1_UJKZ_2026_2027.pdf`).
- Documentation MATLAB : `rcosdesign`, `pwelch`.
"# PROJET_1_COMMUNICATIONS_NUMERIQUES" 
