class_name MonsterSerigala
extends KarakterDasar

## Monster Serigala Iblis dengan AI taktis: Telegraphing, Stagger Celah Serangan Balik, & Hit-Stun.

enum AIState { IDLE, KEJAR, TELEGRAPH, SERANG, STAGGER, TERKENA, MATI }
var ai_state: AIState = AIState.IDLE

@export var jarak_deteksi: float = 160.0
@export var jarak_serang: float = 34.0
@export var damage_monster: int = 18
@export var jeda_serang_waktu: float = 1.3
@export var durasi_telegraph: float = 0.28

var target_pemain: KarakterDasar = null
var waktu_serang_berikutnya: float = 0.0
var timer_state: float = 0.0


func _ready() -> void:
	super._ready()
	hp_maksimal = 95
	hp = hp_maksimal
	kecepatan_maksimal = 78.0
	if anim_sprite:
		anim_sprite.play("idle")


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if is_mati:
		return
	
	waktu_serang_berikutnya -= delta
	_cari_target()
	
	match ai_state:
		AIState.IDLE:
			_update_idle(delta)
		AIState.KEJAR:
			_update_kejar(delta)
		AIState.TELEGRAPH:
			_update_telegraph(delta)
		AIState.SERANG:
			_update_serang(delta)
		AIState.STAGGER:
			_update_stagger(delta)
		AIState.TERKENA:
			_update_terkena(delta)
	
	_update_visual(delta)


func _cari_target() -> void:
	if not target_pemain:
		var players = get_tree().get_nodes_in_group("pemain")
		if players.size() > 0:
			target_pemain = players[0] as KarakterDasar


func _update_idle(delta: float) -> void:
	terapkan_gerak_smooth(Vector2.ZERO, delta)
	if target_pemain and not target_pemain.is_mati:
		var dist = global_position.distance_to(target_pemain.global_position)
		if dist <= jarak_deteksi:
			ai_state = AIState.KEJAR


func _update_kejar(delta: float) -> void:
	if not target_pemain or target_pemain.is_mati:
		ai_state = AIState.IDLE
		return
	
	var selisih = target_pemain.global_position - global_position
	var dist = selisih.length()
	
	if dist > jarak_deteksi * 1.6:
		ai_state = AIState.IDLE
		return
	
	if dist <= jarak_serang and waktu_serang_berikutnya <= 0.0:
		_mulai_telegraph(selisih.normalized())
		return
	
	var arah = selisih.normalized()
	arah_hadap = arah
	terapkan_gerak_smooth(arah, delta)


func _mulai_telegraph(arah_ke_target: Vector2) -> void:
	ai_state = AIState.TELEGRAPH
	timer_state = durasi_telegraph
	arah_hadap = arah_ke_target
	velocity = Vector2.ZERO
	
	if anim_sprite:
		anim_sprite.play("telegraph")
		anim_sprite.flip_h = (arah_hadap.x < 0)
	
	# Peringatan visual: kilatan merah mata sebelum menerjang
	var target = anim_sprite if anim_sprite else visual_node
	if target:
		var tween = create_tween()
		tween.tween_property(target, "modulate", Color(1.8, 0.4, 0.4, 1.0), 0.1)
		tween.tween_property(target, "modulate", Color.WHITE, 0.15)


func _update_telegraph(delta: float) -> void:
	terapkan_gerak_smooth(Vector2.ZERO, delta)
	timer_state -= delta
	if timer_state <= 0.0:
		_eksekusi_serang()


func _eksekusi_serang() -> void:
	ai_state = AIState.SERANG
	timer_state = 0.40
	waktu_serang_berikutnya = jeda_serang_waktu
	
	if target_pemain and not target_pemain.is_mati:
		arah_hadap = (target_pemain.global_position - global_position).normalized()
	
	velocity = arah_hadap * 85.0 # Menerjang cepat ke depan
	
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
	
	# Cek hitbox saat menerjang
	await get_tree().create_timer(0.18).timeout
	if ai_state == AIState.SERANG and target_pemain and not target_pemain.is_mati and not is_mati:
		var dist = global_position.distance_to(target_pemain.global_position)
		if dist <= jarak_serang + 20.0:
			# Cek apakah pemain sedang dalam momentum menangkis/menepis (Parry)
			if target_pemain.has_method("is_menangkis") and target_pemain.is_menangkis():
				target_pemain.sukses_parry(self)
				kena_parry(-arah_hadap)
				return
			target_pemain.terima_serangan(damage_monster, arah_hadap, 140.0)


func _update_serang(delta: float) -> void:
	timer_state -= delta
	velocity = velocity.move_toward(Vector2.ZERO, friksi * 0.8 * delta)
	move_and_slide()
	
	if timer_state <= 0.0:
		ai_state = AIState.KEJAR


