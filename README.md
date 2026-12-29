# Sécurité d'un système OT / SCADA — Procédé à quatre cuves

Étude de la **sécurité d'un système cyber-physique industriel** (OT / SCADA) sur le procédé
à quatre cuves de Johansson : modélisation, commande, automate (GRAFCET), **attaque à dynamique
nulle** (furtive), **détection** et **protection**. Réalisé sous MATLAB / Simulink.

## Auteurs
- **Ghofrane Bouzidi**
- **Donia El Manaa**

**Encadrant :** Pr. Karim Chabir

---

## Aperçu

### Modèle Simulink complet
Système (4 cuves + PI + SCADA + GRAFCET) et zones attaque / détection / protection.

![Modèle Simulink](images/modele_simulink.png)

### L'attaque est invisible pour l'opérateur
L'écran SCADA affiche toujours les bonnes valeurs (`h1 = 12.6`, `h2 = 13.0`), alors que les cuves
cachées `h3` et `h4` dérivent déjà.

![Animation pendant l'attaque](images/animation_attaque.png)

### La protection neutralise l'attaque
Avec le capteur `h3` et le Moving Target Defense, l'attaque est démasquée et les niveaux reviennent
à la normale.

![Animation protection](images/animation_protection.png)

### Preuve de la furtivité (modèle linéaire)
Les sorties mesurées restent à zéro ; les états internes divergent en silence.

![Résultat attaque](images/resultat_attaque.png)

---

## Résumé du projet
Le procédé à 4 cuves est un système multivariable (2 entrées / 2 sorties). Le travail couvre
quatre étapes :

1. **Construire** — modèle non linéaire des 4 cuves, 2 correcteurs PI, automate (GRAFCET) et
   supervision SCADA interactive sous Simulink.
2. **Attaquer** — attaque à dynamique nulle au point non-minimal (P+) : invisible sur les sorties
   mesurées (`h1, h2`) tout en faisant diverger les états cachés (`h3, h4`).
3. **Détecter** — deux méthodes (capteur ajouté sur `h3` ; observateur + résidu).
4. **Protéger** — deux défenses : prévention structurelle (capteur `h3`) et Moving Target Defense
   (variation de `γ`).

---

## Contenu du dépôt
| Fichier | Description |
|---|---|
| `projet_complet.slx` | Modèle Simulink complet (système + SCADA + GRAFCET + attaque + détection + protection) |
| `quad_tank_params.m` | Paramètres (à exécuter **avant** le modèle) |
| `quad_tank_sim.m` | Simulation du procédé 4 cuves + commande PI (courbes) |
| `quad_tank_scada.m` | SCADA interactif (curseurs, jauges, voyants) |
| `animation_projet3.m` | Animation pédagogique (normal → attaque → détection → protection) |
| `attaque_dynamique_nulle.m` | Calcul et simulation de l'attaque à dynamique nulle |
| `detection_attaque.m` | Détection : capteur ajouté + observateur / résidu |
| `protection_attaque.m` | Protection : capteur `h3` (structurelle) + Moving Target Defense |
| `rapport.pdf` | Rapport complet du projet |
| `scripts_construction/` | Scripts ayant servi à générer le modèle Simulink (optionnels) |

---

## Comment exécuter
1. Ouvrir MATLAB dans le dossier du projet.
2. Exécuter **`quad_tank_params.m`** (charge tous les paramètres).
3. Ouvrir et lancer **`projet_complet.slx`** (**Run**), ou lancer les scripts `.m` individuels
   (`attaque_dynamique_nulle.m`, `detection_attaque.m`, `protection_attaque.m`, `animation_projet3.m`).

> ⚠️ Si un message *« Variable B has been deleted from base workspace »* apparaît, relancer d'abord
> `quad_tank_params.m`.

---

## Résultat principal
La furtivité d'une attaque à dynamique nulle repose sur la **structure des mesures** : la détecter
et s'en protéger impose de changer cette structure (capteur ajouté, observateur, variation de `γ`).

## Références
- K. H. Johansson, *The Quadruple-Tank Process*, IEEE TCST, 2000.
- A. Teixeira, H. Sandberg, K. H. Johansson, *Revealing Stealthy Attacks in Control Systems*.
- J.-Y. Keller, K. Chabir, D. Sauter, *Input reconstruction for networked control systems subject to deception attacks and data losses on control signals*, International Journal of Systems Science, 2016, vol. 47, no. 4, pp. 814-820.
