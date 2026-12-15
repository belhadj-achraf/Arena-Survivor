extends Node2D
# HUD + effets (textes flottants, particules, slash)

var main

func _process(_d):
	queue_redraw()

func _draw():
	if main.state == "menu":
		return
	var font = ThemeDB.fallback_font
	# Effets
	for f in main.fx:
		var k = f["kind"]
		var a = clampf(f["t"] / f["life"], 0.0, 1.0)
		var c: Color = f["color"]
		if k == "dot":
			draw_circle(f["pos"], 1.0 + 3.0 * a, Color(c.r, c.g, c.b, a))
		elif k == "slash":
			draw_arc(f["pos"], f["r"], f["ang"] - 0.9, f["ang"] + 0.9, 14, Color(1, 1, 1, a), 5.0)
		elif k == "text":
			var p: Vector2 = f["pos"]
			draw_string(font, p + Vector2(1, 1), f["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, f["size"], Color(0, 0, 0, a))
			draw_string(font, p, f["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, f["size"], Color(c.r, c.g, c.b, a))
	# Barre du haut
	draw_rect(Rect2(0, 0, 1280, 72), Color(0.09, 0.09, 0.12))
	var maxhp = main.max_hp()
	var hpv = clampf(main.player.hp, 0.0, maxhp)
	draw_rect(Rect2(20, 10, 280, 24), Color(0.25, 0.05, 0.07))
	draw_rect(Rect2(20, 10, 280.0 * hpv / maxhp, 24), Color(0.85, 0.15, 0.2))
	draw_string(font, Vector2(28, 28), "PV  %d / %d" % [int(ceil(hpv)), int(maxhp)], HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
	var need = main.xp_needed()
	draw_rect(Rect2(20, 40, 280, 16), Color(0.05, 0.2, 0.08))
	draw_rect(Rect2(20, 40, 280.0 * float(main.xp) / float(need), 16), Color(0.3, 0.85, 0.35))
	draw_string(font, Vector2(28, 53), "Niv. %d   XP %d / %d" % [main.level, main.xp, need], HORIZONTAL_ALIGNMENT_LEFT, -1, 13)
	draw_string(font, Vector2(0, 30), "Vague %d / %d" % [main.wave, main.MAX_WAVE], HORIZONTAL_ALIGNMENT_CENTER, 1280, 22)
	if main.state == "wave":
		var tl = int(ceil(maxf(0.0, main.wave_time)))
		var tc = Color(1, 0.3, 0.3) if tl <= 5 else Color.WHITE
		draw_string(font, Vector2(0, 62), str(tl), HORIZONTAL_ALIGNMENT_CENTER, 1280, 32, tc)
	draw_string(font, Vector2(0, 30), "● %d" % main.materials, HORIZONTAL_ALIGNMENT_RIGHT, 1260, 24, Color(0.5, 1, 0.5))
	draw_string(font, Vector2(0, 56), "Kills : %d" % main.kills, HORIZONTAL_ALIGNMENT_RIGHT, 1260, 16, Color(0.8, 0.8, 0.8))
	# Armes (bas)
	var names: Array = []
	for w in main.weapons:
		names.append(w["name"])
	draw_string(font, Vector2(20, 708), "Armes : " + ", ".join(PackedStringArray(names)), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.8, 0.8, 0.8))
	draw_string(font, Vector2(0, 708), "Glisse pour bouger (ou ZQSD / flèches)", HORIZONTAL_ALIGNMENT_RIGHT, 1260, 16, Color(0.6, 0.6, 0.6))
	# Joystick
	var pl = main.player
	if pl.touch_id != -1:
		draw_arc(pl.touch_origin, pl.JOY_RADIUS, 0, TAU, 32, Color(1, 1, 1, 0.35), 3.0)
		var knob = pl.touch_origin + pl.touch_dir.limit_length(1.0) * pl.JOY_RADIUS
		draw_circle(knob, 26.0, Color(1, 1, 1, 0.45))
