extends Node2D

const GRAVITY := 1900.0
const SPEED := 300.0
const JUMP_V := -720.0
const COYOTE := 0.10
const BUFFER := 0.12

var player: CharacterBody2D
var cam: Camera2D
var fade: ColorRect
var hint: Label
var end_label: Label
var touches: Dictionary = {}
var jump_last := false
var coyote_t := 0.0
var buffer_t := 0.0
var finished := false
var view := Vector2(1280.0, 720.0)
var level_end := 3700.0

func _ready() -> void:
	view = get_viewport().get_visible_rect().size
	_build_background()
	_build_level()
	_build_player()
	_build_hud()
	_intro()

func _build_background() -> void:
	var cl := CanvasLayer.new()
	cl.layer = -10
	add_child(cl)
	var bg := ColorRect.new()
	bg.color = Color(0.027, 0.035, 0.043)
	bg.position = Vector2.ZERO
	bg.size = view
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(bg)

func _plat(x: float, y: float, w: float, h: float) -> void:
	var b := StaticBody2D.new()
	b.position = Vector2(x + w * 0.5, y + h * 0.5)
	var cs := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = Vector2(w, h)
	cs.shape = rs
	b.add_child(cs)
	var p := Polygon2D.new()
	p.polygon = PackedVector2Array([Vector2(-w * 0.5, -h * 0.5), Vector2(w * 0.5, -h * 0.5), Vector2(w * 0.5, h * 0.5), Vector2(-w * 0.5, h * 0.5)])
	p.color = Color(0.085, 0.095, 0.105)
	b.add_child(p)
	var e := Polygon2D.new()
	e.polygon = PackedVector2Array([Vector2(-w * 0.5, -h * 0.5), Vector2(w * 0.5, -h * 0.5), Vector2(w * 0.5, -h * 0.5 + 5.0), Vector2(-w * 0.5, -h * 0.5 + 5.0)])
	e.color = Color(0.24, 0.225, 0.20)
	b.add_child(e)
	add_child(b)

func _torch(x: float, y: float) -> void:
	var t := Torch.new()
	t.position = Vector2(x, y)
	add_child(t)

func _build_level() -> void:
	_plat(-200.0, 640.0, 1100.0, 200.0)
	_plat(1010.0, 640.0, 380.0, 200.0)
	_plat(1490.0, 560.0, 260.0, 40.0)
	_plat(1830.0, 480.0, 220.0, 40.0)
	_plat(2130.0, 400.0, 200.0, 40.0)
	_plat(2430.0, 640.0, 520.0, 200.0)
	_plat(3040.0, 560.0, 240.0, 40.0)
	_plat(3360.0, 640.0, 700.0, 200.0)
	_torch(340.0, 600.0)
	_torch(1180.0, 600.0)
	_torch(2600.0, 600.0)
	_torch(3520.0, 600.0)
	var area := Area2D.new()
	area.position = Vector2(level_end, 520.0)
	var cs := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = Vector2(60.0, 240.0)
	cs.shape = rs
	area.add_child(cs)
	add_child(area)
	area.body_entered.connect(_on_end)

func _build_player() -> void:
	player = CharacterBody2D.new()
	player.position = Vector2(160.0, 520.0)
	var cs := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = Vector2(26.0, 52.0)
	cs.shape = rs
	player.add_child(cs)
	var cloak := Polygon2D.new()
	cloak.polygon = PackedVector2Array([Vector2(-16.0, 26.0), Vector2(16.0, 26.0), Vector2(13.0, -4.0), Vector2(6.0, -18.0), Vector2(-6.0, -18.0), Vector2(-13.0, -4.0)])
	cloak.color = Color(0.13, 0.12, 0.12)
	player.add_child(cloak)
	var head := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(10):
		var a := TAU * float(i) / 10.0
		pts.append(Vector2(cos(a) * 9.0, -26.0 + sin(a) * 10.0))
	head.polygon = pts
	head.color = Color(0.80, 0.76, 0.66)
	player.add_child(head)
	add_child(player)
	cam = Camera2D.new()
	cam.position_smoothing_enabled = true
	cam.position_smoothing_speed = 6.0
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_bottom = 720
	cam.limit_right = int(level_end + 260.0)
	player.add_child(cam)
	cam.make_current()

