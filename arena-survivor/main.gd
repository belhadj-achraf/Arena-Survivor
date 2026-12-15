extends Node2D
# Arena Survivor — clone de Brotato (Godot 4.3+)
# Boucle : vague -> level-ups -> boutique -> vague suivante ... jusqu'à la vague 20.

const D = preload("res://data.gd")
const PlayerS = preload("res://player.gd")
const EnemyS = preload("res://enemy.gd")
const BulletS = preload("res://bullet.gd")
const PickupS = preload("res://pickup.gd")
const OverlayS = preload("res://overlay.gd")

const MAX_WAVE := 20

var arena := Rect2(40, 80, 1200, 600)
var state := "menu"   # menu | wave | levelup | shop | over
var wave := 0
var wave_time := 0.0
var spawn_acc := 0.0
var materials := 0
var xp := 0
var level := 1
var pending_levelups := 0
var stats := {}
var weapons: Array = []
var items: Array = []
var kills := 0
var shake := 0.0
var player
var enemies: Array = []
var pickups: Array = []
var fx: Array = []
var shop_offers: Array = []
var reroll_cost := 2
var upgrade_choices: Array = []
var ui: CanvasLayer
var overlay
var rng := RandomNumberGenerator.new()

# ---------------------------------------------------------------- setup
func _ready():
	rng.randomize()
	RenderingServer.set_default_clear_color(Color(0.06, 0.06, 0.08))
	var hud_layer := CanvasLayer.new()
	hud_layer.layer = 2
	add_child(hud_layer)
	ui = CanvasLayer.new()
	ui.layer = 5
	add_child(ui)
	overlay = OverlayS.new()
	overlay.main = self
	hud_layer.add_child(overlay)
	player = PlayerS.new()
	player.main = self
	player.z_index = 5
	add_child(player)
	player.visible = false
	stats = D.BASE_STATS.duplicate()
	show_menu()

func st(k: String) -> float:
	return float(stats[k])

func max_hp() -> float:
	return maxf(1.0, st("max_hp"))

func xp_needed() -> int:
	return 5 + level * 3

func _draw():
	draw_rect(arena, Color(0.13, 0.15, 0.17))
	var x = arena.position.x
	while x <= arena.end.x:
		draw_line(Vector2(x, arena.position.y), Vector2(x, arena.end.y), Color(1, 1, 1, 0.035), 1.0)
		x += 40.0
	var y = arena.position.y
	while y <= arena.end.y:
		draw_line(Vector2(arena.position.x, y), Vector2(arena.end.x, y), Color(1, 1, 1, 0.035), 1.0)
		y += 40.0
	draw_rect(arena, Color(0.9, 0.5, 0.2), false, 3.0)

# ---------------------------------------------------------------- boucle
func _process(delta):
	for i in range(fx.size() - 1, -1, -1):
		var f = fx[i]
		f["t"] -= delta
		f["pos"] += f["vel"] * delta
		if f["t"] <= 0.0:
			fx.remove_at(i)
	shake = maxf(0.0, shake - 30.0 * delta)
	if shake > 0.0:
		position = Vector2(rng.randf_range(-shake, shake), rng.randf_range(-shake, shake))
	else:
		position = Vector2.ZERO
	if state != "wave":
		return
	wave_time -= delta
	spawn_acc += delta * (1.4 + wave * 0.35)
	while spawn_acc >= 1.0:
		spawn_acc -= 1.0
		if enemies.size() < 90:
			spawn_enemy()
	if wave_time <= 0.0:
		end_wave()

# ---------------------------------------------------------------- flow
func start_game(ch: Dictionary):
	stats = D.BASE_STATS.duplicate()
	add_mods(ch["mods"])
	weapons = [D.WEAPONS[ch["weapon"]].duplicate()]
	items.clear()
	wave = 0
	materials = 0
	xp = 0
	level = 1
	pending_levelups = 0
	kills = 0
	cleanup()
	start_wave()

func start_wave():
	wave += 1
	state = "wave"
	clear_ui()
	wave_time = minf(20.0 + (wave - 1) * 5.0, 60.0)
	spawn_acc = 0.0
	player.position = arena.get_center()
	player.hp = max_hp()
	player.iframes = 1.0
	player.sync_weapons()
	player.visible = true
	for i in 4:
		spawn_enemy()
	if wave % 10 == 0:
		spawn_enemy("boss")

