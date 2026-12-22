<!--
SQUELETTE DU RAPPORT — Projet 1 (INF 2104, M1 SRI)
Règles d'usage :
 • ⟦…⟧ = à remplacer par VOS résultats MATLAB (jamais par une valeur inventée).
 • Colonne « Ordre de grandeur » = simple aide de contrôle : à supprimer avant le rendu.
 • Budget : 8 à 12 pages PDF hors annexes (voir le plan de pages en fin de fichier).
 • Export PDF suggéré : pandoc rapport_projet_1.md -o GroupeXX_rapport.pdf --toc -V geometry:margin=2cm
   (ou Word/LaTeX). Images : ../resultats/figures/*.png
-->

# Chaîne monoporteuse : filtrage, modulations et TEB
**Projet 1 — INF 2104 Communications numériques — Master 1 SRI — Université Joseph Ki-Zerbo**

**Groupe :** ⟦nom du groupe⟧
**Membres :** ⟦Nom Prénom⟧, ⟦Nom Prénom⟧, ⟦Nom Prénom⟧, ⟦Nom Prénom⟧
**Enseignant :** Dr Désiré Guel · **Date :** ⟦date de rendu⟧

\newpage

## 1. Introduction
Les communications modernes reposent sur des chaînes numériques en bande de base complexe où le choix de la modulation et du filtre de mise en forme règle le compromis entre débit, occupation spectrale et robustesse au bruit. Ce rapport étudie, par simulation MATLAB, une liaison monoporteuse à $R_s = 100$ ksymb/s et valide les résultats par la théorie du cours. ⟦1 à 2 phrases : annonce du plan.⟧

## 2. Objectifs et cahier des charges
Objectifs : concevoir la chaîne (mapping, mise en forme, canal BBAG, filtre adapté, décision), appliquer le critère de Nyquist, analyser constellations, DSP, TEB et compromis débit/bande.

| Paramètre | Valeur |
|---|---|
| Débit symbole $R_s$ ; période $T_s$ | 100 ksymb/s ; 10 µs |
| Suréchantillonnage $L$ ; $F_s$ ; $T_e$ | 8 ; 800 kHz ; 1,25 µs |
| Modulations (Gray) | BPSK, QPSK, 16-QAM |
| Filtres | NRZ ; RRC (10 symboles, 81 coeff.), $\alpha\in\{0{,}25 ; 0{,}5 ; 0{,}75\}$ |
| $E_b/N_0$ | 0 à 14 dB, pas de 2 dB |
| Blocs ; arrêt | 12 000 bits ; ≥ 200 erreurs ou $10^6$ bits par point |
| Graine | `rng(2026)` |
| Contraintes de dimensionnement | $R_b \ge 200$ kbit/s ; $B_{99}\le150$ kHz ; TEB $\le10^{-3}$ à 8 dB |

## 3. Fondements théoriques  *(cours : p. 39, 60–61, 73–79, 94, 113, 123–126, 141, 145)*
1. **Débits** : $m=\log_2M$, $R_b=mR_s$, $T_s=1/R_s$, $F_s=LR_s$.
2. **Énergie** : $E_{sym}=\frac1M\sum|a_i|^2E_{h_e}$ (p. 39) ; avec $\sum|g|^2=1$ et $E_s=1$, $E_b=E_s/m$.
3. **IES et Nyquist** : $z_k=a_kh(0)+\sum_{l\ne k}a_lh((k-l)T)+n(kT)$ ; IES nulle si $h(kT)=0$, $k\neq0$ (p. 60–61).
4. **Récepteur optimal** : $h_r(t)=h_e^*(-t)$, $h=h_e*h_r$ de Nyquist (p. 73–79) ; le RRC est la racine d'un cosinus surélevé (p. 77–78), bande $(1+\alpha)R_s$ (spectre complexe bilatéral).
5. **Bruit** : $N_0=1/(m\gamma_b)$, $w=\sqrt{N_0/2}(u+jv)$ ; $\mathrm{SNR}_{éch}=\frac mL\gamma_b\neq E_b/N_0$.
6. **TEB théorique** (Gray, récepteur optimal, p. 145) : $\mathrm{TEB}_{BPSK}=\mathrm{TEB}_{QPSK}=Q(\sqrt{2\gamma_b})$ ; $\mathrm{TEB}_{16QAM}\approx\frac34Q(\sqrt{0{,}8\gamma_b})$ ; $Q(x)=\frac12\mathrm{erfc}(x/\sqrt2)$.
7. **Efficacité spectrale** $\eta=R_b/B_{99}$ (p. 94).

## 4. Architecture de la chaîne
```
Bits → Mapping → Suréchantillonnage (L−1 zéros) → Filtre g[n] → BBAG → Filtre adapté g*[−n] → Échantillonnage (length(g) + kL) → Décision (distance min.) → Bits
```
⟦Insérer un schéma propre (draw.io ou Visualizer) et une phrase par bloc. Indiquer l'arborescence des fichiers MATLAB.⟧

## 5. Conception de l'émetteur et étude des modulations
### 5.1 Débits et normalisation
| Modulation | $M$ | $m$ | $R_b$ | Normalisation | $E_s$ mesuré |
|---|---|---|---|---|---|
| BPSK | 2 | 1 | 100 kbit/s | 1 | ⟦⟧ |
| QPSK | 4 | 2 | 200 kbit/s | $1/\sqrt2$ | ⟦⟧ |
| 16-QAM | 16 | 4 | 400 kbit/s | $1/\sqrt{10}$ | ⟦⟧ |

Preuve de $E_s=1$ pour la 16-QAM : $\mathbb E[|a|^2]=\frac{1}{10}\left(\frac{9+1+1+9}{4}\cdot2\right)=1$.

### 5.2 Codage de Gray et dictionnaires
⟦Tableau des mots → symboles des 3 modulations (cf. `constellation_dict.m`). Figure : `constellation_BPSK.png`, `constellation_QPSK.png`, `constellation_16QAM.png`. Résultat du test : réciprocité mapping/demapping sur tous les mots = ⟦oui/non⟧ ; distance de Hamming max entre voisins = ⟦1⟧.⟧

### 5.3 Filtres de mise en forme
Insertion de $L-1$ zéros puis convolution complète : $x[n]=\sum_ka_kg[n-kL]$ ; longueur $KL+N_g-1$ ; $N_g=8$ (NRZ) ou 81 (RRC) ; énergie unitaire. Retard du RRC : $(N_g-1)/2=40$ échantillons.
⟦Figures : `reponses_impulsionnelles.png`, `dix_symboles_mis_en_forme.png`. Interpréter la forme temporelle.⟧

### 5.4 Analyse spectrale
DSP par Welch (fenêtre 1024, recouvrement 512, FFT 4096), transitoires exclus ; $B_{99}$ entre les quantiles 0,5 % et 99,5 %.

| Filtre | $B_{99}$ mesuré (kHz) | $(1+\alpha)R_s$ (kHz) | Ordre de grandeur |
|---|---|---|---|
| NRZ | ⟦⟧ | — | ≈ 690 |
| RRC 0,25 | ⟦⟧ | 125 | ≈ 110 |
| RRC 0,5 | ⟦⟧ | 150 | ≈ 127 |
| RRC 0,75 | ⟦⟧ | 175 | ≈ 145 |

⟦Figure : `dsp_filtres.png`. Interpréter : NRZ en $\mathrm{sinc}^2$ (lobes en $1/f^2$, bande limitée ici par $F_s$) ; RRC strictement borné ; $B_{99}<(1+\alpha)R_s$ car 99 % de la puissance seulement ; effet du roll-off.⟧

## 6. Modélisation du canal et conception du récepteur
### 6.1 Canal BBAG
$E_b=1/m$, $N_0=1/(m\gamma_b)$, variance totale $N_0$ (soit $N_0/2$ sur Re et Im).

| $E_b/N_0$ (dB) | $N_0$ théorique | $P_w$ mesurée |
|---|---|---|
| 0 | 0,5 (QPSK) | ⟦⟧ |
| 8 | 0,0792 (QPSK) | ⟦⟧ |
| 14 | 0,0199 (QPSK) | ⟦⟧ |

### 6.2 Récepteur et justification du retard
Avec $g_{rx}[n]=g^*[N_g-1-n]$, $h=g*g_{rx}$ est l'autocorrélation de $g$, maximale en $n=N_g-1$ (0-based). Le symbole $k$ est donc à `Ng + k*L` en indexation MATLAB (retard total $N_g-1$ échantillons).
⟦Figure : `reponse_globale.png`.⟧

### 6.3 Validation sans bruit
| Modulation | Filtre | Erreurs (12 000 bits) | IES résiduelle |
|---|---|---|---|
| ⟦×12 lignes, depuis `seance2_sans_bruit.csv`⟧ | | | |

⟦Interpréter : NRZ → IES = 0 ; RRC tronqué → IES ≈ 10⁻³ à 10⁻² (troncature à 10 symboles), sans effet sur le TEB sans bruit.⟧

## 7. Constellations reçues et diagramme de l'œil
⟦Figures : `constellations_recues_QPSK.png`, `constellations_recues_16QAM.png` (0, 6, 12 dB) : commenter la dispersion et le recouvrement.⟧

**Œil QPSK, RRC 0,25, 8 dB (`oeil_qpsk_rrc025_8dB.png`)**

| Décalage (éch.) | Erreurs | Bits | TEB | Ordre de grandeur |
|---|---|---|---|---|
| −2 | ⟦⟧ | 12 000 | ⟦⟧ | ≈ 2·10⁻² |
| −1 | ⟦⟧ | 12 000 | ⟦⟧ | ≈ 2·10⁻³ |
| 0 | ⟦⟧ | 12 000 | ⟦⟧ | ≈ 2·10⁻⁴ (≈ 2 erreurs seulement) |
| +1 | ⟦⟧ | 12 000 | ⟦⟧ | ≈ 2·10⁻³ |
| +2 | ⟦⟧ | 12 000 | ⟦⟧ | ≈ 2·10⁻² |

⟦Interpréter : ouverture maximale à $t=0$ ; IES croissante avec le décalage ; limite statistique d'un bloc de 12 000 bits.⟧

## 8. Simulation du TEB et comparaison à la théorie
Protocole : blocs de 12 000 bits jusqu'à 200 erreurs ou $10^6$ bits ; TEB = erreurs/bits comparés ; TES calculé ; si 0 erreur, borne $3/N$ (marqueur ▼).
⟦Figures : `teb_3modulations_rrc025.png`, `teb_qpsk_filtres.png`. Tableau QPSK (`seance3_tableau_qpsk.csv`) : filtre, TEB, erreurs, bits, B99.⟧

| Filtre (QPSK, 8 dB) | TEB | Erreurs | Bits | $B_{99}$ (kHz) |
|---|---|---|---|---|
| NRZ | ⟦⟧ | ⟦⟧ | ⟦⟧ | ⟦⟧ |
| RRC 0,25 | ⟦⟧ | ⟦⟧ | ⟦⟧ | ⟦⟧ |
| RRC 0,5 | ⟦⟧ | ⟦⟧ | ⟦⟧ | ⟦⟧ |
| RRC 0,75 | ⟦⟧ | ⟦⟧ | ⟦⟧ | ⟦⟧ |

À discuter avec VOS courbes :
- BPSK = QPSK à $E_b/N_0$ fixé (deux BPSK orthogonales).
- 16-QAM ≈ 4 dB plus sensible : $d_{min}^2/E_b=1{,}6$ contre $4$ (QPSK).
- Filtre sans effet sur le TEB idéal ($h(0)=1$, bruit de variance $N_0$, IES ≈ 0) alors que $B_{99}$ varie beaucoup.
- Écarts à faible SNR (approximation de Gray en 16-QAM) ; fluctuation $\approx1/\sqrt{n}$ (≈ 7 % pour 200 erreurs) ; à ≥ 12 dB, borne 3/N seulement.

## 9. Dimensionnement multicritère
| Config. | $R_b$ | $B_{99}$ | TEB 8 dB | $R_b\ge200$ | $B_{99}\le150$ | TEB $\le10^{-3}$ | Verdict | η |
|---|---|---|---|---|---|---|---|---|
| ⟦12 lignes depuis `seance4_contraintes.csv`⟧ | | | | | | | | |

Ordre de grandeur attendu : seules QPSK + RRC (0,25 ; 0,5 ; 0,75) passent ; ⟦confirmer RRC 0,75 avec VOTRE B99 : marge faible vs 150 kHz⟧. Eb/N0 requis pour TEB = 10⁻³ : QPSK ≈ 6,8 dB, 16-QAM ≈ 10,5 dB.

**Comparaison des deux meilleures configurations** (à remplir avec `seance4_*.csv`) :

| Critère | QPSK RRC 0,25 | QPSK RRC 0,5 |
|---|---|---|
| TEB à 8 dB | ⟦⟧ | ⟦⟧ |
| Débit | 200 kbit/s | 200 kbit/s |
| Bande $B_{99}$ | ⟦⟧ | ⟦⟧ |
| η | ⟦⟧ | ⟦⟧ |
| Sensibilité au retard (TEB à ±1 éch.) | ⟦⟧ | ⟦⟧ |
| Complexité de détection | décision de signe sur I et Q | identique |

**Recommandations** : ⟦canal bruité ; synchronisation imparfaite ; bonne qualité et haut débit → justifier chacune par un chiffre de vos tableaux.⟧
Note : le sujet impose B99 ≤ 150 kHz ; ⟦préciser que RRC 0,75 est/n'est pas retenue selon vos mesures et le point confirmé avec l'enseignant.⟧

## 10. Discussion
⟦Écarts simulation/théorie et leurs causes ; limites (synchronisation parfaite, canal idéal, estimateur de B99, plafond de 10⁶ bits) ; pistes (synchronisation, canal sélectif, codage correcteur).⟧

## 11. Conclusion générale
⟦5 à 8 lignes : configuration retenue, chiffres clés (TEB, B99, η), enseignements.⟧

## Références
- D. Guel, *Communications numériques*, U-JKZ, INF 2104 (pages citées dans le texte).
- Sujet du Projet 1, U-JKZ, 2026-2027.
- Documentation MATLAB (`rcosdesign`, `pwelch`).

\newpage

## Annexes *(hors décompte des pages)*
- **A. Code MATLAB** : `constellation_dict.m`, `mapping.m`, `demapping.m`, `emetteur.m`, `canal_bbag.m`, `recepteur.m`, `calcul_teb.m`, `simulation_ber.m`, `calcul_b99.m`, `diagramme_oeil.m`, scripts de simulation, `main.m`.
- **B. Tableaux complets** : `seance3_teb_complet.csv` (12 courbes × 8 points : erreurs, bits, TEB, TES).
- **C. Figures complémentaires.**
- **D. Contributions des membres** (identique au README).

---

<!-- PLAN DE PAGES (hors annexes) : 1 titre · 0,5 intro+objectifs · 1,5 théorie · 0,5 architecture · 1,5 émetteur/modulations/spectre · 1,5 canal/récepteur/sans bruit · 1 constellations+œil · 2 TEB · 1,5 dimensionnement · 0,5 discussion+conclusion  ≈ 11 pages -->

<!-- LISTE DE CONTRÔLE AVANT RENDU
 [ ] main.m exécuté en entier sans erreur ; figures et CSV régénérés
 [ ] Tous les ⟦⟧ remplacés ; colonnes « Ordre de grandeur » supprimées
 [ ] Chaque figure : titre, unités, légende
 [ ] Noms des membres et contributions (rapport + README)
 [ ] Date de rendu confirmée avec l'enseignant
 [ ] Archive GroupeXX_Projet1.zip : rapport PDF 8–12 p., scripts, figures, CSV, README
-->
