extends Node2D

var main
var vel = Vector2.ZERO
var dmg: float = 1.0
var crit = false
var pierce: int = 0
var max_dist: float = 500.0
var traveled: float = 0.0
var color = Color.WHITE
var friendly = true
var radius: float = 5.0
var hit: Array = []

func _ready():
	add_to_group("bullets")

func _process(delta):
	if main.state != "wave":
		return
	var step = vel * delta
	position += step
	traveled += step.length()
	if traveled > max_dist or not main.arena.grow(40).has_point(position):
		queue_free()
		return
	if friendly:
		for e in main.enemies.duplicate():
			if e.spawn_t > 0.0 or hit.has(e):
				continue
			if position.distance_to(e.position) < e.radius + radius:
				hit.append(e)
				e.take_damage(dmg, crit, vel.normalized() * 160.0)
				if pierce <= 0:
					queue_free()
					return
				pierce -= 1
	else:
		if position.distance_to(main.player.position) < main.player.radius + radius:
			main.hurt_player(dmg)
			queue_free()
			return
	queue_redraw()

func _draw():
	if vel.length() > 0.0:
		draw_line(Vector2.ZERO, -vel.normalized() * 12.0, Color(color.r, color.g, color.b, 0.4), radius * 1.2)
	draw_circle(Vector2.ZERO, radius, color)
