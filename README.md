# Fighting Pixel Qiu

Game 2D pixel-art bergenre *action-fighting* yang dibangun menggunakan **Godot Engine** (GDScript) dengan fokus pada responsivitas pertarungan, efek visual (*combat juice*), dan atmosfer lingkungan berbasis custom shader.

## Fitur Utama

- **Sistem Pertarungan Lengkap:** gerakan 4 arah, serangan dasar, *dodge/dash*, tangkis (*parry/block*), serta 2 slot skill aktif dengan UI cooldown (`ui_skill.gd`).
- **Combat Juice & Feedback Visual:** angka damage melayang (`angka_damage.gd`), bilah darah (`bilah_darah.gd`), partikel hantaman (`efek_partikel_hit.gd`), efek bayangan gerakan (`ghost_trail.gd`), dan guncangan kamera (`kamera_goyang.gd`).
- **Musuh & Eksplorasi Dunia:** AI musuh (`monster_serigala.gd`), peti harta (`peti_harta.gd`), serta elemen lingkungan hidup seperti burung hutan, kupu-kupu, lentera mistis, dan partikel debu/ambien.
- **Custom Shaders (GDShader):** animasi angin pada pohon dan rumput (`angin_pohon.gdshader`, `angin_rumput.gdshader`, `angin_rerumputan.gdshader`) serta efek `vignette.gdshader`.
- **Manajemen Audio Terpusat:** pengaturan efek suara lewat `manajer_audio.gd`.

## Kontrol Permainan

| Aksi | Keyboard / Mouse |
|------|------------------|
| Bergerak | `W` `A` `S` `D` atau tombol panah |
| Serang | `J` atau Klik Kiri Mouse |
| Dodge / Hindar | `Space` atau `K` |
| Tangkis / Block | `F` atau Klik Kanan Mouse |
| Skill 1 | `Q` |
| Skill 2 | `E` |

## Tech Stack

- **Engine:** Godot Engine 4.x (konfigurasi fitur `4.7`, renderer `Mobile`, resolusi dasar pixel-perfect `480x270` ke `1280x720`)
- **Bahasa:** GDScript & Godot Shading Language (`.gdshader`)

## Struktur Proyek

```text
fighting-pixel-qiu/
├── asset/                  # Sprite karakter, lingkungan, dan audio
├── script/
│   ├── dunia.gd            # Logika utama level/dunia
│   ├── kamera.gd           # Kontrol kamera
│   ├── pemain/             # Logika karakter pemain (pemain.gd)
│   ├── monster/            # AI musuh (monster_serigala.gd)
│   └── komponen/           # Damage number, health bar, ghost trail, partikel, audio, UI skill
├── shader/                 # Custom shader angin & vignette
├── view/                   # Scene (.tscn) dan SpriteFrames (.tres)
└── project.godot           # Konfigurasi proyek Godot
```

## Cara Menjalankan

1. Clone repositori:
   ```bash
   git clone https://github.com/QiuuDev/fighting-pixel-qiu.git
   ```
2. Buka **Godot Engine 4.x**, klik **Import**, lalu pilih file `project.godot`.
3. Tekan `F5` untuk menjalankan scene utama (`res://view/dunia.tscn`).

---

Proyek oleh [Muhammad Qodri (@QiuuDev)](https://github.com/QiuuDev)