## Terkena tepisan/tangkisan sempurna pemain (Celah Serangan Balik / Riposte Window)
func kena_parry(arah_terpental: Vector2) -> void:
	if is_mati:
		return
	ai_state = AIState.STAGGER
	timer_state = 1.25 # Durasi membuka celah serangan balik (1.25 detik)
	waktu_serang_berikutnya = 1.5
	velocity = arah_terpental.normalized() * 125.0
	
	if anim_sprite:
		if abs(arah_terpental.y) > abs(arah_terpental.x):
			if arah_terpental.y > 0:
				anim_sprite.play("terkena_bawah")
			else:
				anim_sprite.play("terkena_atas")
			anim_sprite.flip_h = false
		else:
			anim_sprite.play("terkena")
			anim_sprite.flip_h = (arah_hadap.x < 0)
		anim_sprite.modulate = Color(2.5, 2.0, 0.4, 1.0) # Efek pusing/dizzy kuning emas
	
	# Guncangan fisik tanda goyah (Stagger Shake)
	if visual_node:
		var tween = create_tween()
		tween.tween_property(visual_node, "position:x", 6.0, 0.06)
		tween.tween_property(visual_node, "position:x", -6.0, 0.06)
		tween.tween_property(visual_node, "position:x", 3.0, 0.06)
		tween.tween_property(visual_node, "position:x", 0.0, 0.06)


func _update_stagger(delta: float) -> void:
	timer_state -= delta
	velocity = velocity.move_toward(Vector2.ZERO, friksi * 1.8 * delta)
	move_and_slide()
	
	if timer_state <= 0.0:
		if anim_sprite:
			anim_sprite.modulate = Color.WHITE
			anim_sprite.play("pulih")
		ai_state = AIState.KEJAR


func terima_serangan(damage: int, arah_pukul: Vector2, kekuatan_knockback: float = 120.0) -> void:
	# Jika diserang saat dalam celah STAGGER, dapatkan Critical Damage (Riposte)
	var damage_final = damage
	var kb_final = kekuatan_knockback
	var is_riposte = false
	
	if ai_state == AIState.STAGGER:
		is_riposte = true
		damage_final = int(damage * 2.2) # Damage berlipat ganda
		kb_final = kekuatan_knockback * 1.6
	
	super.terima_serangan(damage_final, arah_pukul, kb_final)
	if is_mati:
		return
	
	if is_riposte:
		# Shake kamera ekstra untuk serangan riposte
		var cam = get_tree().get_first_node_in_group("kamera_utama")
		if cam and cam.has_method("shake"):
			cam.shake(0.55)
	
	# Interupsi aksi: Masuk ke Hit-Stun Flinch
	ai_state = AIState.TERKENA
	timer_state = 0.22
	waktu_serang_berikutnya = max(waktu_serang_berikutnya, 0.5)
	
	if anim_sprite:
		if abs(arah_pukul.y) > abs(arah_pukul.x):
			if arah_pukul.y < 0:
				anim_sprite.play("terkena_bawah")
			else:
				anim_sprite.play("terkena_atas")
			anim_sprite.flip_h = false
		else:
			anim_sprite.play("terkena")
			anim_sprite.flip_h = (arah_hadap.x < 0)


func _update_terkena(delta: float) -> void:
	timer_state -= delta
	velocity = velocity.move_toward(Vector2.ZERO, friksi * 1.5 * delta)
	move_and_slide()
	
	if timer_state <= 0.0:
		if anim_sprite:
			anim_sprite.play("pulih")
		ai_state = AIState.KEJAR


func _update_visual(_delta: float) -> void:
	if not anim_sprite or is_mati:
		return
	
	if ai_state == AIState.KEJAR or ai_state == AIState.IDLE:
		if velocity.length() > 5.0:
			if abs(arah_hadap.y) > abs(arah_hadap.x):
				if arah_hadap.y > 0:
					anim_sprite.play("lari_bawah")
				else:
					anim_sprite.play("lari_atas")
				anim_sprite.flip_h = false
			else:
				anim_sprite.play("lari")
				anim_sprite.flip_h = (arah_hadap.x < 0)
		else:
			if abs(arah_hadap.y) > abs(arah_hadap.x):
				if arah_hadap.y > 0:
					anim_sprite.play("lari_bawah")
					anim_sprite.frame = 0
				else:
					anim_sprite.play("lari_atas")
					anim_sprite.frame = 0
				anim_sprite.flip_h = false
			else:
				anim_sprite.play("idle")
				anim_sprite.flip_h = (arah_hadap.x < 0)


func _pada_mati() -> void:
	super._pada_mati()
	ai_state = AIState.MATI
	velocity = Vector2.ZERO
	if anim_sprite:
		anim_sprite.stop()
		anim_sprite.modulate = Color(0.4, 0.4, 0.4, 0.8)
	var tween = create_tween()
	tween.tween_interval(1.2)
	tween.tween_property(self, "modulate:a", 0.0, 0.8)
	tween.tween_callback(queue_free)
