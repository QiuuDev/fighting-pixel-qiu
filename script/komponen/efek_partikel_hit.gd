class_name EfekPartikelHit
extends CPUParticles2D

## Partikel percikan pukulan (Hit Sparks), darah (Blood), noda tanah (Blood Decal), debu tanah (Dust), dan efek Parry/Skill.


static func buat_percikan_hit(parent: Node, pos_global: Vector2, arah_pukul: Vector2) -> void:
	if not parent:
		return
	var p = CPUParticles2D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 16
	p.lifetime = 0.28
	p.global_position = pos_global
	
	p.gravity = Vector2.ZERO
	p.direction = arah_pukul.normalized()
	p.spread = 55.0
	p.initial_velocity_min = 70.0
	p.initial_velocity_max = 160.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	
	var grad = Gradient.new()
	grad.set_color(0, Color(3.0, 3.0, 3.5, 1.0)) # Kilau putih benderang
	grad.add_point(0.35, Color(0.2, 0.9, 2.8, 1.0)) # Cyan katana
	grad.set_color(1, Color(0.0, 0.2, 1.0, 0.0))
	p.color_ramp = grad
	
	parent.add_child(p)
	p.emitting = true
	
	var timer = p.get_tree().create_timer(p.lifetime + 0.1)
	timer.timeout.connect(p.queue_free)


static func buat_percikan_darah(parent: Node, pos_global: Vector2, arah_pukul: Vector2) -> void:
	if not parent:
		return
	var p = CPUParticles2D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.95
	p.amount = 22
	p.lifetime = 0.45
	p.global_position = pos_global
	
	p.gravity = Vector2(0, 220.0)
	p.direction = arah_pukul.normalized() + Vector2(0, -0.45)
	p.spread = 45.0
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 140.0
	p.scale_amount_min = 1.8
	p.scale_amount_max = 3.8
	
	var grad = Gradient.new()
	grad.set_color(0, Color(0.9, 0.05, 0.08, 1.0))
	grad.add_point(0.5, Color(0.6, 0.02, 0.04, 0.85))
	grad.set_color(1, Color(0.3, 0.0, 0.02, 0.0))
	p.color_ramp = grad
	
	parent.add_child(p)
	p.emitting = true
	
	# Tinggalkan noda darah permanen di tanah
	var timer_decal = p.get_tree().create_timer(0.12)
	timer_decal.timeout.connect(func():
		buat_noda_darah_tanah(parent, pos_global + arah_pukul.normalized() * randf_range(12, 28) + Vector2(0, randf_range(-4, 6)))
	)
	
	var timer = p.get_tree().create_timer(p.lifetime + 0.1)
	timer.timeout.connect(p.queue_free)


static func buat_noda_darah_tanah(parent: Node, pos_tanah: Vector2) -> void:
	if not parent:
		return
	var decal = Node2D.new()
	decal.global_position = pos_tanah
	decal.z_index = -1
	
	var r_radius = randf_range(3.0, 6.0)
	var warna_noda = Color(0.45, 0.03, 0.05, 0.75)
	
	decal.draw.connect(func():
		decal.draw_circle(Vector2.ZERO, r_radius, warna_noda)
		decal.draw_circle(Vector2(randf_range(-3, 3), randf_range(-2, 2)), r_radius * 0.5, warna_noda)
	)
	parent.add_child(decal)
	decal.queue_redraw()
	
	var tween = decal.create_tween()
	tween.tween_interval(3.0)
	tween.tween_property(decal, "modulate:a", 0.0, 1.5)
	tween.tween_callback(decal.queue_free)


static func buat_debu_kaki(parent: Node, pos_kaki: Vector2, arah_gerak: Vector2) -> void:
	if not parent:
		return
	var p = CPUParticles2D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 6
	p.lifetime = 0.32
	p.global_position = pos_kaki
	p.z_index = -1
	
	p.gravity = Vector2(0, -10.0)
	p.direction = -arah_gerak.normalized() + Vector2(0, -0.2)
	p.spread = 35.0
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 45.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 3.5
	
	var grad = Gradient.new()
	grad.set_color(0, Color(0.85, 0.82, 0.75, 0.6))
	grad.set_color(1, Color(0.85, 0.82, 0.75, 0.0))
	p.color_ramp = grad
	
	parent.add_child(p)
	p.emitting = true
	
	var timer = p.get_tree().create_timer(p.lifetime + 0.1)
	timer.timeout.connect(p.queue_free)


