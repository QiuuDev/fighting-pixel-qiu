class_name PartikelAmbien
extends CPUParticles2D

## Partikel daun gugur & spora rumput melayang pelan mengikuti angin di open world.

func _ready() -> void:
	z_index = 10 # Mengambang di atas rumput dan karakter
	emitting = true
	amount = 28
	lifetime = 4.5
	preprocess = 2.0
	speed_scale = 0.8
	explosiveness = 0.0
	randomness = 0.4
	
	emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	emission_rect_extents = Vector2(400, 260)
	
	# Gerak tertiup angin sepoi-sepoi ke arah kanan-bawah
	direction = Vector2(1.0, 0.4).normalized()
	spread = 25.0
	gravity = Vector2(10.0, 18.0)
	initial_velocity_min = 22.0
	initial_velocity_max = 45.0
	
	# Rotasi daun melayang
	angular_velocity_min = -60.0
	angular_velocity_max = 60.0
	
	# Skala dan transparansi
	scale_amount_min = 1.2
	scale_amount_max = 2.4
	
	# Warna gradasi daun hijau zaitun & kelopak bunga emas
	color = Color(0.85, 0.95, 0.65, 0.65)


func _process(_delta: float) -> void:
	var cam = get_viewport().get_camera_2d()
	if cam:
		global_position = cam.global_position