func end_wave():
	state = "between"
	for e in enemies:
		e.queue_free()
	enemies.clear()
	get_tree().call_group("bullets", "queue_free")
	for p in pickups.duplicate():
		collect(p.value, p.kind)
		p.queue_free()
	pickups.clear()
	if wave >= MAX_WAVE:
		state = "over"
		show_end(true)
	elif pending_levelups > 0:
		show_levelup()
	else:
		enter_shop()

func cleanup():
	for e in enemies:
		e.queue_free()
	enemies.clear()
	for p in pickups:
		p.queue_free()
	pickups.clear()
	get_tree().call_group("bullets", "queue_free")
	fx.clear()

# ---------------------------------------------------------------- ennemis
func pick_kind() -> String:
	var r = rng.randf()
	if wave >= 5 and r < 0.10:
		return "tank"
	if wave >= 3 and r < 0.28:
		return "shooter"
	if wave >= 2 and r < 0.50:
		return "fast"
	return "basic"

func spawn_enemy(kind := ""):
	if kind == "":
		kind = pick_kind()
	var e = EnemyS.new()
	e.main = self
	e.setup(kind, wave)
	var p = arena.get_center()
	for i in 20:
		p = Vector2(rng.randf_range(arena.position.x + 30, arena.end.x - 30), rng.randf_range(arena.position.y + 30, arena.end.y - 30))
		if p.distance_to(player.position) > 250.0:
			break
	e.position = p
	e.z_index = 1
	add_child(e)
	enemies.append(e)

func nearest_enemy(pos: Vector2, reach: float):
	var best = null
	var bd = 1e9
	for e in enemies:
		if e.spawn_t > 0.0:
			continue
		var d = pos.distance_to(e.position) - e.radius
		if d <= reach and d < bd:
			bd = d
			best = e
	return best

func kill_enemy(e):
	if not enemies.has(e):
		return
	enemies.erase(e)
	kills += 1
	var p = PickupS.new()
	p.main = self
	p.position = e.position
	p.value = e.drop
	add_child(p)
	pickups.append(p)
	if rng.randf() < 0.03:
		var h = PickupS.new()
		h.main = self
		h.kind = "heart"
		h.position = e.position + Vector2(12, 0)
		add_child(h)
		pickups.append(h)
	if rng.randf() * 100.0 < st("lifesteal"):
		player.hp = minf(player.hp + 1.0, max_hp())
	burst(e.position, e.color, 8)
	e.queue_free()

func spawn_enemy_bullet(pos: Vector2, ang: float, d: float, spd: float):
	var b = BulletS.new()
	b.main = self
	b.position = pos
	b.vel = Vector2.from_angle(ang) * spd
	b.dmg = d
	b.friendly = false
	b.color = Color(1.0, 0.35, 0.35)
	b.radius = 6.0
	b.max_dist = 900.0
	b.z_index = 3
	add_child(b)

# ---------------------------------------------------------------- combat
func fire_weapon(w: Dictionary, pos: Vector2, ang: float):
	var base = float(w["dmg"]) * (1.0 + st("dmg") / 100.0)
	if w["melee"]:
		var reach = float(w["range"]) + st("range") * 0.4
		var crit = rng.randf() * 100.0 < st("crit")
		var d = base * (2.0 if crit else 1.0)
		for e in enemies.duplicate():
			if e.spawn_t > 0.0:
				continue
			var to: Vector2 = e.position - pos
			if to.length() < reach + e.radius and absf(angle_difference(ang, to.angle())) < 1.0:
				e.take_damage(d, crit, Vector2.from_angle(ang) * 350.0)
		fx.append({"kind": "slash", "pos": pos, "vel": Vector2.ZERO, "t": 0.15, "life": 0.15, "color": Color.WHITE, "ang": ang, "r": reach * 0.8})
		return
	for i in int(w["pellets"]):
		var crit = rng.randf() * 100.0 < st("crit")
		var b = BulletS.new()
		b.main = self
		b.position = pos
		var sp = float(w["spread"])
		b.vel = Vector2.from_angle(ang + rng.randf_range(-sp, sp)) * float(w["speed"])
		b.dmg = base * (2.0 if crit else 1.0)
		b.crit = crit
		b.pierce = int(w["pierce"])
		b.max_dist = float(w["range"]) + st("range") + 60.0
		b.color = w["color"]
		b.z_index = 3
		add_child(b)

