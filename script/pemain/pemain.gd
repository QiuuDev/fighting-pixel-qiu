class_name Pemain
extends KarakterDasar

## Pemain dengan Mekanik Pertarungan Tingkat Tinggi:
## - 4-Directional Fluid Dodge Roll
## - Menangkis & Menepis (Parry / Deflect) dengan Celah Serangan Balik (Riposte)
## - Skill 1: Tebasan Kilat (Iai Flash Slash - Q)
## - Skill 2: Tornado Sabit Angin (Whirlwind Cleave - E)
## - Dynamic Locomotion (Stride Bobbing, Lean, Camera Look-Ahead)

enum State { NORMAL, SERANG, DODGE, TANGKIS, SKILL_DASH, SKILL_WHIRLWIND, MATI }
var state: State = State.NORMAL

# Konfigurasi Dodge / Roll
@export var kecepatan_dodge: float = 180.0
@export var durasi_dodge: float = 0.38
var waktu_dodge: float = 0.0
var arah_dodge: Vector2 = Vector2.DOWN
var timer_ghost_trail: float = 0.0

# Konfigurasi Serangan Katana
@export var damage_serang: int = 35
@export var durasi_serang: float = 0.34
@export var kecepatan_serang_bergerak: float = 65.0
var waktu_serang: float = 0.0
var sudah_kena_hit: bool = false
var step_dust_timer: float = 0.0

# Sistem Menangkis (Parry / Deflect)
@export var durasi_tangkis: float = 0.42
var waktu_tangkis: float = 0.0
var cd_tangkis: float = 0.0
var is_counter_ready: bool = false
var timer_counter_ready: float = 0.0

# Sistem Skill
var cd_skill_1: float = 0.0
var cd_skill_2: float = 0.0
var timer_skill_durasi: float = 0.0
var arah_skill_dash: Vector2 = Vector2.ZERO

# Dinamika Locomotion
var waktu_bobbing: float = 0.0
var skala_bayangan_dasar: Vector2 = Vector2.ONE
var _timer_langkah: float = 0.0

@onready var area_serang: Area2D = $AreaSerang
@onready var camera_2d: Camera2D = $Camera2D


func _ready() -> void:
	super._ready()
	kecepatan_maksimal = 95.0
	area_serang.monitoring = false
	if bayangan:
		skala_bayangan_dasar = bayangan.scale
	if anim_sprite:
		anim_sprite.play("idle")
	
	# Hubungkan HUD Skill UI
	var ui = UISkill.new()
	ui.hubungkan_pemain(self)
	add_child(ui)


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	
	# Update timer cooldown
	if cd_skill_1 > 0.0:
		cd_skill_1 -= delta
	if cd_skill_2 > 0.0:
		cd_skill_2 -= delta
	if cd_tangkis > 0.0:
		cd_tangkis -= delta
	if is_counter_ready:
		timer_counter_ready -= delta
		if timer_counter_ready <= 0.0:
			is_counter_ready = false
	
	match state:
		State.NORMAL:
			_update_normal(delta)
		State.SERANG:
			_update_serang(delta)
		State.DODGE:
			_update_dodge(delta)
		State.TANGKIS:
			_update_tangkis(delta)
		State.SKILL_DASH:
			_update_skill_dash(delta)
		State.SKILL_WHIRLWIND:
			_update_skill_whirlwind(delta)
		State.MATI:
			_update_mati(delta)
	
	_terapkan_dynamic_locomotion(delta)
	_update_visual(delta)


