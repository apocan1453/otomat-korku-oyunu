class_name Pusu
extends Node
## Pusu: korku, oyuncu bir işe dalmışken ya da hiç beklemezken gelir.
## dalma: not okurken, şifre girerken veya bir şeye kıpırdamadan bakarken dolar, dikkat dağılınca boşalır. Eşik her seferinde değişir.
## baskin: dikkatten bağımsız, uzunluğu önceden bilinmeyen sayaç. Pusular bulmaca bilgisini bozmaz ve girilen şifreyi silmez.

const AD := {"nefes": "Ensede nefes", "adim": "Arkadan yaklaşan adım", "yazi": "Notta değişen yazı", "tus": "Tuş takımına darbe", "isik": "Işık titremesi", "sandalye": "Karşında sandalye", "bosluk": "Bir anlık sağırlık"}

var dalma := 0.0
var son := ""
var _esik := 0.7
var _sonraki := 0.0
var _baskin := 0.0
var _nesne = null
var _kapaninca := "" ## pencere kapanınca gelecek pusu
var _pencere := false

func kur() -> void: _sonraki = randf_range(Cfg.PUSU.ilk[0], Cfg.PUSU.ilk[1]); _baskin_kur()
func _baskin_kur() -> void: _baskin = O.time + Cfg.PUSU.enAz - log(1.0 - randf() * 0.95) * Cfg.PUSU.ortalama

## Sesle çözülen anlara (vuruş sayma, banyo, telefon), final inişine ve süren korkulara karışmaz.
func uygun() -> bool:
	var k: Korku = O.korku
	return O.session > 20.0 and not O.olay.busy() and not k.bekliyor() and k.builder == null and k.silence_at == 0.0 and O.bath == null and not O.photo_busy and O.hold.phone <= O.time and O.hold.knock <= O.time and O.frozen <= 0.0 and not O.ringing() and not (O.f("cut") and not O.f("peeped")) and not O.f("clockStopped")

func guncelle(dt: float) -> void:
	var acik: bool = O.modal != null; var bakis = O.etki.odak
	if acik: dalma += dt / Cfg.PUSU.pencere
	elif bakis != null and bakis == _nesne and O.still > 0.5: dalma += dt / Cfg.PUSU.bakis
	else: dalma -= dt / Cfg.PUSU.dagilma
	dalma = clampf(dalma, 0.0, 1.2); _nesne = bakis
	var kapandi := _pencere and not acik; _pencere = acik
	if kapandi and _kapaninca != "":
		var q := _kapaninca; _kapaninca = ""
		if uygun(): O.later(randf_range(0.05, 0.5), func(): vur(q))
		return
	if O.time < _sonraki or O.time - O.korku.last_fire < Cfg.PUSU.ara or not uygun(): return
	if dalma > _esik:
		if acik and randf() < 0.3: _kapaninca = "sandalye"; _yeniden() # okurken değil, tam kâğıdı indirince
		else: vur(sec(true))
	elif O.time > _baskin and not acik: vur(sec(false))

func _yeniden() -> void:
	dalma = 0.0; _esik = randf_range(Cfg.PUSU.esik[0], Cfg.PUSU.esik[1]); _sonraki = O.time + randf_range(Cfg.PUSU.bekleme[0], Cfg.PUSU.bekleme[1]) * (1.25 if O.S.stage == 1 else 1.0); _baskin_kur()

func sec(dalgin: bool) -> String:
	var l := ["nefes", "adim", "isik", "bosluk"]
	if O.modal != null:
		if O.modal.has("pad"): l.append_array(["tus", "tus"])
		elif O.ui.not_acik(): l.append_array(["yazi", "yazi"])
	elif not dalgin or O.S.stage >= 2: l.append("sandalye")
	l = l.filter(func(q): return q != son); return l.pick_random()

