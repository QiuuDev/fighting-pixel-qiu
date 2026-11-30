shader_type canvas_item;

// Shader goyangan angin realistis untuk pepohonan (Sway Shader)
// Bagian bawah/batang pohon tetap kokoh menancap di tanah,
// sedangkan bagian daun/atas pohon bergoyang tertiup semilir angin.

uniform float kecepatan_angin : hint_range(0.0, 10.0) = 2.5;
uniform float kekuatan_angin : hint_range(0.0, 50.0) = 8.0;
uniform float frekuensi_detail : hint_range(0.0, 10.0) = 3.0;

void vertex() {
	// Di Godot 4 CanvasItem, posisi world diperoleh dari MODEL_MATRIX[3].xy
	vec2 posisi_world = MODEL_MATRIX[3].xy;
	
	// UV.y berkisar dari 0.0 (puncak pohon) hingga 1.0 (akar pohon di tanah).
	// Faktor goyang = 1.0 - UV.y (atas goyang maksimal, bawah = 0 / diam).
	float faktor_ketinggian = clamp(1.0 - UV.y, 0.0, 1.0);
	float bobot_daun = pow(faktor_ketinggian, 1.4);
	
	// Gelombang angin utama ditambah gelombang mikro
	float gelombang_utama = sin(TIME * kecepatan_angin + (posisi_world.x * 0.05));
	float gelombang_mikro = cos(TIME * kecepatan_angin * 1.8 + (posisi_world.y * 0.05)) * 0.3;
	
	float total_goyangan = (gelombang_utama + gelombang_mikro) * kekuatan_angin * bobot_daun;
	
	VERTEX.x += total_goyangan;
}