func hurt_player(d: float):
	if state != "wave" or player.iframes > 0.0:
		return
	var armor = maxf(st("armor"), -5.0)
	var dmg = maxf(1.0, round(d / (1.0 + armor / 10.0)))
	player.hp -= dmg
	player.iframes = 0.45
	shake = 8.0
	add_text(player.position + Vector2(0, -30), "-%d" % int(dmg), Color(1, 0.3, 0.3), true)
	if player.hp <= 0.0:
		state = "over"
		show_end(false)

func collect(value: int, kind: String):
	if kind == "heart":
		player.hp = minf(player.hp + 3.0, max_hp())
		return
	materials += value
	xp += value
	while xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		pending_levelups += 1
		stats["max_hp"] = st("max_hp") + 1.0
		player.hp += 1.0

# ---------------------------------------------------------------- effets
func add_text(pos: Vector2, text: String, color: Color, big := false):
	if fx.size() > 400:
		return
	fx.append({"kind": "text", "pos": pos, "vel": Vector2(rng.randf_range(-15, 15), -50), "t": 0.6, "life": 0.6, "color": color, "text": text, "size": 22 if big else 15})

func burst(pos: Vector2, color: Color, n: int):
	if fx.size() > 400:
		return
	for i in n:
		fx.append({"kind": "dot", "pos": pos, "vel": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(80, 200), "t": 0.35, "life": 0.35, "color": color})

# ---------------------------------------------------------------- stats / mods
func add_mods(mods: Dictionary, mult: float = 1.0):
	for k in mods:
		stats[k] = float(stats[k]) + round(float(mods[k]) * mult)

func mods_text(mods: Dictionary, mult: float = 1.0) -> String:
	var lines: Array = []
	for k in mods:
		lines.append("%+d %s" % [int(round(float(mods[k]) * mult)), D.LABELS[k]])
	return "\n".join(PackedStringArray(lines))

func stats_text() -> String:
	var s = "PV max %d · Régén %d · Dégâts %+d%% · Vit.att. %+d%% · Vitesse %+d%%\n" % [int(st("max_hp")), int(st("regen")), int(st("dmg")), int(st("aspd")), int(st("speed"))]
	s += "Armure %d · Crit %d%% · Portée %+d · Ramassage %+d · Vol de vie %d%%\n" % [int(st("armor")), int(st("crit")), int(st("range")), int(st("pickup")), int(st("lifesteal"))]
	var wn: Array = []
	for w in weapons:
		wn.append(w["name"])
	s += "Armes (%d/6) : %s\n" % [weapons.size(), ", ".join(PackedStringArray(wn))]
	s += "Objets : %s" % (", ".join(PackedStringArray(items)) if items.size() > 0 else "aucun")
	return s

# ---------------------------------------------------------------- UI helpers
func clear_ui():
	for c in ui.get_children():
		c.queue_free()

func make_center() -> VBoxContainer:
	var bg := ColorRect.new()
	bg.color = Color(0, 0, 0, 0.78)
	ui.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var cc := CenterContainer.new()
	bg.add_child(cc)
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	cc.add_child(vb)
	return vb

