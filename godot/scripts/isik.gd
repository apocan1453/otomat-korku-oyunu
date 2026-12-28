class_name Isik
extends Node
## Işıklar: merdiven otomatı, el feneri, oda lambaları, çakmalar. Şiddetler candela; Godot enerjisi = cd / PI.

const AMPUL := {"mutfak": Vector3(2.4, 2.2, -5.7), "arka": Vector3(2.2, 2.2, -2.2), "daire6": Vector3(-0.9, 5.5, -2.6), "tank": Vector3(0, 8.7, -1.6), "sayac": Vector3(0, -1.2, -1.8), "daire5": Vector3(-4.55, 5.5, 2.4), "karanlik": Vector3(-4.4, 5.6, 5.9)}

var l := {}
var kamera: Camera3D
var _nisan := Vector3.FORWARD
var _yakin := 1.0
var _bolge := "mutfak"
var _lamba := {"otomat": 0.0, "base": -3.4}
var m_merdiven: StandardMaterial3D
var m_oda: StandardMaterial3D
var m_salon: StandardMaterial3D
var m_dugme: StandardMaterial3D

func kur(kok: Node) -> void:
	for c in kok.get_children(): l[String(c.name)] = c
	_koni("flash", 0.65); _koni("street", 0.4); _koni("stair", 0.5)
	m_merdiven = load("res://materials/bulbStair.tres"); m_oda = load("res://materials/bulbRoom.tres"); m_salon = load("res://materials/bulbSalon.tres"); m_dugme = load("res://materials/buttonLed.tres")

## Koni kenarı yumuşak geçsin diye ışığa yuvarlak bir maske takılır (yumusak: kenar payı, 0-1).
func _koni(ad: String, yumusak: float) -> void:
	var n := 256; var r := Image.create(n, n, true, Image.FORMAT_RGB8); var aci: float = deg_to_rad(l[ad].spot_angle); var dis := cos(aci); var ic := cos(aci * (1.0 - yumusak)); var tg := tan(aci)
	for y in n:
		for x in n: var d := Vector2(x + 0.5 - n / 2.0, y + 0.5 - n / 2.0).length() / (n / 2.0) * tg; var v := smoothstep(dis, ic, cos(atan(d))); r.set_pixel(x, y, Color(v, v, v).linear_to_srgb())
	r.generate_mipmaps(); l[ad].light_projector = ImageTexture.create_from_image(r); l[ad].spot_angle_attenuation = 0.08

func sid(ad: String, cd: float) -> void: l[ad].light_energy = maxf(cd, 0.0) / PI; l[ad].visible = cd > 0.0
func nisan(ad: String, p: Vector3, hedef: Vector3) -> void:
	var y := (hedef - p).normalized(); l[ad].transform = Transform3D(Basis.looking_at(y, Vector3.UP if absf(y.y) < 0.99 else Vector3.RIGHT), p)

func bas(p: Vector3) -> void: ## merdiven ışığı düğmesi
	if O.f("clockStopped"): Ses.click(p, 0.5, 900); O.say("Işığın saatini durdurdun. Merdiven ışığı artık yanmıyor."); return
	O.otomat.left = Cfg.OTOMAT_SURE[O.S.stage]; O.otomat.relay = 0.0; O.otomat.pos = p; Ses.ot(p, true)
func sondur() -> void: O.otomat.left = minf(O.otomat.left, 0.05)

func _a(k: String) -> bool: return O.dunya.ajar(k)
func _merdiven_gorunur() -> bool:
	match O.zone:
		"merdiven": return true
		"sayac": return _a("meter") or _a("hatch")
		"daire6": return _a("d6")
		"tank": return _a("roof")
		"daire5": return _a("d5")
		"karanlik": return _a("d5") and _a("dark")
	return _a("main")
func _oda_gorunur(r: String) -> bool:
	if r == O.zone: return true
	match r:
		"mutfak": return _a("balcony" if O.zone == "balkon" else "kitchen")
		"arka": return _a("back")
		"daire6": return _a("d6")
		"tank": return _a("roof")
		"daire5": return _a("dark" if O.zone == "karanlik" else "d5")
		"karanlik": return _a("dark")
	return _a("meter") or _a("hatch")

static func _lamba_y(y: float) -> float: return -0.5 if y < 0 else y + 2.62

func otomat(dt: float) -> void:
	var o: Dictionary = O.otomat; var k := 0.0
	if o.left > 0.0:
		if O.modal == null: o.left -= dt
		k = 1.0; o.relay -= dt
		if o.relay <= 0.0:
			o.relay = 0.5
			if O.in_stair(): Ses.relay(o.pos)
		if o.left < Cfg.OTOMAT_UYARI: k = 0.72 + 0.12 * sin(O.time * 9.0)
		if o.left <= 0.0: k = 0.0; Ses.ot(o.pos, false)
	k *= O.hava.lamba
	if O.flicker > 0.0: O.flicker -= dt; k *= 0.55
	# iki gölgeli lamba, oyuncuya en yakın iki katı aydınlatır
	var kat: Array = O.KATLAR.duplicate(); var ey: float = O.oyuncu.eye_y
	kat.sort_custom(func(a, b): return absf(_lamba_y(a) - ey) < absf(_lamba_y(b) - ey)); var yakin := kat.slice(0, 2)
	for q in [["otomat", "base"], ["base", "otomat"]]:
		if not (_lamba[q[0]] in yakin): _lamba[q[0]] = yakin[1] if yakin[0] == _lamba[q[1]] else yakin[0]; l[q[0]].position.y = _lamba_y(_lamba[q[0]])
	var g := 1.0 if _merdiven_gorunur() else 0.0
	sid("otomat", Cfg.OTOMAT_ISIK * k * g); sid("base", Cfg.OTOMAT_ISIK * 0.9 * k * g); m_merdiven.emission_energy_multiplier = k * 2.4; m_dugme.emission_energy_multiplier = 0.0 if O.f("clockStopped") else 0.15 if k > 0 else 1.2

