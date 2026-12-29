class_name BinSlot
extends PanelContainer
## A destination the player taps: illustrated container, name and counter.

signal tapped(destination_id: String)

var id: String
var _sprite := Sprite2D.new()
var _art := Control.new()
var _count: Label
var _shown := 0
var _lock: TextureRect
var _total := 0

func setup(destination_id: String, total: int, count: int) -> void:
	id = destination_id
	_total = total
	var d: Dictionary = Game.catalog.destinations[id]
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := Kit.vbox(0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(v)
	_art.custom_minimum_size = Vector2(264, 262)
	_art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sprite.texture = load("res://assets/art/bins/%s.png" % d.sprite)
	_sprite.hframes = 4
	_sprite.scale = Vector2(3, 3)
	_sprite.position = Vector2(132, 262 - 147)
	_art.add_child(_sprite)
	v.add_child(_art)
	_lock = TextureRect.new()
	_lock.texture = Kit.tex("ic_lock")
	_lock.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_lock.size = Vector2(96, 96)
	_lock.position = Vector2(84, 118)
	_lock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lock.visible = false
	_art.add_child(_lock)
	var row := Kit.hbox(14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(Kit.label(Game.localized(d.name), 40))
	_count = Kit.label("", 40, Color("8d2f39"))
	row.add_child(_count)
	v.add_child(row)
	set_count(count)
	set_ready(false)

func set_count(n: int) -> void:
	_shown = n
	_count.text = "%d/%d" % [n, _total]
	_sprite.frame = 0 if _total == 0 else ceili(3.0 * n / _total)
	if n == _total:
		_count.add_theme_color_override("font_color", Color("2d5c35"))

func set_locked(locked: bool) -> void:
	_lock.visible = locked
	_sprite.modulate = Color(0.62, 0.58, 0.68) if locked else Color.WHITE

## Every destination lights up alike: which one is right is the puzzle.
func set_ready(ready_to_drop: bool) -> void:
	add_theme_stylebox_override("panel", Kit.box("slot_ready" if ready_to_drop else "slot", 15, 14))

func drop_point() -> Vector2:
	return _art.global_position + Vector2(132, 90)

func bounce() -> void:
	var t := create_tween()
	t.tween_property(_sprite, "scale", Vector2(3.3, 2.7), 0.07)
	t.tween_property(_sprite, "scale", Vector2(3, 3), 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func reject() -> void:
	var t := create_tween()
	for dx in [-14, 14, -9, 9, 0]:
		t.tween_property(_sprite, "position:x", 132.0 + dx, 0.05)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		tapped.emit(id)
