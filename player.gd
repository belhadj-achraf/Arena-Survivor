extends Node2D

var main
var hp: float = 10.0
var radius: float = 16.0
var iframes: float = 0.0
var cds: Array = []
var aims: Array = []
# Joystick tactile flottant (touch ou souris émulée)
var touch_id: int = -1
var touch_origin = Vector2.ZERO
var touch_pos = Vector2.ZERO
var touch_dir = Vector2.ZERO
const JOY_RADIUS := 70.0

func _input(event):
	if main.state != "wave":
		touch_id = -1
		touch_dir = Vector2.ZERO
		return
	if event is InputEventScreenTouch:
		if event.pressed and touch_id == -1:
			touch_id = event.index
			touch_origin = event.position
			touch_pos = event.position
			touch_dir = Vector2.ZERO
		elif not event.pressed and event.index == touch_id:
			touch_id = -1
			touch_dir = Vector2.ZERO
	elif event is InputEventScreenDrag and event.index == touch_id:
		touch_pos = event.position
		var v = touch_pos - touch_origin
		if v.length() > JOY_RADIUS:
			touch_origin = touch_pos - v.normalized() * JOY_RADIUS
			v = touch_pos - touch_origin
		touch_dir = v / JOY_RADIUS

func sync_weapons():
	cds.clear()
	aims.clear()
	for i in main.weapons.size():
		cds.append(0.0)
		aims.append(-PI / 2.0)

func _process(delta):
	if main.state != "wave":
		return
	var dir = Vector2.ZERO
	# Touches physiques : WASD (= ZQSD sur AZERTY) + flèches
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		dir.y -= 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		dir.y += 1
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		dir.x -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		dir.x += 1
	var spd = 260.0 * maxf(0.3, 1.0 + main.st("speed") / 100.0)
	if dir != Vector2.ZERO:
		position += dir.normalized() * spd * delta
	elif touch_dir.length() > 0.15:
		position += touch_dir.limit_length(1.0) * spd * delta
	var a = main.arena
	position.x = clampf(position.x, a.position.x + radius, a.end.x - radius)
	position.y = clampf(position.y, a.position.y + radius, a.end.y - radius)

	iframes = maxf(0.0, iframes - delta)
	hp = minf(hp + main.st("regen") * 0.4 * delta, main.max_hp())

	var n = main.weapons.size()
	for i in n:
		var w = main.weapons[i]
		var off = Vector2.from_angle(TAU * i / n - PI / 2.0) * 28.0
		var gpos = position + off
		var reach = float(w["range"]) + main.st("range") * (0.4 if w["melee"] else 1.0)
		var target = main.nearest_enemy(gpos, reach)
		cds[i] = maxf(cds[i] - delta, 0.0)
		if target:
			aims[i] = (target.position - gpos).angle()
			if cds[i] <= 0.0:
				cds[i] = float(w["cd"]) / maxf(0.2, 1.0 + main.st("aspd") / 100.0)
				main.fire_weapon(w, gpos, aims[i])
	queue_redraw()

func _draw():
	var blink = iframes > 0.0 and int(Time.get_ticks_msec() / 80) % 2 == 0
	var col = Color(0.92, 0.78, 0.5)
	if blink:
		col = col.lerp(Color(1, 0.2, 0.2), 0.7)
	draw_circle(Vector2(2, 4), radius, Color(0, 0, 0, 0.3))
	draw_circle(Vector2.ZERO, radius, col)
	draw_circle(Vector2(-5, -3), 4.0, Color.WHITE)
	draw_circle(Vector2(5, -3), 4.0, Color.WHITE)
	draw_circle(Vector2(-5, -3), 1.8, Color.BLACK)
	draw_circle(Vector2(5, -3), 1.8, Color.BLACK)
	draw_arc(Vector2(0, 4), 5.0, 0.2, PI - 0.2, 8, Color(0.4, 0.2, 0.1), 2.0)
	var n = main.weapons.size()
	for i in n:
		if i >= aims.size():
			break
		var w = main.weapons[i]
		var off = Vector2.from_angle(TAU * i / n - PI / 2.0) * 28.0
		var tip = off + Vector2.from_angle(aims[i]) * 18.0
		draw_line(off, tip, Color(0.15, 0.15, 0.2), 8.0)
		draw_line(off, tip, w["color"], 5.0)
		draw_circle(off, 5.0, Color(0.3, 0.3, 0.35))