func menu() -> void: # menü arkası: sahanlıkta otomat yanar, söner
	var c := fmod(O.time, 11.0); var kalan := 7.5 - c if c < 7.5 else 0.0; var k := (0.75 if kalan < 1.6 else 1.0) if kalan > 0 else 0.0
	sid("otomat", Cfg.OTOMAT_ISIK * k); sid("base", Cfg.OTOMAT_ISIK * 0.6 * k); m_merdiven.emission_energy_multiplier = k * 2.4

func guncelle(dt: float) -> void:
	var y: Oyuncu = O.oyuncu; var cp := kamera.position; O.flash_cut = maxf(0.0, O.flash_cut - dt); var v := 0.0
	if O.flash_on and O.flash_cut == 0.0: v = Cfg.FENER * (0.45 + 0.35 * sin(O.time * 17.0) * sin(O.time * 5.0) if O.S.battery < 0.12 else 1.0)
	if O.blink != null: v *= O.blink.k
	if v > 0.0:
		var N := Cfg.FENER_YAKIN; var ist: float = maxf(N.min, minf(1.0, pow(O.dunya.ray_distance(cp, y.fwd, 4.0) / N.full, N.pow))); _yakin += (ist - _yakin) * O.k(9, dt); v *= _yakin
	l.fill.position = cp; sid("fill", 0.0 if O.state == "menu" else 0.15 if O.blink != null and not O.blink.k else Cfg.DOLGU_FENER if v > 0 else Cfg.DOLGU)
	sid("flash", v); _nisan = _nisan.lerp(y.fwd, O.k(16, dt)); var yan := Vector3(cos(y.yaw), 0, -sin(y.yaw)); var sal: float = Ayar.d.torchSway * (0.008 + 0.05 * y.bob); var ph := y.walked / y.adim * PI
	_nisan += yan * (sin(O.time * 1.7) * sal * 0.3 + cos(ph) * sal * 0.12); _nisan.y += sin(O.time * 2.3) * sal * 0.12 + sin(ph * 2.0) * sal * 0.08
	var fp := cp + yan * 0.13; fp.y -= 0.14; nisan("flash", fp, cp + _nisan * 6.0)
	var cak := -1.0
	if O.strobe != null:
		var q: Dictionary = O.strobe; q.t += dt; var per: float = q.on + q.off
		if int(q.t / per) >= q.n: O.strobe = null
		else: cak = 1.9 * Ayar.flas() if fmod(q.t, per) < q.on else 0.0
	var Z: String = O.zone; var s: float = cak if cak >= 0.0 and Z != "daire6" else O.hava.lamba if O.home_power() and not O.f("lampOff") else 0.0
	sid("salon", Cfg.SALON_ISIK * s if Z == "salon" or _a("salon") else 0.0); m_salon.emission_energy_multiplier = s * 2.6
	var bz := Z if AMPUL.has(Z) else "mutfak" if Z == "balkon" or (Z == "koridor" and y.pos.z < -4) else "arka" if Z == "koridor" else "daire5" if Z == "merdiven" and y.pos.y > 2.5 and _a("d5") else _bolge
	if bz != _bolge:
		var kir: bool = bz == "karanlik"; l.room.light_color = Color("ff2410") if kir else Color("ffc27a"); m_oda.emission = Color("ff2008") if kir else Color("ffc77a"); m_oda.albedo_color = Color("8a1a10") if kir else Color("c8b48a")
		_bolge = bz; l.room.position = AMPUL[bz]; O.dunya.n("bulb").position = AMPUL[bz]
	var ac: bool = O.powered() if bz in ["sayac", "tank"] else false if bz == "daire6" else (O.f("tersOk") and O.powered() and not O.photo_busy) if bz in ["daire5", "karanlik"] else O.home_power()
	var r: float = cak if cak >= 0.0 and Z == "daire6" else 0.8 * O.hava.lamba if ac else 0.0; sid("room", Cfg.SALON_ISIK * r if _oda_gorunur(bz) else 0.0); m_oda.emission_energy_multiplier = r * 2.6
	var fl: bool = O.peep_flash > 0.0
	if fl: O.peep_flash -= dt
	sid("peep", Cfg.DELIK * Ayar.flas() if fl else 0.0); O.dunya.mal("halo").albedo_color.a = Ayar.flas() if fl else 0.0; O.dunya.n("halo").visible = fl
	O.dunya.mal("lens").albedo_color = Color.WHITE if fl else (Color.BLACK if sin(O.time * 5.0) > 0.2 else Color("6b5a34")) if O.korku.liste[1].building else Color("4a3f28")
	if O.street_sweep > 0.0: O.street_sweep -= dt / 4.6
	sid("street", Cfg.SOKAK * (1.0 + (pow(sin(O.street_sweep * PI), 4) if O.street_sweep > 0 else 0.0) * 1.6))
