class_name KarakterDasar
extends CharacterBody2D

## Base class untuk Karakter (Pemain dan Monster)
## Menyediakan:
## - Squash & Stretch dinamis saat kena benturan
## - Screen shake pemicu
## - Efek darah, hit sparks, noda tanah, dan SFX
## - Bilah darah dengan posisi akurat di atas kepala (tidak menutupi tubuh)

signal hp_berubah(hp_baru: int, hp_maks: int)
signal mati

@export var nama_karakter: String = "Karakter"
@export var hp_maksimal: int = 100
@export var kecepatan_maksimal: float = 90.0
@export var akselerasi: float = 700.0
@export var friksi: float = 800.0

var hp: int:
	set(v):
		hp = clampi(v, 0, hp_maksimal)
		hp_berubah.emit(hp, hp_maksimal)
		if bilah_darah:
			bilah_darah.update_hp(hp, hp_maksimal)
		if hp <= 0:
			_pada_mati()

var arah_hadap: Vector2 = Vector2.DOWN
var is_mati: bool = false
var velocity_knockback: Vector2 = Vector2.ZERO

@onready var visual_node: Node2D = get_node_or_null("Visual")
@onready var anim_sprite: AnimatedSprite2D = get_node_or_null("Visual/AnimatedSprite2D")
@onready var bayangan: Sprite2D = get_node_or_null("Visual/Shadow")

var bilah_darah: BilahDarah = null
var skala_visual_dasar: Vector2 = Vector2.ONE
var pos_visual_dasar: Vector2 = Vector2.ZERO


func _ready() -> void:
	if visual_node:
		skala_visual_dasar = visual_node.scale
		pos_visual_dasar = visual_node.position
	_buat_bilah_darah()
	hp = hp_maksimal


func _buat_bilah_darah() -> void:
	bilah_darah = BilahDarah.new()
	# Ditaruh cukup tinggi agar berada tepat di atas kepala tanpa menutupi rambut/wajah
	if self is Pemain:
		bilah_darah.offset_y = -58.0
		bilah_darah.warna_darah = Color(0.2, 0.85, 0.3, 1.0)
	else:
		bilah_darah.offset_y = -52.0
		bilah_darah.warna_darah = Color(0.9, 0.15, 0.15, 1.0)
	add_child(bilah_darah)


func _physics_process(delta: float) -> void:
	if is_mati:
		return
	
	if velocity_knockback.length() > 0.1:
		velocity_knockback = velocity_knockback.move_toward(Vector2.ZERO, friksi * 1.5 * delta)
	else:
		velocity_knockback = Vector2.ZERO


func terapkan_gerak_smooth(input_arah: Vector2, delta: float, speed_override: float = -1.0) -> void:
	var speed = kecepatan_maksimal if speed_override < 0.0 else speed_override
	
	if input_arah != Vector2.ZERO:
		arah_hadap = input_arah.normalized()
		velocity = velocity.move_toward(input_arah.normalized() * speed, akselerasi * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friksi * delta)
	
	velocity += velocity_knockback
	move_and_slide()
	
	if velocity_knockback != Vector2.ZERO:
		velocity -= velocity_knockback


func terima_serangan(damage: int, arah_pukul: Vector2, kekuatan_knockback: float = 120.0) -> void:
	if is_mati:
		return
	
	hp -= damage
	velocity_knockback = arah_pukul.normalized() * kekuatan_knockback
	
	ManajerAudio.mainkan_hit(self)
	
	var parent_dunia = get_parent()
	if parent_dunia:
		var pos_kena = global_position + Vector2(0, -12.0)
		EfekPartikelHit.buat_percikan_hit(parent_dunia, pos_kena, arah_pukul)
		EfekPartikelHit.buat_percikan_darah(parent_dunia, pos_kena, arah_pukul)
		AngkaDamage.munculkan(parent_dunia, global_position + Vector2(0, -28.0), damage)
	
	var cam = get_tree().get_first_node_in_group("kamera_utama")
	if cam and cam.has_method("shake"):
		cam.shake(0.35)
	
	_efek_squash_and_stretch()
	_efek_kena_pukul()


func _efek_squash_and_stretch() -> void:
	if not visual_node:
		return
	
	var tween = create_tween()
	tween.tween_property(visual_node, "scale", Vector2(skala_visual_dasar.x * 1.25, skala_visual_dasar.y * 0.75), 0.05).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(visual_node, "scale", Vector2(skala_visual_dasar.x * 0.9, skala_visual_dasar.y * 1.1), 0.08)
	tween.tween_property(visual_node, "scale", skala_visual_dasar, 0.08)


func _efek_kena_pukul() -> void:
	var target = anim_sprite if anim_sprite else visual_node
	if target:
		var tween = create_tween()
		tween.tween_property(target, "modulate", Color(3.5, 0.3, 0.3, 1.0), 0.05)
		tween.tween_property(target, "modulate", Color.WHITE, 0.12)


func _pada_mati() -> void:
	is_mati = true
	if bilah_darah:
		bilah_darah.visible = false
	mati.emit()
