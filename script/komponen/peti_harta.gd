class_name PetiHarta
extends StaticBody2D

## Peti harta karun kuno yang dapat dibuka saat didekati / setelah mengalahkan monster

@export var tekstur_terbuka: Texture2D = preload("res://asset/dunia/props/peti_harta_terbuka.png")

var sudah_terbuka: bool = false
@onready var sprite: Sprite2D = $Sprite2D
@onready var light: PointLight2D = get_node_or_null("PointLight2D")
@onready var partikel: CPUParticles2D = get_node_or_null("CPUParticles2D")

func _ready() -> void:
	if light:
		light.enabled = false
	if partikel:
		partikel.emitting = false

func buka_peti() -> void:
	if sudah_terbuka:
		return
	sudah_terbuka = true
	
	if sprite and tekstur_terbuka:
		sprite.texture = tekstur_terbuka
	
	if light:
		light.enabled = true
		var tween = create_tween()
		tween.tween_property(light, "energy", 1.2, 0.4)
	
	if partikel:
		partikel.emitting = true
