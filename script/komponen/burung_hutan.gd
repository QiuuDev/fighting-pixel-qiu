class_name BurungHutan
extends Node2D

## Satwa liar burung gereja hutan yang hinggap di tanah/pagar dan terbang kabur saat pemain mendekat

enum State { DIAM, TERBANG }
var state: State = State.DIAM

@export var jarak_waspada: float = 80.0
@export var arah_terbang_x: float = 40.0

var kecepatan_terbang: Vector2 = Vector2.ZERO
var _waktu_diam: float = 0.0
var _anim_sprite: AnimatedSprite2D

func _ready() -> void:
	_anim_sprite = get_node_or_null("AnimatedSprite2D")
	if _anim_sprite:
		_anim_sprite.play("diam")
	_waktu_diam = randf() * 2.0

func _process(delta: float) -> void:
	match state:
		State.DIAM:
			_update_diam(delta)
		State.TERBANG:
			_update_terbang(delta)

func _update_diam(delta: float) -> void:
	_waktu_diam += delta
	# Deteksi pemain di sekitar
	var pemain = get_tree().get_first_node_in_group("pemain")
	if pemain and is_instance_valid(pemain):
		var jarak = global_position.distance_to(pemain.global_position)
		if jarak < jarak_waspada:
			_terbang_kabur(pemain.global_position)

func _terbang_kabur(posisi_pemain: Vector2) -> void:
	state = State.TERBANG
	if _anim_sprite:
		_anim_sprite.play("terbang")
		# Balik hadap menjauhi pemain
		_anim_sprite.flip_h = (posisi_pemain.x > global_position.x)
	
	var arah_x = -1.0 if posisi_pemain.x > global_position.x else 1.0
	kecepatan_terbang = Vector2(arah_x * randf_range(35.0, 65.0), randf_range(-90.0, -120.0))
	
	# Tween menghilang ke langit
	var tween = create_tween()
	tween.tween_interval(1.8)
	tween.tween_property(self, "modulate:a", 0.0, 0.8)
	tween.tween_callback(queue_free)

func _update_terbang(delta: float) -> void:
	position += kecepatan_terbang * delta
	# Sedikit efek hambatan udara vertikal
	kecepatan_terbang.y = move_toward(kecepatan_terbang.y, -70.0, 20.0 * delta)
