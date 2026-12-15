extends Node2D

var main
var value: int = 1
var kind = "mat"
var attracted = false
var t: float = 0.0

func _process(delta):
	if main.state != "wave":
		return
	t += delta
	var pl = main.player
	var d = position.distance_to(pl.position)
	if not attracted and d < 90.0 + main.st("pickup"):
		attracted = true
	if attracted:
		position = position.move_toward(pl.position, 520.0 * delta)
	if d < 18.0:
		main.collect(value, kind)
		main.pickups.erase(self)
		queue_free()
		return
	queue_redraw()

func _draw():
	var bob = sin(t * 4.0) * 2.0
	if kind == "heart":
		draw_circle(Vector2(0, bob), 8.0, Color(1.0, 0.3, 0.4))
	else:
		var r = 5.0 + min(value, 8) * 0.4
		draw_circle(Vector2(0, bob), r, Color(0.4, 1.0, 0.4))
		draw_arc(Vector2(0, bob), r, 0, TAU, 16, Color(0.1, 0.5, 0.1), 1.5)
