shader_type canvas_item;

// Shader goyangan angin dinamis untuk rerumputan, ilalang, semak, dan bunga liar
// Pangkal batang di tanah (UV.y = 1.0) tetap kokoh tertancap di bumi,
// sedangkan ujung helai rumput dan kelopak bunga (UV.y = 0.0) meliuk lentur tertiup angin.

uniform float kecepatan_angin : hint_range(0.0, 10.0) = 3.2;
uniform float kekuatan_angin : hint_range(0.0, 30.0) = 9.0;
uniform float kelenturan_batang : hint_range(1.0, 3.0) = 1.6;

void vertex() {
	// Dapatkan posisi world untuk variasi fase angin antar-rumpun
	vec2 posisi_world = MODEL_MATRIX[3].xy;
	
	// UV.y: 0.0 di puncak helai, 1.0 di pangkal tanah
	float faktor_tinggi = clamp(1.0 - UV.y, 0.0, 1.0);
	float kelenturan = pow(faktor_tinggi, kelenturan_batang);
	
	// Gelombang hembusan angin utama dan getaran sepoi-sepoi
	float fase = TIME * kecepatan_angin + (posisi_world.x * 0.04) + (posisi_world.y * 0.02);
	float angin_utama = sin(fase);
	float angin_sepoi = sin(fase * 2.1 + 0.8) * 0.35;
	
	float goyang_x = (angin_utama + angin_sepoi) * kekuatan_angin * kelenturan;
	
	// Rumput tertekuk sedikit ke bawah saat meliuk ke samping
	float tekuk_y = abs(goyang_x) * 0.12 * faktor_tinggi;
	
	VERTEX.x += goyang_x;
	VERTEX.y += tekuk_y;
}