func _update_normal(delta: float) -> void:
	var input_vector := Input.get_vector("gerak_kiri", "gerak_kanan", "gerak_atas", "gerak_bawah")
	terapkan_gerak_smooth(input_vector, delta)
	
	# Efek debu tanah saat lari
	if velocity.length() > 50.0:
		step_dust_timer -= delta
		if step_dust_timer <= 0.0:
			step_dust_timer = 0.22
			var parent = get_parent()
			if parent:
				EfekPartikelHit.buat_debu_kaki(parent, global_position, velocity)
	
	# Input Menangkis (Right Click / F)
	if Input.is_action_just_pressed("tangkis") and cd_tangkis <= 0.0:
		if input_vector != Vector2.ZERO:
			arah_hadap = input_vector.normalized()
		_mulai_tangkis()
		return
	
	# Input Skill 1: Tebasan Kilat (Q)
	if Input.is_action_just_pressed("skill_1") and cd_skill_1 <= 0.0:
		_mulai_skill_dash(input_vector)
		return
	
	# Input Skill 2: Tornado Sabit Angin (E)
	if Input.is_action_just_pressed("skill_2") and cd_skill_2 <= 0.0:
		_mulai_skill_whirlwind()
		return
	
	if Input.is_action_just_pressed("dodge"):
		_mulai_dodge(input_vector)
		return
	
	if Input.is_action_just_pressed("serang"):
		_mulai_serang(input_vector)
		return


# ==================== SISTEM MENANGKIS (PARRY / DEFLECT) ====================

func is_menangkis() -> bool:
	return state == State.TANGKIS and waktu_tangkis > 0.05


func _mulai_tangkis() -> void:
	state = State.TANGKIS
	waktu_tangkis = durasi_tangkis
	cd_tangkis = 0.45 # Jeda antar parry
	velocity = velocity * 0.2
	
	# Visual tangkisan 4-arah: pose siaga dengan animasi tangkis yang smooth
	if anim_sprite:
		if abs(arah_hadap.y) > abs(arah_hadap.x):
			if arah_hadap.y > 0:
				anim_sprite.play("tangkis_bawah")
			else:
				anim_sprite.play("tangkis_atas")
			anim_sprite.flip_h = false
		else:
			anim_sprite.play("tangkis")
			anim_sprite.flip_h = (arah_hadap.x < 0)
		anim_sprite.frame = 0
		anim_sprite.modulate = Color(1.3, 1.8, 2.5, 1.0)
	
	var tween = create_tween()
	tween.tween_property(visual_node, "position:y", pos_visual_dasar.y + 1.5, 0.08)
	tween.tween_property(visual_node, "position:y", pos_visual_dasar.y, 0.16)


func _update_tangkis(delta: float) -> void:
	waktu_tangkis -= delta
	velocity = velocity.move_toward(Vector2.ZERO, friksi * 1.5 * delta)
	move_and_slide()
	
	if waktu_tangkis <= 0.0:
		state = State.NORMAL
		if anim_sprite:
			anim_sprite.modulate = Color.WHITE


## Dipanggil saat serigala menyerang tepat di dalam window parry pemain
func sukses_parry(monster: Node) -> void:
	# 1. Slow-Motion Matrix Time Dilation
	Engine.time_scale = 0.12
	var timer = get_tree().create_timer(0.14, true, false, true)
	timer.timeout.connect(func(): Engine.time_scale = 1.0)
	
	# 2. SFX Benturan Pedang Logam Menyala
	ManajerAudio.mainkan_parry(self)
	
	# 3. Efek Percikan Bunga Api & Shockwave Melingkar
	var pos_benturan = (global_position + (monster as Node2D).global_position) * 0.5
	var parent = get_parent()
	if parent:
		EfekPartikelHit.buat_clash_parry(parent, pos_benturan)
	
	# 4. Kamera Guncang Kuat
	if camera_2d and camera_2d.has_method("shake"):
		camera_2d.shake(0.55)
	
	# 5. Celah Serangan Balik (Riposte Ready)
	is_counter_ready = true
	timer_counter_ready = 1.2
	state = State.NORMAL
	if anim_sprite:
		anim_sprite.modulate = Color(2.5, 2.5, 3.5, 1.0) # Menyala siap serang balik


# ==================== SKILL 1: TEBASAN KILAT (IAI FLASH SLASH - Q) ====================