func _arka(uzak: float) -> Vector3: # oyuncunun arkasında, duvarın içine girmeyen nokta
	var y: Vector3 = -O.oyuncu.ahead(); var h: Vector3 = O.oyuncu.head; return h + y * maxf(0.35, minf(uzak, O.dunya.ray_distance(h, y, uzak) - 0.1))

func vur(ad: String) -> bool:
	if ad == "sandalye" and not _sandalye(): ad = "adim"
	if (ad == "tus" and (O.modal == null or not O.modal.has("pad"))) or (ad == "yazi" and not O.ui.not_acik()): ad = "nefes"
	match ad:
		"nefes": Ses.duck(0.25, 0.3, 2.2); O.later(0.35, func(): Ses.breath(_arka(0.55)))
		"adim":
			Ses.duck(0.5, 0.3, 2.5); var n := randi_range(2, 4); var t := 0.0
			for i in n: O.later(t, func(): Ses.h_step(_arka(lerpf(3.2, 0.7, float(i) / (n - 1))), 0.45 + 0.4 * i / (n - 1))); t += randf_range(0.38, 0.62)
			O.korku.after(t + 0.1)
		"yazi": Ses.duck(0.15, 0.05, 0.9); O.ui.not_degis(["ARKANA BAK", "BURADAYIM", "SENİ OKUYORUM", "ARKANI DÖNME"].pick_random(), randf_range(0.35, 0.7)); O.later(0.25, func(): Ses.breath(_arka(0.5)))
		"tus": var p: Vector3 = O.oyuncu.head + O.oyuncu.fwd * 0.8; Ses.duck(0.2, 0.05, 1.0); O.later(0.06, func(): Ses.slam(p, 0.75)); O.ui.sars(); O.oyuncu.shake(0.06, 0.3); O.korku.after(0.7)
		"isik": O.strobe = {"t": 0.0, "n": randi_range(2, 3), "on": randf_range(0.06, 0.12), "off": randf_range(0.1, 0.3)}; O.flash_cut = randf_range(0.4, 0.9); O.isik.sondur(); Ses.click(null, 0.7, 1700); O.later(0.5, func(): Ses.scrape(_arka(1.5)))
		"bosluk": O.korku.after(0.02, randf_range(1.2, 2.4)); O.later(randf_range(2.6, 4.2), func(): if uygun(): Ses.h_step(_arka(0.6), 0.9))
	son = ad; O.S.hz["pusu_" + ad] = O.S.hz.get("pusu_" + ad, 0) + 1; O.korku.last_fire = O.time; O.olay.son = maxf(O.olay.son, O.time - Cfg.EK_ARA * 0.5); _yeniden()
	return true

func _sandalye() -> bool: # bir göz açıp kapamalık: karşında, yüzü sana dönük, sonra yok
	if O.modal != null or O.olay.busy(): return false
	var o: Vector3 = O.oyuncu.pos; var y: Vector3 = O.oyuncu.ahead(); var u: float = minf(2.2, O.dunya.ray_distance(o + Vector3(0, 0.6, 0), y, 3.0) - 0.4); var p := o + y * u
	if u < 1.1 or absf(O.dunya.ground_at(p.x, p.z, o.y) - o.y) > 0.06: return false
	var m: Node3D = O.dunya.n("anlik"); m.position = p; m.rotation = Vector3(0, atan2(-y.x, -y.z) + PI, 0); m.visible = true; Ses.duck(0.2, 0.05, 1.2); Ses.creak(p, 0.7, 0.4); O.oyuncu.shake(0.05, 0.25)
	O.later(randf_range(0.25, 0.45), func(): m.visible = false; Ses.thud(p, 0.8); O.flash_cut = maxf(O.flash_cut, 0.35); O.korku.after(0.5))
	return true

## Tam rahatlarken: büyük bir korkudan sonra bazen kısa süre içinde ikinci, sessiz bir vuruş gelir.
func artci() -> void:
	if randf() < Cfg.PUSU.artci: O.later(randf_range(5.0, 11.0), func(): if uygun(): vur(["nefes", "adim"].pick_random()))
