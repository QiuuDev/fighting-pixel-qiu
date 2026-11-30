extends Camera2D
## Kamera sederhana untuk menjelajahi dunia.
## Gerak: tombol panah / WASD. Zoom: scroll mouse.

@export var kecepatan: float = 400.0
@export var zoom_min: float = 0.6
@export var zoom_max: float = 3.0
@export var langkah_zoom: float = 0.1


func _process(delta: float) -> void:
	var arah := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if arah == Vector2.ZERO:
		arah = Vector2(
			int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A)),
			int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
		).normalized()
	position += arah * kecepatan * delta / zoom.x
	_jaga_dalam_batas()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		var z := zoom.x
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			z += langkah_zoom
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			z -= langkah_zoom
		z = clampf(z, zoom_min, zoom_max)
		zoom = Vector2(z, z)
		_jaga_dalam_batas()


func _jaga_dalam_batas() -> void:
	# Pastikan posisi kamera tidak keluar dari batas dunia (limit_*).
	var setengah_layar := get_viewport_rect().size / zoom / 2.0
	var min_pos := Vector2(limit_left, limit_top) + setengah_layar
	var max_pos := Vector2(limit_right, limit_bottom) - setengah_layar
	position.x = clampf(position.x, min_pos.x, maxf(min_pos.x, max_pos.x))
	position.y = clampf(position.y, min_pos.y, maxf(min_pos.y, max_pos.y))
