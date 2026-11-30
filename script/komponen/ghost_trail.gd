class_name GhostTrail
extends Sprite2D

## Bayangan siluet gerakan cepat (Ghost Trail / Afterimage)
## Ditinggalkan di belakang tubuh saat Dodge Roll atau ayunan Katana cepat.

static func buat_ghost(parent: Node, anim_sprite: AnimatedSprite2D, _global_pos: Vector2, warna: Color = Color(0.2, 0.7, 1.2, 0.65)) -> void:
	if not anim_sprite or not parent or not anim_sprite.sprite_frames:
		return
	
	var frame_tex = anim_sprite.sprite_frames.get_frame_texture(anim_sprite.animation, anim_sprite.frame)
	if not frame_tex:
		return
	
	var ghost = Sprite2D.new()
	ghost.texture = frame_tex
	ghost.global_position = anim_sprite.global_position
	ghost.scale = anim_sprite.global_scale
	ghost.flip_h = anim_sprite.flip_h
	ghost.modulate = warna
	ghost.z_index = -1 # Di belakang karakter
	
	parent.add_child(ghost)
	
	var tween = ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(ghost.queue_free)
