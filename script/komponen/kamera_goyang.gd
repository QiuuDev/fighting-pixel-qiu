class_name KameraGoyang
extends Camera2D

## Kamera dinamis dengan:
## 1. Trauma Screen Shake (Hentakan saat hit)
## 2. Dynamic Look-Ahead (Kamera sedikit mengintip ke arah lari/gerak pemain)

var trauma: float = 0.0
@export var trauma_power: int = 2
@export var decay: float = 1.6
@export var max_offset: Vector2 = Vector2(8.0, 6.0)
@export var max_roll: float = 0.04

# Konfigurasi Look-Ahead
@export var look_ahead_jarak: float = 38.0
@export var look_ahead_speed: float = 3.5
var target_look_ahead: Vector2 = Vector2.ZERO
var current_look_ahead: Vector2 = Vector2.ZERO


func _ready() -> void:
	add_to_group("kamera_utama")


func shake(jumlah: float) -> void:
	trauma = clampf(trauma + jumlah, 0.0, 1.0)


func perbarui_look_ahead(arah_velocity: Vector2, delta: float) -> void:
	if arah_velocity.length() > 20.0:
		target_look_ahead = arah_velocity.normalized() * look_ahead_jarak
	else:
		target_look_ahead = Vector2.ZERO
	
	current_look_ahead = current_look_ahead.lerp(target_look_ahead, look_ahead_speed * delta)


func _process(delta: float) -> void:
	# 1. Update shake jika ada trauma
	var shake_offset = Vector2.ZERO
	if trauma > 0.0:
		trauma = maxf(trauma - decay * delta, 0.0)
		var jumlah = pow(trauma, trauma_power)
		rotation = max_roll * jumlah * randf_range(-1.0, 1.0)
		shake_offset.x = max_offset.x * jumlah * randf_range(-1.0, 1.0)
		shake_offset.y = max_offset.y * jumlah * randf_range(-1.0, 1.0)
	else:
		rotation = 0.0
	
	# 2. Gabungkan Look-Ahead offset dan Shake offset
	offset = current_look_ahead + shake_offset