func _mulai_skill_dash(input_vector: Vector2) -> void:
	state = State.SKILL_DASH
	cd_skill_1 = 4.0
	timer_skill_durasi = 0.50
	
	if input_vector != Vector2.ZERO:
		arah_hadap = input_vector.normalized()
	arah_skill_dash = arah_hadap
	
	ManajerAudio.mainkan_skill_dash(self)
	
	if anim_sprite:
		if abs(arah_hadap.y) > abs(arah_hadap.x):
			if arah_hadap.y > 0:
				anim_sprite.play("skill_kilat_bawah")
			else:
				anim_sprite.play("skill_kilat_atas")
			anim_sprite.flip_h = false
		else:
			anim_sprite.play("skill_kilat")
			anim_sprite.flip_h = (arah_hadap.x < 0)
		anim_sprite.frame = 0
	
	# Jeda sepersekian detik untuk pose ancang-ancang cabut katana (Frames 0-1)
	velocity = velocity * 0.15


func _update_skill_dash(delta: float) -> void:
	timer_skill_durasi -= delta
	
	# Fase 1: Ancang-ancang cabut katana (0.50 -> 0.38)
	if timer_skill_durasi > 0.38:
		velocity = velocity.move_toward(Vector2.ZERO, friksi * 2.0 * delta)
	# Fase 2: Ledakan tebasan meluncur menembus musuh (0.38 -> 0.20)
	elif timer_skill_durasi > 0.20:
		velocity = arah_skill_dash * 460.0
		# Tinggalkan jejak afterimage kilat
		var parent = get_parent()
		if parent and randf() < 0.6:
			GhostTrail.buat_ghost(parent, anim_sprite, global_position, Color(0.2, 1.2, 3.0, 0.7))
		_cek_tebasan_jalur_dash()
	# Fase 3: Slide mendarat & sarungkan katana dengan kilau emas (0.20 -> 0.0)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friksi * 3.0 * delta)
	
	move_and_slide()
	
	if timer_skill_durasi <= 0.0:
		state = State.NORMAL


func _cek_tebasan_jalur_dash() -> void:
	var enemies = get_tree().get_nodes_in_group("musuh")
	var parent = get_parent()
	for enemy in enemies:
		if enemy is KarakterDasar and not enemy.is_mati:
			if global_position.distance_to(enemy.global_position) < 38.0:
				# Berikan damage tebasan kilat
				enemy.terima_serangan(45, arah_skill_dash, 180.0)
				if parent:
					EfekPartikelHit.buat_slash_spatial_burst(parent, enemy.global_position + Vector2(0, -10))
				_hitstop(0.06)


# ==================== SKILL 2: TORNADO SABIT ANGIN (E) ====================

func _mulai_skill_whirlwind() -> void:
	state = State.SKILL_WHIRLWIND
	cd_skill_2 = 5.0
	timer_skill_durasi = 0.50
	
	ManajerAudio.mainkan_skill_whirlwind(self)
	
	if anim_sprite:
		anim_sprite.play("skill_whirlwind")
		anim_sprite.flip_h = (arah_hadap.x < 0)
	
	var parent = get_parent()
	if parent:
		EfekPartikelHit.buat_whirlwind_vfx(parent, global_position, 64.0)
	
	# Sedikit dorongan dinamis saat tebasan memutar
	velocity = arah_hadap * 60.0
	_eksekusi_whirlwind_damage()


func _update_skill_whirlwind(delta: float) -> void:
	timer_skill_durasi -= delta
	velocity = velocity.move_toward(Vector2.ZERO, friksi * 1.5 * delta)
	move_and_slide()
	
	# Pulsa damage kedua di puncak putaran cyclone (frame 4)
	if timer_skill_durasi > 0.20 and timer_skill_durasi < 0.26:
		_eksekusi_whirlwind_damage()
	
	if timer_skill_durasi <= 0.0:
		state = State.NORMAL


func _eksekusi_whirlwind_damage() -> void:
	var enemies = get_tree().get_nodes_in_group("musuh")
	for enemy in enemies:
		if enemy is KarakterDasar and not enemy.is_mati:
			var selisih = enemy.global_position - global_position
			if selisih.length() <= 56.0:
				var arah_lempar = selisih.normalized() if selisih != Vector2.ZERO else arah_hadap
				enemy.terima_serangan(30, arah_lempar, 220.0) # Knockback kuat mendorong musuh


