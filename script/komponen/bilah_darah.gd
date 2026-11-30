class_name BilahDarah
extends Node2D

## Floating Health Bar pixel-art sederhana di atas kepala karakter
## Lengkap dengan animasi lerp halus saat HP berkurang.

@export var lebar: float = 28.0
@export var tinggi: float = 4.0
@export var offset_y: float = -38.0
@export var warna_darah: Color = Color(0.85, 0.15, 0.15, 1.0)
@export var warna_delay: Color = Color(1.0, 0.85, 0.2, 1.0) # Warna kuning menyusul (fighting game feel)
@export var warna_bg: Color = Color(0.1, 0.1, 0.12, 0.85)
@export var warna_border: Color = Color(0.0, 0.0, 0.0, 1.0)

var hp_persen: float = 1.0
var hp_persen_delay: float = 1.0


func _ready() -> void:
	z_index = 10 # Pastikan selalu di atas visual karakter


func update_hp(hp_sekarang: int, hp_maks: int) -> void:
	hp_persen = clampf(float(hp_sekarang) / float(hp_maks), 0.0, 1.0)
	queue_redraw()
	
	# Animasi bar kuning menyusul pelan untuk game feel yang memuaskan
	var tween = create_tween()
	tween.tween_interval(0.18)
	tween.tween_property(self, "hp_persen_delay", hp_persen, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(queue_redraw)


func _process(_delta: float) -> void:
	if abs(hp_persen_delay - hp_persen) > 0.005:
		queue_redraw()


func _draw() -> void:
	var x_awal = -lebar / 2.0
	var y_awal = offset_y
	
	# 1. Border hitam luar
	draw_rect(Rect2(x_awal - 1.0, y_awal - 1.0, lebar + 2.0, tinggi + 2.0), warna_border, false, 1.0)
	
	# 2. Background kosong
	draw_rect(Rect2(x_awal, y_awal, lebar, tinggi), warna_bg, true)
	
	# 3. Bar kuning delay (mengindikasikan besar damage yang baru masuk)
	if hp_persen_delay > 0.0:
		draw_rect(Rect2(x_awal, y_awal, lebar * hp_persen_delay, tinggi), warna_delay, true)
	
	# 4. Bar merah darah utama
	if hp_persen > 0.0:
		draw_rect(Rect2(x_awal, y_awal, lebar * hp_persen, tinggi), warna_darah, true)
