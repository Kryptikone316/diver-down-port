extends Node2D
# SPDX-License-Identifier: MIT (written for this port, see licenses/Port-LICENSE.txt)
# A shadow that sinks into solid matter and rises out of it again. Written for this port: the game darkens the whole
# screen while she is under the surface, which costs too much on this device, so that shade is switched off (nodes.ini)
# and the idea is shown on her instead. The game's own files are not changed; nodes.ini adds this node to the player.

const BODY = Color(0.04, 0.02, 0.09)   # her own picture times this: all but black
const HAZE = Color(0.20, 0.10, 0.34)   # the loose wisps
const FADE = 0.34                      # seconds for the black shape to dissolve (the dive itself takes 0.25)
const TRAIL_LIFE = 0.24
const PUFF_LIFE = 0.36
# the resting haze, as rows around the point between and just under her eyes
const OVAL = [Rect2(-3, -9, 6, 2), Rect2(-5, -7, 10, 3), Rect2(-7, -4, 14, 9), Rect2(-5, 5, 10, 3), Rect2(-3, 8, 6, 2)]
const CORE = [Rect2(-2, -5, 4, 2), Rect2(-4, -3, 8, 7), Rect2(-2, 4, 4, 2)]

var player
var sprite
var under = false       # she is inside the ground
var moving = false      # the dive (or the way out) is in progress
var head_age = FADE     # age of the black shape that travels with her
var last_at = Vector2()
var ghosts = []         # [position, frame, flipped, age]
var puffs = []          # [position, drift, size, age]

func _ready():
	player = get_parent()
	sprite = player.get_node("sprite")
	set_as_toplevel(true)   # the trail stays where it was left
	position = Vector2()
	z_as_relative = false
	z_index = 9             # over the ground, under her eyes (10)
	var tween = player.get_node("twn_dive")
	tween.connect("tween_started", self, "_on_move_start")
	tween.connect("tween_completed", self, "_on_move_end")

func _on_move_start(_object, _key):
	under = sprite.modulate.a < 0.5   # the game has just hidden or shown her
	moving = true
	head_age = 0.0
	last_at = player.global_position
	_leave_ghost(last_at)
	_puff(last_at, 6)
	update()

func _on_move_end(_object, _key):
	moving = false
	update()

func _leave_ghost(at):
	ghosts.append([at, sprite.frame, sprite.flip_h, 0.0])

func _puff(at, count):
	var centre = at + Vector2(0, -9)
	for _i in range(count):
		var from = centre + Vector2(rand_range(-7.0, 7.0), rand_range(-9.0, 9.0))
		var drift = Vector2(rand_range(-12.0, 12.0), rand_range(-22.0, -4.0))
		puffs.append([from, drift, 2 + randi() % 3, rand_range(0.0, 0.1)])

func _process(delta):
	if not moving and head_age >= FADE and ghosts.empty() and puffs.empty():
		return   # nothing changes: nothing is redrawn
	head_age += delta
	if moving:
		var at = player.global_position
		if at.distance_to(last_at) >= 3.0:
			_leave_ghost(last_at)
			_puff(at, 2)
			last_at = at
	for i in range(ghosts.size() - 1, -1, -1):
		ghosts[i][3] += delta
		if ghosts[i][3] >= TRAIL_LIFE:
			ghosts.remove(i)
	for i in range(puffs.size() - 1, -1, -1):
		puffs[i][3] += delta
		puffs[i][0] += puffs[i][1] * delta
		if puffs[i][3] >= PUFF_LIFE:
			puffs.remove(i)
	update()

# her picture, darkened, grown about its middle by "grow"
func _shape(at, frame, flipped, grow, alpha):
	var texture = sprite.texture
	var w = texture.get_width() / sprite.hframes
	var h = texture.get_height()
	var size = Vector2(w * grow.x, h * grow.y).round()
	var rect = Rect2((at + sprite.position + sprite.offset - size / 2).round(), size)
	if flipped:
		rect.size.x = -rect.size.x
	draw_texture_rect_region(texture, rect, Rect2(frame * w, 0, w, h), Color(BODY.r, BODY.g, BODY.b, alpha))

func _draw():
	for g in ghosts:   # the trail thins and spreads like smoke
		var t = g[3] / TRAIL_LIFE
		_shape(g[0], g[1], g[2], Vector2(1.0 + 0.45 * t, 1.0 + 0.2 * t), 0.55 * (1.0 - t))
	if head_age < FADE:
		var t = head_age / FADE
		# stays dense at first, then goes quickly
		_shape(player.global_position, sprite.frame, sprite.flip_h, Vector2(1.0 + 0.15 * t, 1.0 - 0.15 * t), 1.0 - t * t)
	if under and not moving:
		# a faint haze around her eyes, so that it still reads as her
		var c = player.global_position.round() + Vector2(0, -10)
		for r in OVAL:
			draw_rect(Rect2(c + r.position, r.size), Color(BODY.r, BODY.g, BODY.b, 0.4))
		for r in CORE:
			draw_rect(Rect2(c + r.position, r.size), Color(BODY.r, BODY.g, BODY.b, 0.45))
	for p in puffs:
		var t = p[3] / PUFF_LIFE
		draw_rect(Rect2(p[0].round(), Vector2(p[2], p[2])), Color(HAZE.r, HAZE.g, HAZE.b, 0.8 * (1.0 - t)))
