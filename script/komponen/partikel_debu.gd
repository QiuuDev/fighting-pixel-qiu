class_name PartikelDebu
extends Node

## Manajer efek partikel debu langkah kaki & dodge

static func semburkan_debu(node_induk: Node2D, posisi_global: Vector2, arah_gerak: Vector2 = Vector2.ZERO) -> void:
	if not node_induk or not node_induk.is_inside_tree():
		return
	
	var partikel = CPUParticles2D.new()
	partikel.emitting = false
	partikel.one_shot = true
	partikel.amount = 4
	partikel.lifetime = 0.35
	partikel.explosiveness = 0.85
	partikel.global_position = posisi_global
	
	# Semburkan ke arah berlawanan dari lari
	var arah_sembur = -arah_gerak.normalized() if arah_gerak != Vector2.ZERO else Vector2(0, -1)
	partikel.direction = arah_sembur
	partikel.spread = 40.0
	partikel.gravity = Vector2(0, 10.0)
	partikel.initial_velocity_min = 12.0
	partikel.initial_velocity_max = 24.0
	partikel.scale_amount_min = 1.2
	partikel.scale_amount_max = 2.4
	
	# Warna debu tanah alami (transparan di akhir)
	partikel.color = Color(0.85, 0.82, 0.72, 0.65)
	
	# Pasang ke scene tree
	node_induk.get_tree().current_scene.add_child(partikel)
	partikel.emitting = true
	
	# Bersihkan otomatis setelah selesai
	var timer = node_induk.get_tree().create_timer(partikel.lifetime + 0.05)
	timer.timeout.connect(partikel.queue_free)
