class_name KupuKupu
extends Node2D

## Kupu-kupu hutan yang melayang santai meliuk-liuk di atas vegetasi bunga liar

@export var radius_terbang: Vector2 = Vector2(25.0, 16.0)
@export var kecepatan_liuk: float = 1.4

var _posisi_asal: Vector2 = Vector2.ZERO
var _waktu: float = 0.0
var _anim_sprite: AnimatedSprite2D

func _ready() -> void:
	_posisi_asal = position
	_waktu = randf() * 10.0
	_anim_sprite = get_node_or_null("AnimatedSprite2D")
	if _anim_sprite:
		_anim_sprite.play("terbang")

func _process(delta: float) -> void:
	_waktu += delta * kecepatan_liuk
	
	# Pola gerak meliuk angka 8 (Lissajous curve) yang organik
	var ox = sin(_waktu) * radius_terbang.x
	var oy = sin(_waktu * 2.0) * radius_terbang.y
	position = _posisi_asal + Vector2(ox, oy)
	
	if _anim_sprite:
		# Hadap sesuai arah belok
		_anim_sprite.flip_h = (cos(_waktu) < 0)
