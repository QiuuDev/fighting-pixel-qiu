class_name UISkill
extends CanvasLayer

## Modern Pixel Art HUD untuk menampilkan Skill & Cooldown (Tangkis, Tebasan Kilat, Tornado Sabit).

var pemain: Pemain = null

var box_parry: PanelContainer
var box_skill1: PanelContainer
var box_skill2: PanelContainer

var label_parry: Label
var label_skill1: Label
var label_skill2: Label

var fill_parry: ColorRect
var fill_skill1: ColorRect
var fill_skill2: ColorRect


func _ready() -> void:
	layer = 10
	_bangun_ui()


func hubungkan_pemain(p: Pemain) -> void:
	pemain = p


func _bangun_ui() -> void:
	var root_box = HBoxContainer.new()
	root_box.alignment = BoxContainer.ALIGNMENT_CENTER
	root_box.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	root_box.position = Vector2(0, -42)
	root_box.add_theme_constant_override("separation", 12)
	add_child(root_box)
	
	# Slot 1: Tangkis / Parry (RMB / F)
	var slot1 = _buat_slot("RMB / F", "Tangkis", Color(0.9, 0.75, 0.2, 1.0))
	box_parry = slot1.panel
	label_parry = slot1.label
	fill_parry = slot1.fill
	root_box.add_child(box_parry)
	
	# Slot 2: Skill 1 - Tebasan Kilat (Q)
	var slot2 = _buat_slot("Q", "Kilat", Color(0.2, 0.85, 1.0, 1.0))
	box_skill1 = slot2.panel
	label_skill1 = slot2.label
	fill_skill1 = slot2.fill
	root_box.add_child(box_skill1)
	
	# Slot 3: Skill 2 - Tornado Sabit (E)
	var slot3 = _buat_slot("E", "Tornado", Color(0.3, 1.0, 0.5, 1.0))
	box_skill2 = slot3.panel
	label_skill2 = slot3.label
	fill_skill2 = slot3.fill
	root_box.add_child(box_skill2)


func _buat_slot(hotkey_text: String, skill_name: String, border_color: Color) -> Dictionary:
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(58, 28)
	
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.08, 0.12, 0.85)
	sb.border_color = border_color
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	panel.add_theme_stylebox_override("panel", sb)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 1)
	panel.add_child(vbox)
	
	var lbl_key = Label.new()
	lbl_key.text = "[" + hotkey_text + "]"
	lbl_key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_key.add_theme_font_size_override("font_size", 9)
	lbl_key.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9, 0.8))
	vbox.add_child(lbl_key)
	
	var lbl_name = Label.new()
	lbl_name.text = skill_name
	lbl_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_name.add_theme_font_size_override("font_size", 10)
	lbl_name.add_theme_color_override("font_color", border_color)
	vbox.add_child(lbl_name)
	
	var fill = ColorRect.new()
	fill.color = Color(0.0, 0.0, 0.0, 0.65)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.set_anchors_preset(Control.PRESET_FULL_RECT)
	fill.visible = false
	panel.add_child(fill)
	
	return { "panel": panel, "label": lbl_name, "fill": fill }


func _process(_delta: float) -> void:
	if not pemain or not is_instance_valid(pemain):
		return
	
	# Perbarui Tangkis / Counter Ready
	if pemain.is_counter_ready:
		label_parry.text = "SERANG!"
		label_parry.add_theme_color_override("font_color", Color(4.0, 1.8, 0.2, 1.0))
		fill_parry.visible = false
	else:
		label_parry.text = "Tangkis"
		label_parry.add_theme_color_override("font_color", Color(0.9, 0.75, 0.2, 1.0))
		fill_parry.visible = false
	
	# Perbarui Skill 1 (Q) Cooldown
	if pemain.cd_skill_1 > 0.0:
		fill_skill1.visible = true
		label_skill1.text = "%.1fs" % pemain.cd_skill_1
		label_skill1.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6, 0.8))
	else:
		fill_skill1.visible = false
		label_skill1.text = "Kilat"
		label_skill1.add_theme_color_override("font_color", Color(0.2, 0.85, 1.0, 1.0))
	
	# Perbarui Skill 2 (E) Cooldown
	if pemain.cd_skill_2 > 0.0:
		fill_skill2.visible = true
		label_skill2.text = "%.1fs" % pemain.cd_skill_2
		label_skill2.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6, 0.8))
	else:
		fill_skill2.visible = false
		label_skill2.text = "Tornado"
		label_skill2.add_theme_color_override("font_color", Color(0.3, 1.0, 0.5, 1.0))
