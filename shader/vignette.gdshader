shader_type canvas_item;

// Shader Vignette Sinematik halus untuk menyatukan atmosfer dan kedalaman layar
uniform float kekuatan_vignette : hint_range(0.0, 2.0) = 0.85;
uniform float kelembutan : hint_range(0.0, 2.0) = 0.95;
uniform vec4 warna_bayangan : source_color = vec4(0.02, 0.05, 0.03, 0.38);

void fragment() {
	// Hitung jarak dari pusat layar (0.5, 0.5)
	vec2 uv_tengah = UV - vec2(0.5);
	float dist = length(uv_tengah) * 1.414; // Normalisasi ke 1.0 di sudut layar
	
	// Gradien halus dari pusat ke sudut
	float faktor_vignette = smoothstep(1.0 - kelembutan, 1.0, dist * kekuatan_vignette);
	
	COLOR = vec4(warna_bayangan.rgb, faktor_vignette * warna_bayangan.a);
}
