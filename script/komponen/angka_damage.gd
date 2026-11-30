class_name AngkaDamage
extends Node2D

## Indikator angka damage melompat bergaya pixel art RPG modern.

static func munculkan(parent: Node, posisi_global: Vector2, jumlah_damage: int, is_kritis: bool = false) -> void:
	if not parent:
		return
	var label = Label.new()
	label.text = str(jumlah_damage) if jumlah_damage > 0 else "MISS"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	# Pixel art styling
	label.add_theme_font_size_override("font_size", 14 if not is_kritis else 18)
	var warna = Color(1.0, 0.9, 0.2, 1.0) if not is_kritis else Color(1.0, 0.2, 0.2, 1.0)
	label.add_theme_color_override("font_color", warna)
	label.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.1, 0.95))
	label.add_theme_constant_override("outline_size", 3)
	
	var container = Node2D.new()
	container.top_level = true
	container.global_position = posisi_global + Vector2(randf_range(-6.0, 6.0), randf_range(-4.0, 4.0))
	container.scale = Vector2(0.5, 0.5)
	
	label.position = Vector2(-20, -10)
	label.size = Vector2(40, 20)
	container.add_child(label)
	parent.add_child(container)
	
	# Animasi melompat membal ke atas lalu memudar
	var target_y = container.global_position.y - 22.0
	var tween = container.create_tween().set_parallel(true)
	
	# Pop scale up lalu settle
	tween.tween_property(container, "scale", Vector2(1.2, 1.2), 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(container, "scale", Vector2(1.0, 1.0), 0.1)
	
	# Gerak ke atas dan memudar
	tween.tween_property(container, "global_position:y", target_y, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(container, "modulate:a", 0.0, 0.25)
	
	tween.chain().tween_callback(container.queue_free)
