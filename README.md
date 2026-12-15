# Arena Survivor (clone de Brotato) — Godot 4.3+

## Lancer
1. Ouvre Godot 4.3 (ou plus récent), **Import** → sélectionne `project.godot`.
2. F5 pour jouer.

## Contrôles
ZQSD / WASD / flèches pour bouger. Les armes visent et tirent **automatiquement**.

## Features
- 4 personnages, 5 armes (pistolet, SMG, fusil à pompe, sniper, couteau), max 6 armes
- XP + niveaux (choix de 1 upgrade parmi 4, raretés Commun/Rare/Épique)
- Boutique entre les vagues (armes + objets avec bonus/malus, reroll)
- Stats : PV, régén, dégâts, cadence, vitesse, armure, crit, portée, aimant, vol de vie
- 5 types d'ennemis (basic, rapide, tank, tireur, boss aux vagues 10 et 20)
- 20 vagues, écran de victoire / game over

## Structure
- `data.gd` : armes, objets, upgrades, personnages (le plus simple à modifier)
- `main.gd` : boucle de jeu, vagues, boutique, UI
- `player.gd`, `enemy.gd`, `bullet.gd`, `pickup.gd`, `overlay.gd` (HUD + effets)

Tout est dessiné par code (formes), donc il suffit de remplacer les `_draw()` par des `Sprite2D` pour ajouter tes vrais assets.