# ==================== SERANGAN KATANA DASAR & COUNTER RIPOSTE ====================

func _mulai_serang(input_vector: Vector2) -> void:
	state = State.SERANG
	waktu_serang = durasi_serang
	sudah_kena_hit = false
	
	if input_vector != Vector2.ZERO:
		arah_hadap = input_vector.normalized()
	
	ManajerAudio.mainkan_tebasan(self)
	
	# Visual tebasan 4-arah: tebasan vertikal atas/bawah dan horizontal kiri/kanan
	if anim_sprite:
		if abs(arah_hadap.y) > abs(arah_hadap.x):
			if arah_hadap.y > 0:
				anim_sprite.play("serang_bawah")
			else:
				anim_sprite.play("serang_atas")
			anim_sprite.flip_h = false
		else:
			anim_sprite.play("serang")
			anim_sprite.flip_h = (arah_hadap.x < 0)
		anim_sprite.frame = 0
	
	var parent = get_parent()
	if parent:
		var warna_ghost = Color(4.0, 2.0, 0.4, 0.6) if is_counter_ready else Color(0.2, 0.8, 1.8, 0.5)
		GhostTrail.buat_ghost(parent, anim_sprite, global_position, warna_ghost)
	
	area_serang.position = arah_hadap * 18.0
	area_serang.monitoring = true
	_proses_hit_serangan()


func _update_serang(delta: float) -> void:
	waktu_serang -= delta
	
	var input_vector := Input.get_vector("gerak_kiri", "gerak_kanan", "gerak_atas", "gerak_bawah")
	if input_vector != Vector2.ZERO:
		arah_hadap = input_vector.normalized()
		terapkan_gerak_smooth(input_vector, delta, kecepatan_serang_bergerak)
		if anim_sprite:
			if anim_sprite.animation == "serang":
				anim_sprite.flip_h = (arah_hadap.x < 0)
			area_serang.position = arah_hadap * 18.0
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friksi * delta)
		move_and_slide()
	
	if Input.is_action_just_pressed("dodge"):
		area_serang.monitoring = false
		_mulai_dodge(input_vector)
		return
	
	if waktu_serang <= 0.10 and Input.is_action_just_pressed("serang"):
		_mulai_serang(input_vector)
		return
	
	if waktu_serang <= 0.0:
		area_serang.monitoring = false
		state = State.NORMAL


func _proses_hit_serangan() -> void:
	await get_tree().physics_frame
	if not area_serang.monitoring:
		return
	
	for body in area_serang.get_overlapping_bodies():
		if body is KarakterDasar and body != self and not body.is_mati:
			var dmg = damage_serang
			# Jika sedang dalam counter ready, berikan ekstra damage Riposte
			if is_counter_ready:
				dmg = int(damage_serang * 1.8)
				is_counter_ready = false
			
			body.terima_serangan(dmg, arah_hadap, 160.0)
			sudah_kena_hit = true
			_hitstop(0.045)


# ==================== DODGE 4-ARAH DENGAN FRAME STANDAR ====================

func _mulai_dodge(input_vector: Vector2) -> void:
	state = State.DODGE
	waktu_dodge = durasi_dodge
	timer_ghost_trail = 0.0
	arah_dodge = input_vector.normalized() if input_vector != Vector2.ZERO else arah_hadap
	arah_hadap = arah_dodge
	
	ManajerAudio.mainkan_dodge(self)
	
	var parent = get_parent()
	if parent:
		EfekPartikelHit.buat_debu_kaki(parent, global_position, arah_dodge)
	
	if anim_sprite:
		if abs(arah_dodge.y) > abs(arah_dodge.x):
			if arah_dodge.y > 0:
				anim_sprite.play("dodge_bawah")
			else:
				anim_sprite.play("dodge_atas")
			anim_sprite.flip_h = false
		else:
			anim_sprite.play("dodge")
			anim_sprite.flip_h = (arah_dodge.x < 0)
		anim_sprite.frame = 0
		anim_sprite.modulate.a = 0.75


