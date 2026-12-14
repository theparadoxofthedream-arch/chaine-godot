extends Control

var count := 0
var label: Label

func _ready() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#0f1317")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	label = Label.new()
	label.text = "Godot tourne."
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.add_theme_font_size_override("font_size", 48)
	add_child(label)

	var btn := Button.new()
	btn.text = "Cliquer"
	btn.add_theme_font_size_override("font_size", 28)
	btn.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	btn.custom_minimum_size = Vector2(240, 72)
	btn.pressed.connect(_on_pressed)
	add_child(btn)
	btn.position = Vector2(size.x * 0.5 - 120, size.y - 120) if size.x > 0 else Vector2(456, 500)

func _on_pressed() -> void:
	count += 1
	label.text = "Godot tourne.\nClics : %d" % count
