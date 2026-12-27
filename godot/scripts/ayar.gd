extends Node
## Ayarlar ve kayıt dosyası. Tek dosya hem ilerlemeyi hem ayarları taşır: { ...ilerleme, settings, touched }

const DOSYA := "user://istanbul_apartmani_save_v1.json"

signal degisti(anahtar: String)

var d := Cfg.VARSAYILAN.duplicate()
var _bekleyen := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not FileAccess.file_exists(DOSYA):
		_eski_kaydi_al()
	d = temizle(oku().get("settings"))

## HTML sürümünün (Otomat.exe) kaydı varsa bir kez kopyalanır; eski dosyaya dokunulmaz.
func _eski_kaydi_al() -> void:
	var yol := OS.get_environment("LOCALAPPDATA")
	if yol == "":
		return
	yol = yol.path_join("Otomat/istanbul_apartmani_save_v1.json")
	if FileAccess.file_exists(yol):
		var veri = JSON.parse_string(FileAccess.get_file_as_string(yol))
		if veri is Dictionary:
			if veri.get("settings") is Dictionary:
				veri.settings.erase("quality") # eski grafik kademesi bu motorda anlamlı değil
			yaz(veri)

func oku() -> Dictionary:
	if not FileAccess.file_exists(DOSYA):
		return {}
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(DOSYA)) != OK or not (j.data is Dictionary):
		return {}
	return j.data

func yaz(veri: Dictionary) -> bool:
	veri.version = 1
	veri.touched = Time.get_unix_time_from_system() * 1000.0
	# Önce geçici dosyaya: yazarken kapanırsa eski kayıt sağlam kalır
	var g := FileAccess.open(DOSYA + ".tmp", FileAccess.WRITE)
	if g == null:
		return false
	g.store_string(JSON.stringify(veri))
	g.close()
	return DirAccess.rename_absolute(DOSYA + ".tmp", DOSYA) == OK

## Bozuk veya eski kayıttan gelen her değer tek tek denetlenir.
func temizle(ham) -> Dictionary:
	var s := Cfg.VARSAYILAN.duplicate()
	if not (ham is Dictionary):
		return s
	for k in s:
		if not ham.has(k):
			continue
		var v = ham[k]
		if Cfg.SINIR.has(k):
			if v is float or v is int:
				s[k] = clampf(v, Cfg.SINIR[k][0], Cfg.SINIR[k][1])
		elif Cfg.SECENEK.has(k):
			if k == "fpsLimit":
				if (v is float or v is int) and int(v) in Cfg.SECENEK[k]:
					s[k] = int(v)
			elif v is String and v in Cfg.SECENEK[k]:
				s[k] = v
		elif v is bool:
			s[k] = v
	return s

func ayarla(k: String, v) -> void:
	d[k] = v
	if k == "quality":
		d.resolution = 1.0; d.shadows = "auto"; d.sharpness = "auto"; d.bloom = Cfg.KADEME[v].bloom
	kaydet()
	degisti.emit(k)

func sifirla() -> void:
	d = Cfg.VARSAYILAN.duplicate()
	kaydet()
	degisti.emit("")

func kaydet() -> void:
	if _bekleyen:
		return
	_bekleyen = true
	await get_tree().create_timer(0.2, true, false, true).timeout
	_bekleyen = false
	var veri := oku()
	veri.settings = d.duplicate()
	yaz(veri)

func kademe(k: String) -> Dictionary:
	return Cfg.KADEME[d.quality if d[k] == "auto" else d[k]]

func flas() -> float: ## bütün çakmalar aynı çarpanı kullanır
	return 1.0 - d.flashReduce * Cfg.FLAS_AZALTMA

func grafik_uygula(kok: Viewport, ortam: Environment) -> void:
	var t: Dictionary = Cfg.KADEME[d.quality]
	var g := kademe("shadows")
	var n := kademe("sharpness")
	kok.scaling_3d_scale = t.olcek * d.resolution
	kok.msaa_3d = t.msaa
	kok.positional_shadow_atlas_size = g.golge
	RenderingServer.positional_soft_shadow_filter_set_quality(g.yumusak)
	kok.anisotropic_filtering_level = n.aniso
	kok.texture_mipmap_bias = n.sapma
	ortam.glow_enabled = d.bloom
	Engine.max_fps = d.fpsLimit
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if d.fpsLimit == 0 else DisplayServer.VSYNC_DISABLED)
	var tam: bool = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	if tam != d.fullscreen and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if d.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