func _update_dodge(delta: float) -> void:
	waktu_dodge -= delta
	velocity = arah_dodge * kecepatan_dodge
	move_and_slide()
	
	timer_ghost_trail -= delta
	if timer_ghost_trail <= 0.0:
		timer_ghost_trail = 0.07
		var parent = get_parent()
		if parent:
			GhostTrail.buat_ghost(parent, anim_sprite, global_position, Color(0.3, 0.4, 0.7, 0.45))
	
	if waktu_dodge <= 0.0:
		state = State.NORMAL
		if anim_sprite:
			anim_sprite.modulate.a = 1.0


func _terapkan_dynamic_locomotion(delta: float) -> void:
	if not visual_node or is_mati:
		return
	
	var speed = velocity.length()
	
	# 1. Stride Bobbing (Naik-turun berirama langkah kaki)
	if state == State.NORMAL and speed > 15.0:
		waktu_bobbing += delta * (speed * 0.16)
		var bob_offset = sin(waktu_bobbing) * 2.2
		visual_node.position.y = pos_visual_dasar.y + bob_offset
		if bayangan:
			var faktor_shadow = 1.0 + (bob_offset * 0.05)
			bayangan.scale = skala_bayangan_dasar * faktor_shadow
	elif state == State.NORMAL:
		waktu_bobbing += delta * 2.5
		visual_node.position.y = pos_visual_dasar.y + (sin(waktu_bobbing) * 0.7)
		if bayangan:
			bayangan.scale = skala_bayangan_dasar
	else:
		visual_node.position = visual_node.position.lerp(pos_visual_dasar, 10.0 * delta)
	
	# 2. Dynamic Lean
	var target_rotasi = 0.0
	if state == State.NORMAL and speed > 10.0:
		target_rotasi = clampf(velocity.x * 0.0012, -0.12, 0.12)
	elif state == State.DODGE or state == State.SKILL_WHIRLWIND:
		target_rotasi = 0.0
	
	if state != State.SKILL_WHIRLWIND:
		visual_node.rotation = lerpf(visual_node.rotation, target_rotasi, 12.0 * delta)
	
	# 3. Camera Look-Ahead
	if camera_2d and camera_2d.has_method("perbarui_look_ahead"):
		camera_2d.perbarui_look_ahead(velocity, delta)


func _update_visual(_delta: float) -> void:
	if not anim_sprite or state == State.MATI:
		return
	
	if state == State.NORMAL:
		if velocity.length() > 5.0:
			var rasio_kecepatan = clampf(velocity.length() / 85.0, 0.75, 1.35)
			anim_sprite.speed_scale = rasio_kecepatan
			
			# Efek suara langkah kaki di rumput & kepulan debu tanah
			_timer_langkah -= _delta
			if _timer_langkah <= 0.0:
				_timer_langkah = 0.32 / rasio_kecepatan
				ManajerAudio.mainkan_langkah_rumput(self)
				var parent = get_parent()
				if parent:
					EfekPartikelHit.buat_debu_kaki(parent, global_position + Vector2(0, 2), velocity)
			
			if abs(arah_hadap.x) > abs(arah_hadap.y):
				anim_sprite.play("jalan_kanan")
				anim_sprite.flip_h = (arah_hadap.x < 0)
			else:
				if arah_hadap.y > 0:
					anim_sprite.play("jalan_bawah")
				else:
					anim_sprite.play("jalan_atas")
				anim_sprite.flip_h = false
		else:
			anim_sprite.speed_scale = 1.0
			anim_sprite.play("idle")
			anim_sprite.flip_h = false
	else:
		anim_sprite.speed_scale = 1.0


func _hitstop(durasi: float) -> void:
	var tree = get_tree()
	tree.paused = true
	await tree.create_timer(durasi, true, false, true).timeout
	tree.paused = false


func _update_mati(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, friksi * delta)
	move_and_slide()


func _pada_mati() -> void:
	super._pada_mati()
	state = State.MATI
	velocity = Vector2.ZERO
	if anim_sprite:
		anim_sprite.stop()
		anim_sprite.modulate = Color(0.4, 0.4, 0.4, 0.7)
