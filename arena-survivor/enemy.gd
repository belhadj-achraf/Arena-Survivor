extends Node2D

var main
var kind = "basic"
var hp: float = 10.0
var max_hp: float = 10.0
var speed: float = 100.0
var dmg: float = 1.0
var radius: float = 14.0
var color = Color(0.85, 0.3, 0.3)
var spawn_t: float = 0.8
var shoot_cd: float = 2.0
var hit_flash: float = 0.0
var knock = Vector2.ZERO
var drop: int = 1
var phase: float = 0.0
var life: float = 0.0
var dead = false

func setup(k, wave):
	kind = k
	var hm = 1.0 + wave * 0.22
	var dm = 1.0 + wave * 0.08
	match k:
		"basic":
			max_hp = 10.0 * hm
			speed = 95.0 + wave * 2.0
			dmg = 1.0 * dm
			radius = 14.0
			color = Color(0.85, 0.3, 0.3)
			drop = 1
		"fast":
			max_hp = 6.0 * hm
			speed = 175.0 + wave * 2.0
			dmg = 1.0 * dm
			radius = 11.0
			color = Color(0.95, 0.7, 0.2)
			drop = 1
		"tank":
			max_hp = 45.0 * hm
			speed = 62.0
			dmg = 3.0 * dm
			radius = 24.0
			color = Color(0.55, 0.35, 0.8)
			drop = 4
		"shooter":
			max_hp = 12.0 * hm
			speed = 70.0
			dmg = 2.0 * dm
			radius = 13.0
			color = Color(0.3, 0.75, 0.55)
			drop = 2
		"boss":
			max_hp = 500.0 * hm
			speed = 70.0
			dmg = 4.0 * dm
			radius = 44.0
			color = Color(0.85, 0.1, 0.4)
			drop = 25
	hp = max_hp
	phase = randf() * TAU
	shoot_cd = randf_range(1.0, 2.5)

func _process(delta):
	if main.state != "wave":
		return
	hit_flash = maxf(0.0, hit_flash - delta)
	if spawn_t > 0.0:
		spawn_t -= delta
		queue_redraw()
		return
	life += delta
	var pl = main.player
	var to = pl.position - position
	var dist = to.length()
	var dir = to / maxf(dist, 0.001)
	var vel = Vector2.ZERO
	if kind == "shooter":
		if dist > 320.0:
			vel = dir * speed
		elif dist < 240.0:
			vel = -dir * speed
		else:
			vel = dir.orthogonal() * speed * 0.5
		shoot_cd -= delta
		if shoot_cd <= 0.0:
			shoot_cd = 2.2
			main.spawn_enemy_bullet(position, to.angle(), round(dmg), 320.0)
	elif kind == "boss":
		vel = dir * speed
		shoot_cd -= delta
		if shoot_cd <= 0.0:
			shoot_cd = 3.0
			for i in 12:
				main.spawn_enemy_bullet(position, phase + TAU * i / 12.0, round(dmg), 240.0)
			phase += 0.2
	else:
		vel = dir * speed + dir.orthogonal() * sin(life * 3.0 + phase) * speed * 0.35
	position += (vel + knock) * delta
	knock = knock.move_toward(Vector2.ZERO, 1400.0 * delta)
	var a = main.arena
	position.x = clampf(position.x, a.position.x + radius, a.end.x - radius)
	position.y = clampf(position.y, a.position.y + radius, a.end.y - radius)
	if dist < radius + pl.radius:
		main.hurt_player(round(dmg))
	queue_redraw()

func take_damage(d: float, crit: bool, kb: Vector2):
	if dead:
		return
	hp -= d
	hit_flash = 0.08
	if kind != "boss":
		knock += kb * (0.4 if kind == "tank" else 1.0)
	main.add_text(position + Vector2(0, -radius - 6), str(int(round(d))), Color(1, 0.9, 0.2) if crit else Color(1, 1, 1), crit)
	if hp <= 0.0:
		dead = true
		main.kill_enemy(self)

func _draw():
	if spawn_t > 0.0:
		var al = 0.4 + 0.6 * absf(sin(spawn_t * 14.0))
		var c = Color(1, 0.2, 0.2, al)
		draw_line(Vector2(-9, -9), Vector2(9, 9), c, 3.0)
		draw_line(Vector2(9, -9), Vector2(-9, 9), c, 3.0)
		return
	var col = Color.WHITE if hit_flash > 0.0 else color
	draw_circle(Vector2(2, 3), radius, Color(0, 0, 0, 0.3))
	draw_circle(Vector2.ZERO, radius, col)
	var look = (main.player.position - position).normalized()
	var ex = radius * 0.35
	draw_circle(Vector2(-ex, -radius * 0.15), radius * 0.22, Color.WHITE)
	draw_circle(Vector2(ex, -radius * 0.15), radius * 0.22, Color.WHITE)
	draw_circle(Vector2(-ex, -radius * 0.15) + look * radius * 0.08, radius * 0.1, Color.BLACK)
	draw_circle(Vector2(ex, -radius * 0.15) + look * radius * 0.08, radius * 0.1, Color.BLACK)
	if kind == "boss" or kind == "tank" or hp < max_hp:
		var w = radius * 2.0
		draw_rect(Rect2(-w / 2.0, -radius - 12.0, w, 4.0), Color(0.2, 0, 0))
		draw_rect(Rect2(-w / 2.0, -radius - 12.0, w * clampf(hp / max_hp, 0.0, 1.0), 4.0), Color(0.9, 0.2, 0.2))
