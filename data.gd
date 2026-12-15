extends RefCounted
# Toutes les données du jeu (armes, objets, upgrades, personnages).

const LABELS := {
	"max_hp": "PV max", "regen": "Régén. PV", "dmg": "% Dégâts", "aspd": "% Vit. d'attaque",
	"speed": "% Vitesse", "armor": "Armure", "crit": "% Critique", "range": "Portée",
	"pickup": "Portée ramassage", "lifesteal": "% Vol de vie",
}

const RARITY_NAMES := ["Commun", "Rare", "Épique"]
const RARITY_COLORS := [Color(1, 1, 1), Color(0.45, 0.7, 1.0), Color(0.8, 0.5, 1.0)]

const BASE_STATS := {
	"max_hp": 10.0, "regen": 0.0, "dmg": 0.0, "aspd": 0.0, "speed": 0.0,
	"armor": 0.0, "crit": 3.0, "range": 0.0, "pickup": 0.0, "lifesteal": 0.0,
}

const WEAPONS := {
	"pistol": {"name": "Pistolet", "dmg": 12, "cd": 0.5, "range": 450, "speed": 900, "pellets": 1,
		"spread": 0.04, "pierce": 0, "color": Color(1, 0.9, 0.4), "price": 15, "melee": false},
	"smg": {"name": "SMG", "dmg": 4, "cd": 0.1, "range": 380, "speed": 1000, "pellets": 1,
		"spread": 0.15, "pierce": 0, "color": Color(0.5, 0.9, 1.0), "price": 28, "melee": false},
	"shotgun": {"name": "Fusil à pompe", "dmg": 5, "cd": 0.9, "range": 320, "speed": 900, "pellets": 6,
		"spread": 0.3, "pierce": 0, "color": Color(1.0, 0.6, 0.3), "price": 32, "melee": false},
	"sniper": {"name": "Sniper", "dmg": 55, "cd": 1.6, "range": 800, "speed": 1500, "pellets": 1,
		"spread": 0.0, "pierce": 3, "color": Color(0.8, 1.0, 0.6), "price": 45, "melee": false},
	"knife": {"name": "Couteau", "dmg": 20, "cd": 0.45, "range": 100, "speed": 0, "pellets": 1,
		"spread": 0.0, "pierce": 0, "color": Color(0.85, 0.85, 0.95), "price": 18, "melee": true},
}

const ITEMS := [
	{"name": "Casque", "price": 18, "mods": {"armor": 2, "max_hp": 2}},
	{"name": "Bottes", "price": 16, "mods": {"speed": 12, "dmg": -3}},
	{"name": "Lunettes", "price": 20, "mods": {"crit": 8, "range": 30}},
	{"name": "Gants de boxe", "price": 22, "mods": {"dmg": 12, "speed": -5}},
	{"name": "Café", "price": 18, "mods": {"aspd": 15, "max_hp": -2}},
	{"name": "Gilet pare-balles", "price": 28, "mods": {"armor": 4, "speed": -6}},
	{"name": "Aimant", "price": 15, "mods": {"pickup": 60}},
	{"name": "Cœur", "price": 20, "mods": {"max_hp": 6, "regen": 1}},
	{"name": "Dents de vampire", "price": 26, "mods": {"lifesteal": 4, "max_hp": -1}},
	{"name": "Radar", "price": 24, "mods": {"range": 60, "aspd": -5}},
	{"name": "Épinards", "price": 14, "mods": {"regen": 3}},
	{"name": "Lame maudite", "price": 30, "mods": {"dmg": 20, "max_hp": -4}},
]

# Upgrades de level-up (une seule stat, multipliée par la rareté).
const UPGRADES := [
	{"mods": {"max_hp": 3}}, {"mods": {"regen": 2}}, {"mods": {"dmg": 8}},
	{"mods": {"aspd": 8}}, {"mods": {"speed": 6}}, {"mods": {"armor": 2}},
	{"mods": {"crit": 5}}, {"mods": {"range": 25}}, {"mods": {"pickup": 40}},
	{"mods": {"lifesteal": 2}},
]

const CHARACTERS := [
	{"name": "Patate", "desc": "Équilibré\nDépart : Pistolet", "mods": {}, "weapon": "pistol"},
	{"name": "Costaud", "desc": "+8 PV, +3 Armure, -10% Vitesse\nDépart : Couteau", "mods": {"max_hp": 8, "armor": 3, "speed": -10}, "weapon": "knife"},
	{"name": "Éclair", "desc": "+25% Vitesse, -3 PV\nDépart : SMG", "mods": {"speed": 25, "max_hp": -3}, "weapon": "smg"},
	{"name": "Chasseur", "desc": "+15% Crit, +60 Portée\nDépart : Sniper", "mods": {"crit": 15, "range": 60}, "weapon": "sniper"},
]