func lbl(parent: Node, text: String, size: int = 20, color: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l

func btn(parent: Node, text: String, cb: Callable, min_size: Vector2 = Vector2(220, 48)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func hbox(parent: Node) -> HBoxContainer:
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 14)
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(hb)
	return hb

# ---------------------------------------------------------------- écrans
func show_menu():
	state = "menu"
	cleanup()
	player.visible = false
	clear_ui()
	var vb = make_center()
	lbl(vb, "ARENA SURVIVOR", 60, Color(1, 0.8, 0.3))
	lbl(vb, "Survis à 20 vagues · récolte, monte de niveau, achète des armes et des objets", 18, Color(0.8, 0.8, 0.8))
	lbl(vb, "Choisis ton personnage", 26)
	var hb = hbox(vb)
	for ch in D.CHARACTERS:
		btn(hb, "%s\n\n%s" % [ch["name"], ch["desc"]], start_game.bind(ch), Vector2(250, 150))

func show_end(win: bool):
	clear_ui()
	var vb = make_center()
	lbl(vb, "VICTOIRE !" if win else "GAME OVER", 64, Color(0.5, 1, 0.5) if win else Color(1, 0.3, 0.3))
	lbl(vb, "Vague %d · Niveau %d · %d ennemis tués" % [wave, level, kills], 26)
	btn(vb, "Rejouer", show_menu, Vector2(260, 56))

func roll_upgrade() -> Dictionary:
	var base = D.UPGRADES.pick_random()
	var r = rng.randf() + wave * 0.012
	var tier = 1
	if r > 0.97:
		tier = 3
	elif r > 0.68:
		tier = 2
	return {"mods": base["mods"], "tier": tier}

func show_levelup():
	state = "levelup"
	upgrade_choices.clear()
	for i in 4:
		upgrade_choices.append(roll_upgrade())
	clear_ui()
	var vb = make_center()
	lbl(vb, "NIVEAU %d !" % level, 44, Color(0.5, 1, 0.5))
	lbl(vb, "Choisis une amélioration (%d restante(s))" % pending_levelups, 22)
	var hb = hbox(vb)
	for i in upgrade_choices.size():
		var u = upgrade_choices[i]
		var t: int = u["tier"]
		var b = btn(hb, "[%s]\n\n%s" % [D.RARITY_NAMES[t - 1], mods_text(u["mods"], float(t))], pick_upgrade.bind(i), Vector2(220, 130))
		b.add_theme_color_override("font_color", D.RARITY_COLORS[t - 1])

func pick_upgrade(i: int):
	var u = upgrade_choices[i]
	add_mods(u["mods"], float(u["tier"]))
	pending_levelups -= 1
	if pending_levelups > 0:
		show_levelup()
	else:
		enter_shop()

func roll_offer() -> Dictionary:
	var mul = 1.0 + (wave - 1) * 0.08
	if rng.randf() < 0.35:
		var key = D.WEAPONS.keys().pick_random()
		var w = D.WEAPONS[key]
		return {"type": "weapon", "key": key, "name": w["name"], "price": int(w["price"] * mul), "sold": false}
	var it = D.ITEMS.pick_random()
	return {"type": "item", "item": it, "name": it["name"], "price": int(it["price"] * mul), "sold": false}

func enter_shop():
	state = "shop"
	shop_offers.clear()
	for i in 4:
		shop_offers.append(roll_offer())
	reroll_cost = 1 + int(wave / 2.0)
	show_shop()

func show_shop():
	clear_ui()
	var vb = make_center()
	lbl(vb, "BOUTIQUE — fin de la vague %d" % wave, 34, Color(1, 0.85, 0.3))
	lbl(vb, "Matériaux : %d ●" % materials, 24, Color(0.5, 1, 0.5))
	var hb = hbox(vb)
	for i in shop_offers.size():
		var o = shop_offers[i]
		var desc = ""
		if o["type"] == "weapon":
			var w = D.WEAPONS[o["key"]]
			desc = "ARME\nDégâts %d · Cadence %.2fs\nPortée %d" % [w["dmg"], w["cd"], w["range"]]
		else:
			desc = mods_text(o["item"]["mods"])
		var text = "%s\n\n%s\n\n%d ●" % [o["name"], desc, o["price"]]
		if o["sold"]:
			text = "VENDU"
		var b = btn(hb, text, buy.bind(i), Vector2(230, 200))
		b.disabled = o["sold"] or materials < o["price"] or (o["type"] == "weapon" and weapons.size() >= 6)
	var hb2 = hbox(vb)
	var rb = btn(hb2, "Relancer (%d ●)" % reroll_cost, reroll)
	rb.disabled = materials < reroll_cost
	btn(hb2, "Vague suivante ▶", start_wave, Vector2(260, 48))
	lbl(vb, stats_text(), 16, Color(0.8, 0.8, 0.8))

func buy(i: int):
	var o = shop_offers[i]
	if o["sold"] or materials < o["price"]:
		return
	if o["type"] == "weapon":
		if weapons.size() >= 6:
			return
		weapons.append(D.WEAPONS[o["key"]].duplicate())
	else:
		add_mods(o["item"]["mods"])
		items.append(o["name"])
	materials -= o["price"]
	o["sold"] = true
	show_shop()

func reroll():
	if materials < reroll_cost:
		return
	materials -= reroll_cost
	reroll_cost += 1
	shop_offers.clear()
	for i in 4:
		shop_offers.append(roll_offer())
	show_shop()
