extends Node2D

## Mengatur batas kamera dan setup dunia
func _ready() -> void:
	# Hubungkan camera limits dengan ukuran dunia (3500 x 3500 px)
	var pemain = get_tree().get_first_node_in_group("pemain")
	if pemain and pemain.has_node("Camera2D"):
		var cam: Camera2D = pemain.get_node("Camera2D")
		cam.limit_left = 50
		cam.limit_top = 50
		cam.limit_right = 3450
		cam.limit_bottom = 3450
