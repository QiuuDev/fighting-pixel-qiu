class_name ManajerAudio
extends Node

## Manajer pemutar efek suara (SFX) retro secara instan tanpa tumpang tindih.

static var sfx_tebasan: AudioStream = preload("res://asset/audio/tebasan_pedang.wav")
static var sfx_hit: AudioStream = preload("res://asset/audio/hit_impact.wav")
static var sfx_dodge: AudioStream = preload("res://asset/audio/dodge_swoosh.wav")
static var sfx_darah: AudioStream = preload("res://asset/audio/blood_squish.wav")
static var sfx_parry: AudioStream = preload("res://asset/audio/parry_clash.wav")
static var sfx_skill_dash: AudioStream = preload("res://asset/audio/skill_dash.wav")
static var sfx_skill_whirlwind: AudioStream = preload("res://asset/audio/skill_whirlwind.wav")
static var sfx_langkah_rumput: AudioStream = preload("res://asset/audio/langkah_rumput.wav")


static func mainkan_sfx(node_pemicu: Node, stream: AudioStream, pitch_min: float = 0.9, pitch_max: float = 1.15, vol_db: float = 0.0) -> void:
	if not stream or not node_pemicu or not node_pemicu.is_inside_tree():
		return
	
	var player = AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = vol_db
	player.pitch_scale = randf_range(pitch_min, pitch_max) # Pitch acak agar tidak monoton
	node_pemicu.get_tree().root.add_child(player)
	player.play()
	player.finished.connect(player.queue_free)


static func mainkan_tebasan(node: Node) -> void:
	mainkan_sfx(node, sfx_tebasan, 0.95, 1.2, -2.0)


static func mainkan_hit(node: Node) -> void:
	mainkan_sfx(node, sfx_hit, 0.9, 1.15, 2.0)
	mainkan_sfx(node, sfx_darah, 0.85, 1.1, -1.0)


static func mainkan_dodge(node: Node) -> void:
	mainkan_sfx(node, sfx_dodge, 1.0, 1.25, -3.0)


static func mainkan_parry(node: Node) -> void:
	mainkan_sfx(node, sfx_parry, 1.0, 1.15, 4.0)


static func mainkan_skill_dash(node: Node) -> void:
	mainkan_sfx(node, sfx_skill_dash, 0.95, 1.1, 1.0)


static func mainkan_skill_whirlwind(node: Node) -> void:
	mainkan_sfx(node, sfx_skill_whirlwind, 0.9, 1.1, 2.0)


static func mainkan_langkah_rumput(node: Node) -> void:
	mainkan_sfx(node, sfx_langkah_rumput, 0.85, 1.15, -10.0)
