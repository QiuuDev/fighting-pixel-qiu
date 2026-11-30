shader_type canvas_item;

// Shader semilir angin & harmonisasi warna padang rumput
// Menggabungkan ombak angin halus dengan kalibrasi palet warna hutan alami

uniform float kecepatan_ombak : hint_range(0.0, 5.0) = 0.8;
uniform float frekuensi_ombak : hint_range(0.0, 0.1) = 0.015;
uniform float kekuatan_distorsi : hint_range(0.0, 10.0) = 2.0;
uniform vec4 warna_cahaya_angin : source_color = vec4(1.02, 1.05, 0.96, 1.0);
uniform vec4 warna_toning_hutan : source_color = vec4(0.86, 0.94, 0.88, 1.0);
uniform float desaturasi : hint_range(0.0, 1.0) = 0.14;

void vertex() {
	// Goyangan vertex mikro pada bilah rumput
	float ombak = sin(TIME * kecepatan_ombak * 3.0 + (VERTEX.x + VERTEX.y) * frekuensi_ombak);
	VERTEX.x += ombak * kekuatan_distorsi;
}

void fragment() {
	vec4 col = texture(TEXTURE, UV);
	
	// Harmonisasi palet warna: redam saturasi hijau neon agar menyatu dengan lumut batu
	float abu_abu = dot(col.rgb, vec3(0.299, 0.587, 0.114));
	vec3 warna_diselaraskan = mix(col.rgb, vec3(abu_abu), desaturasi) * warna_toning_hutan.rgb;
	
	// Efek kilau gelombang angin yang melintasi rumput secara berkala
	float gelombang_cahaya = sin(TIME * kecepatan_ombak * 2.0 + (UV.x + UV.y * 0.7) * 40.0);
	float mask_angin = smoothstep(0.72, 1.0, gelombang_cahaya) * 0.08;
	
	// Campur warna asli yang sudah diselaraskan dengan kilau angin
	COLOR = vec4(mix(warna_diselaraskan, warna_diselaraskan * warna_cahaya_angin.rgb, mask_angin), col.a);
}