func _build_hud() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	hint = Label.new()
	hint.text = "A / D ou fleches : marcher     ESPACE : sauter"
	hint.add_theme_color_override("font_color", Color(0.72, 0.68, 0.60, 0.85))
	hint.add_theme_font_size_override("font_size", 20)
	hint.position = Vector2(48.0, 660.0)
	cl.add_child(hint)
	var pad := TouchPad.new()
	pad.position = Vector2.ZERO
	pad.size = view
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.visible = DisplayServer.is_touchscreen_available()
	cl.add_child(pad)
	fade = ColorRect.new()
	fade.color = Color(0.0, 0.0, 0.0, 1.0)
	fade.position = Vector2.ZERO
	fade.size = view
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(fade)
	end_label = Label.new()
	end_label.text = "A suivre."
	end_label.add_theme_color_override("font_color", Color(0.85, 0.79, 0.68))
	end_label.add_theme_font_size_override("font_size", 40)
	end_label.position = view * 0.5 - Vector2(90.0, 24.0)
	end_label.modulate.a = 0.0
	cl.add_child(end_label)

func _intro() -> void:
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 0.0, 2.4)
	var tw2 := create_tween()
	tw2.tween_interval(8.0)
	tw2.tween_property(hint, "modulate:a", 0.0, 2.0)

func _on_end(body: Node) -> void:
	if finished:
		return
	if body != player:
		return
	finished = true
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 1.4)
	tw.tween_callback(_show_end)

func _show_end() -> void:
	var tw := create_tween()
	tw.tween_property(end_label, "modulate:a", 1.0, 1.6)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touches[event.index] = event.position
		else:
			touches.erase(event.index)
	elif event is InputEventScreenDrag:
		touches[event.index] = event.position

func _touch_state() -> Vector2:
	var left := false
	var right := false
	var jump := false
	for k in touches.keys():
		var p: Vector2 = touches[k]
		var nx := p.x / maxf(view.x, 1.0)
		var ny := p.y / maxf(view.y, 1.0)
		if ny < 0.45:
			continue
		if nx < 0.32:
			left = true
		elif nx < 0.62:
			right = true
		else:
			jump = true
	var dx := 0.0
	if right:
		dx += 1.0
	if left:
		dx -= 1.0
	return Vector2(dx, 1.0 if jump else 0.0)

func _physics_process(delta: float) -> void:
	if finished:
		player.velocity.x = 0.0
		return
	var dir := 0.0
	if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
		dir -= 1.0
	if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
		dir += 1.0
	var tap := _touch_state()
	dir += tap.x
	var jump_down := Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_W) or tap.y > 0.5
	if jump_down and not jump_last:
		buffer_t = BUFFER
	jump_last = jump_down
	buffer_t = maxf(0.0, buffer_t - delta)
	if player.is_on_floor():
		coyote_t = COYOTE
	else:
		coyote_t = maxf(0.0, coyote_t - delta)
	if buffer_t > 0.0 and coyote_t > 0.0:
		player.velocity.y = JUMP_V
		buffer_t = 0.0
		coyote_t = 0.0
	if not jump_down and player.velocity.y < -160.0:
		player.velocity.y = -160.0
	dir = clampf(dir, -1.0, 1.0)
	player.velocity.x = dir * SPEED
	player.velocity.y += GRAVITY * delta
	player.move_and_slide()
	if player.position.y > 900.0:
		player.position = Vector2(160.0, 520.0)
		player.velocity = Vector2.ZERO

class Torch extends Node2D:
	var t := 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		var f := 0.82 + 0.18 * sin(t * 6.5) + 0.06 * sin(t * 15.0)
		draw_circle(Vector2.ZERO, 34.0 * f, Color(0.55, 0.24, 0.09, 0.07))
		draw_circle(Vector2.ZERO, 14.0 * f, Color(0.95, 0.48, 0.16, 0.22))
		draw_circle(Vector2(0.0, -4.0), 5.0 * f, Color(1.0, 0.88, 0.62, 0.9))

class TouchPad extends Control:
	func _draw() -> void:
		var s := size
		draw_circle(Vector2(s.x * 0.16, s.y * 0.86), 46.0, Color(1.0, 1.0, 1.0, 0.05))
		draw_circle(Vector2(s.x * 0.40, s.y * 0.86), 46.0, Color(1.0, 1.0, 1.0, 0.05))
		draw_circle(Vector2(s.x * 0.84, s.y * 0.86), 54.0, Color(1.0, 0.86, 0.62, 0.06))
