extends PointLight2D

## Memberikan efek denyut dan kedipan api/magis alami pada lentera
@export var energi_dasar: float = 0.9
@export var kecepatan_denyut: float = 3.5
@export var kekuatan_denyut: float = 0.12

var _waktu_acak: float = 0.0

func _ready() -> void:
	_waktu_acak = randf() * 100.0

func _process(delta: float) -> void:
	_waktu_acak += delta * kecepatan_denyut
	# Gelombang sinus halus ditambah getaran mikro acak
	var getaran = sin(_waktu_acak) * kekuatan_denyut + (sin(_waktu_acak * 2.7) * 0.03)
	energy = clamp(energi_dasar + getaran, 0.6, 1.3)