static func buat_clash_parry(parent: Node, pos_global: Vector2) -> void:
	if not parent:
		return
	var p = CPUParticles2D.new()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 28
	p.lifetime = 0.35
	p.global_position = pos_global
	p.gravity = Vector2.ZERO
	p.spread = 180.0
	p.initial_velocity_min = 90.0
	p.initial_velocity_max = 220.0
	p.scale_amount_min = 2.5
	p.scale_amount_max = 5.0
	
	var grad = Gradient.new()
	grad.set_color(0, Color(4.0, 4.0, 4.0, 1.0))
	grad.add_point(0.25, Color(1.8, 1.4, 0.2, 1.0))
	grad.add_point(0.65, Color(0.2, 1.2, 2.5, 0.8))
	grad.set_color(1, Color(0.0, 0.2, 1.0, 0.0))
	p.color_ramp = grad
	parent.add_child(p)
	p.emitting = true
	
	var ring = Node2D.new()
	ring.global_position = pos_global
	ring.z_index = 5
	ring.scale = Vector2(0.15, 0.15)
	ring.draw.connect(func():
		ring.draw_arc(Vector2.ZERO, 46.0, 0, TAU, 32, Color(2.5, 2.5, 3.0, 0.9), 3.0)
	)
	parent.add_child(ring)
	
	var tween = ring.create_tween()
	tween.tween_property(ring, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.22)
	tween.tween_callback(ring.queue_free)
	
	var t = p.get_tree().create_timer(0.4)
	t.timeout.connect(p.queue_free)


static func buat_slash_spatial_burst(parent: Node, pos_global: Vector2) -> void:
	if not parent:
		return
	var vfx = Node2D.new()
	vfx.global_position = pos_global
	vfx.z_index = 6
	
	var p1 = Vector2(-28, -24)
	var p2 = Vector2(28, 24)
	var p3 = Vector2(24, -20)
	var p4 = Vector2(-24, 20)
	var p5 = Vector2(-30, 2)
	var p6 = Vector2(30, -2)
	
	vfx.draw.connect(func():
		vfx.draw_line(p1, p2, Color(3.5, 3.5, 4.0, 1.0), 3.0)
		vfx.draw_line(p3, p4, Color(0.3, 1.8, 3.0, 0.9), 2.5)
		vfx.draw_line(p5, p6, Color(3.5, 3.5, 4.0, 0.8), 2.0)
	)
	parent.add_child(vfx)
	vfx.queue_redraw()
	
	var tween = vfx.create_tween()
	tween.tween_interval(0.08)
	tween.tween_property(vfx, "scale", Vector2(1.3, 1.3), 0.12)
	tween.parallel().tween_property(vfx, "modulate:a", 0.0, 0.15)
	tween.tween_callback(vfx.queue_free)


static func buat_whirlwind_vfx(parent: Node, pos_global: Vector2, radius: float = 52.0) -> void:
	if not parent:
		return
	var ring = Node2D.new()
	ring.global_position = pos_global
	ring.z_index = 4
	ring.scale = Vector2(0.2, 0.2)
	
	ring.draw.connect(func():
		ring.draw_arc(Vector2.ZERO, radius, 0.0, 2.5, 24, Color(2.5, 3.0, 3.5, 0.95), 3.5)
		ring.draw_arc(Vector2.ZERO, radius * 0.85, PI, PI + 2.5, 24, Color(0.4, 1.8, 3.0, 0.85), 3.0)
	)
	parent.add_child(ring)
	
	var tween = ring.create_tween()
	tween.tween_property(ring, "scale", Vector2.ONE, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(ring, "rotation", TAU, 0.28)
	tween.parallel().tween_property(ring, "modulate:a", 0.0, 0.28)
	tween.tween_callback(ring.queue_free)
