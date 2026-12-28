class_name Olaylar
extends Node
## Ek korku: mekan ve hafıza oyunları. Figür yok; yalnızca yer, ışık, ses ve eşya. Final inişi de burada.

const ZARF := ["Zarfta tek cümle var, senin el yazınla: \"Buradan çık.\"", "Zarfın içinde bu koridorun fotoğrafı var. Fotoğraf az önce çekilmiş.", "Zarfta bir not var: \"Kapıya vuran bendim. Yani sendin.\"", "Zarfta bir not var: \"Karanlıkta bekleme. Işığı açık tut.\""]

var son := -99.0
var by := {}
var isler := [] ## { id, loud, t, tick }
var sahte = null ## sahte çıkış sürerken { cut, cik }
var level := 0.0
var press := 0.0
var _yaniyordu := false
var _gorunmez := 0.0
var _duvar_t := 0.0
var _duvar_kapandi := false
var _duvar_onceki := 0.0
var _saft_vurdu := [false, false]

func busy() -> bool: return O.canavar.acik or sahte != null or O.blink != null or isler.any(func(j): return j.loud)
func hazir(id: String) -> bool:
	var c: Dictionary = Cfg.OLAY[id]; return O.S.stage >= c.min and O.S.stage <= c.max and not (c.get("once", false) and O.S.hz.has(id)) and O.time - by.get(id, -9999.0) > c.cooldown
func sakin() -> bool:
	var k: Korku = O.korku
	return k.builder == null and k.silence_at == 0.0 and not busy() and not k.bekliyor() and O.bath == null and not O.photo_busy and O.hold.phone <= O.time and O.frozen <= 0.0 and not O.ringing() and not (O.f("cut") and not O.f("peeped")) and not O.f("clockStopped") and O.time - k.last_fire > 18.0
func sus(sn: float) -> void: O.korku.after(sn, randf_range(Cfg.SESSIZLIK[0], Cfg.SESSIZLIK[1]))
func calistir(id: String, loud: bool, tick: Callable) -> void: isler.append({"id": id, "loud": loud, "t": 0.0, "tick": tick})
func tetikle(id: String, test := false) -> bool:
	if isler.any(func(j): return j.id == id) or call("_" + id, test) == false: return false
	by[id] = O.time
	if not test: O.S.hz[id] = O.S.hz.get(id, 0) + 1
	if Cfg.OLAY[id].get("loud", false): son = O.time; O.korku.last_fire = maxf(O.korku.last_fire, O.time - Cfg.KORKU_ARASI + 14.0); O.tension = minf(1.0, O.tension + 0.15)
	return true

func guncelle(dt: float) -> void:
	# daralma: görev ilerledikçe artar, ayar sıfırsa hiç yok
	var C := Cfg.KLOSTRO; var kc := minf(1.0, Ayar.d.claustro * 2.0); var biten := Gorevler.liste().filter(func(s): return s.st == O.S.stage and s.done.call()).size()
	level += ((C.perStage[O.S.stage] + biten * C.perStep) * kc - level) * O.k(0.25, dt); press = maxf(0.0, press - dt * 0.5); O.oyuncu.daralma = (level + press * 0.5 * kc) * C.fov
	for i in range(isler.size() - 1, -1, -1):
		var j = isler[i]; j.t += dt
		if j.tick.call(j.t, dt) == true: isler.erase(j)
	if O.dunya.n("orme").visible: _duvar_izle(dt)
	if O.modal != null or O.session < Cfg.EK_BASLANGIC: return
	var sondu: bool = _yaniyordu and O.otomat.left <= 0.0; _yaniyordu = O.otomat.left > 0.0
	for id in Cfg.OLAY:
		if not hazir(id): continue
		var ses: bool = Cfg.OLAY[id].get("loud", false)
		if ses and (O.time - son < Cfg.EK_ARA or not sakin()): continue
		if _kosul(id, sondu) and tetikle(id) and ses: break
	if O.S.stage > Cfg.OLAY.kayma.max and O.kayma > 0.0 and O.zone != "koridor": _kayma_kur(0.0)

func _kosul(id: String, sondu: bool) -> bool:
	var p: Vector3 = O.oyuncu.pos; var Z: String = O.zone; var ana = O.dunya.kapi.main
	match id:
		"kayma": return (Z == "salon" and p.x < -2) or (Z == "mutfak" and p.x > 2) or (Z == "merdiven" and not O.dunya.ajar("main"))
		"dar": return (Z != "merdiven" or p.y > 2.2) and O.f("fu1") and O.has("bakim1") and 4 in O.S.picked
		"duvar": return _duvar_kosul()
		"sureklilik": return (sondu or randf() < 0.004) and _degisecek().size() > 0
		"yanki": return Z in ["merdiven", "koridor", "daire6", "sayac"] and O.still > 1.2 and randf() < 0.02
		"kirpma": return O.flash_on and O.still < 0.4 and not (Z in ["daire5", "karanlik"]) and randf() < 0.01
		"asansor": return _saft() >= 0 and randf() < 0.05
		"mektup": return Z == "koridor" and p.z > -4.4 and ana.t == 0.0 and ana.v == 0.0 and randf() < 0.012
		"sayac": return O.f("mailKey") and Z == "merdiven" and absf(p.y) < 0.4 and Vector2(1.5 - p.x, 0.95 - p.z).length() < Cfg.OLAY.sayac.radius and O.oyuncu.gaze(Vector3(1.5, 1.9, 0.95)).dot > 0.55 and randf() < 0.03
		"sahteCikis": return O.adim().id in ["kolust", "saat"] and Z == "merdiven" and p.y > 0.4 and p.y < 3.1 and p.z > 2.8 and sakin()
	return false

# koridorun sonu, sen başka odadayken biraz yaklaşır ya da eski yerine döner
func _kayma_kur(k: float) -> void:
	O.kayma = k; var c = O.dunya.ozel.kayan; c.a.z = -7.2 + k; c.b.z = -7.0 + k; O.dunya.duvar("kayan", k > 0.0, -7.0 + k)
func _kayma(test: bool) -> bool:
	if test and O.zone == "koridor" and O.oyuncu.pos.z < -5.4: return false
	var s: Array = Cfg.OLAY.kayma.shift; _kayma_kur(0.0 if not test and O.kayma > 0.0 and randf() < 0.4 else randf_range(s[0], s[1])); return true
# alt ara sahanlık daralır
func _dar(test: bool) -> bool:
	if test and O.zone == "merdiven" and O.oyuncu.pos.z > 5.2 and O.oyuncu.pos.y < 0: return false
	var s: Array = Cfg.OLAY.dar.shift; var k := randf_range(s[0], s[1]); var c = O.dunya.ozel.dar; c.a.z = 6.8 - k; c.b.z = 6.95; O.dunya.duvar("dar", true, 6.8 - k); return true
# Daire 4 kapısı içeriden açılınca örülmüş duvar; kapatınca ya da arkanı dönünce yok
func _duvar_kosul() -> bool:
	var ana = O.dunya.kapi.main
	if (O.S.vclosed > 0 and O.S.vclosed < 4) or not O.f("peeped") or O.ringing(): return false
	if ana.t > 0.0 and O.zone in ["salon", "mutfak", "arka"] and not _duvar_kapandi and sakin(): _duvar_kapandi = true; ana.ayarla(0.0, 1.4); O.later(0.8, func(): Ses.thud(O.YER.door, 0.7))
	var aciliyor: bool = O.zone == "koridor" and ana.t > 0.0 and ana.v < 0.2 and _duvar_onceki == 0.0; _duvar_onceki = ana.t; return aciliyor and sakin()
func _duvar(test: bool) -> bool:
	if test and O.zone != "koridor": return false
	O.dunya.duvar("orme", true); _duvar_t = 0.0; _gorunmez = 0.0
	if test: O.dunya.kapi.main.ayarla(1.0, 0.75)
	Ses.duck(0.3, 0.4, 3); O.later(1.1, func():
		if not O.dunya.n("orme").visible: return
		Ses.thud(Vector3(0, 1, 0.3), 0.6); press = 0.8; O.say("Kapının arkasına duvar örülmüş. Kapıyı kapatıp yeniden aç.", 4.5))
	return true
func _duvar_izle(dt: float) -> void:
	_duvar_t += dt; _gorunmez = _gorunmez + dt if O.oyuncu.gaze(Vector3(0, 1.2, 0.3)).dot < 0.35 or O.zone != "koridor" else 0.0
	if _duvar_t > 1.5 and (O.dunya.kapi.main.v == 0.0 or _gorunmez > 1.2): O.dunya.duvar("orme", false)

# bakmadığın eşya sessizce değişir: ışık sönünce hemen, yoksa ara sıra
const DEGISEN := [["frame", "salon"], ["chair", "salon"], ["chain", "koridor"], ["prizler_0", "koridor"], ["prizler_1", "koridor"], ["prizler_2", "merdiven"], ["shoes", "merdiven"]]
func _degisecek() -> Array: return DEGISEN.filter(func(q): var g: Dictionary = O.oyuncu.gaze(O.dunya.n(q[0]).global_position); return g.d < 14 and (g.dot < 0.2 or (q[1] != O.zone and g.d > 2.5)))
func _sureklilik(_test: bool) -> bool:
	var l := _degisecek()
	if l.is_empty(): return false
	var ad: String = l.pick_random()[0]; var d: Node3D = O.dunya.n(ad)
	match ad:
		"frame":
			if randf() < 0.5: # resim aynalanır
				var m: MeshInstance3D = d.get_child(1); var y: StandardMaterial3D = m.get_active_material(0).duplicate(); y.uv1_scale.x *= -1.0; y.uv1_offset.x = 1.0 if y.uv1_scale.x < 0 else 0.0; m.set_surface_override_material(0, y)
			else: d.rotation = Vector3(0, 0, [0.0, 0.14, -0.19].filter(func(v): return absf(v - d.rotation.z) > 0.01).pick_random())
		"chair", "shoes": d.rotate_y(randf_range(0.7, 2.4))
		"chain": O.zincir = not O.zincir; d.rotation = Vector3(0, 0, 1.25 if O.zincir else 0.0)
		_: var k: Node3D = O.dunya.n(ad + "_kapak"); k.rotation = Vector3(0.0 if absf(k.rotation.x) > 0.1 else -2.1, 0, 0)
	return true

# yukarıdan ayak sesi ya da zil; o yana dönünce ses tam arkadaki duvardan gelir
func _yanki(_test: bool) -> bool:
	var a: float = O.oyuncu.yaw + (1.0 if randf() < 0.5 else -1.0) * randf_range(1.5, 2.3); var h0: Vector3 = O.oyuncu.head; var d := {"pos": Vector3(h0.x - sin(a) * 3.4, h0.y + 2.1, h0.z - cos(a) * 3.4), "zil": randf() < 0.35, "next": 0.0, "n": 0, "dondu": false, "ses": null}; Ses.duck(0.6, 0.4, 5)
	calistir("yanki", true, func(t, _dt):
		var h: Vector3 = O.oyuncu.head; var y := Vector3(d.pos.x - h.x, 0, d.pos.z - h.z).normalized()
		if y.dot(O.oyuncu.ahead()) > 0.72 and not d.dondu:
			d.dondu = true; d.pos = Vector3(2 * h.x - d.pos.x, h.y + 0.2, 2 * h.z - d.pos.z); d.n = maxi(d.n, 5); d.next = t + 0.28
			if d.ses != null: Ses.tasi(d.ses, d.pos)
		if t >= d.next and d.n < 8:
			d.n += 1; d.next = t + (1.5 if d.zil else randf_range(0.5, 0.66))
			if d.zil and not d.dondu: d.ses = Ses.h_ring(d.pos); d.n += 2
			else: Ses.h_step(d.pos, 0.95 if d.dondu else 0.55 + d.n * 0.03)
			if not d.dondu: d.pos += Vector3(y.z * 0.35, 0, -y.x * 0.35)
		if d.n >= 8 and t > d.next + 0.3:
			if d.dondu: sus(0.05)
			return true
		return false)
	return true

# fener kesilir; yalnızca 100-160 ms'lik aralarda, her seferinde daha yakında bir sandalye
func _kirpma(test: bool) -> bool:
	var c: Dictionary = Cfg.OLAY.kirpma; var y: Vector3 = O.oyuncu.ahead(); var o: Vector3 = O.oyuncu.pos; var uzak: float = O.dunya.ray_distance(o + Vector3(0, 0.6, 0), y, 4.6) - 0.45
	if uzak < 1.7: return false
	var n: int = 2 if Ayar.d.flashReduce > 0.5 else c.windows; var ara := []; var t := 0.4
	for i in n:
		var w := randf_range(c.visible[0], c.visible[1]); var u := lerpf(minf(uzak, 4.0), 1.35, i / maxf(1.0, n - 1)); ara.append([t, t + w, u]); t += w + randf_range(c.gap[0], c.gap[1])
		if absf(O.dunya.ground_at(o.x + y.x * u, o.z + y.z * u, o.y) - o.y) > 0.06: return false
	if test: O.flash_on = true
	O.blink = {"k": 0}; Ses.click(null, 0.4, 1500); Ses.duck(0.4, 0.2, t); var d := {"son": -1}; var m: Node3D = O.dunya.n("anlik")
	calistir("kirpma", true, func(z, _dt):
		var i := -1
		for q in ara.size():
			if z >= ara[q][0] and z < ara[q][1]: i = q
		O.blink.k = 1 if i >= 0 else 0; m.visible = i >= 0
		if i >= 0 and i != d.son: d.son = i; m.position = o + y * ara[i][2]; m.rotation = Vector3(0, atan2(-y.x, -y.z) + PI + (0.25 if i % 2 else -0.2), 0); Ses.click(m.position, 0.3 + i * 0.1, 2000); Ses.creak(m.position, 0.14 + i * 0.06, 0.4)
		if z > t + 0.25: O.blink = null; m.visible = false; sus(0.1); return true
		return false)
	return true

# halat gerilir, hava çekilir, bir şey durur
func _saft() -> int:
	var p: Vector3 = O.oyuncu.pos
	for i in 2:
		if absf(p.y - O.SAFT[i]) < 0.4 and O.zone == "merdiven" and Vector2(1.55 - p.x, 1.2 - p.z).length() < Cfg.OLAY.asansor.radius: return i
	return -1
func _asansor(test: bool) -> bool:
	var i := _saft()
	if i < 0:
		if not test: return false
		i = 0
	var y: float = O.SAFT[i]; Ses.duck(0.12, 1.6, 3.4); Ses.h_shaft(null if test else Vector3(1.7, y + 1.2, 1.2)); _saft_vurdu[i] = false; var m: StandardMaterial3D = O.dunya.mal("aralik_%d" % i)
	calistir("asansor", true, func(t, _dt):
		press = minf(1.0, t / 3.2); var k := sin(clampf((t - 2.2) / 0.95, 0, 1) * PI) if t > 2.2 and t < 3.2 else 0.0; m.albedo_color = Color(0.9 * k, 0.62 * k, 0.26 * k).linear_to_srgb()
		if t > 3.22 and not _saft_vurdu[i]: _saft_vurdu[i] = true; O.oyuncu.shake(0.07, 0.4); O.toz.emit(Vector3(1.45, y + 0.15, 1.2), Vector3(-1, 0.1, 0), 40, 2); sus(0.9)
		if t > 4.2: m.albedo_color = Color.BLACK; return true
		return false)
	return true

# metal kapak, itilen kâğıt, başlayıp kesilen nefes
func _mektup(test: bool) -> bool:
	Ses.duck(0.4, 0.2, 2.4); Ses.h_letter(null if test else Vector3(0, 0.25, 0.1)); var d := {"bitti": false}; var z: Node3D = O.dunya.n("zarf")
	calistir("mektup", true, func(t, _dt):
		if t > 0.1 and t < 1.0: z.visible = true; z.position = Vector3(0.05, 0.016, lerpf(0.12, -0.36, O.smooth(clampf((t - 0.1) / 0.8, 0, 1))))
		if t > 1.95 and not d.bitti: d.bitti = true; sus(0.02)
		return t > 3.4)
	return true

# bir disk delirir, kıvılcımla durur; bulmaca bozulmasın diye sonra kendi hızına döner
func _sayac(test: bool) -> bool:
	var i: int = range(6).filter(func(q): return q + 1 != O.P.stopped).pick_random(); var w0: float = O.dunya.disk_hiz[i]; var p: Vector3 = O.dunya.n("discs_%d" % i).position; var T: float = Cfg.OLAY.sayac.spin; var d := {"vurdu": false}; Ses.duck(0.5, 0.3, T); Ses.h_disc(null if test else p)
	calistir("sayac", true, func(t, _dt):
		if t < T: O.dunya.disk_hiz[i] = signf(w0) * (absf(w0) + 70.0 * pow(t / T, 3))
		elif not d.vurdu:
			d.vurdu = true; O.dunya.disk_hiz[i] = 0.0; Ses.h_spark(null if test else p); O.isik.nisan("peep", p + Vector3(-0.15, 0, 0), p + Vector3(-4, -0.6, 0.3)); Korku.hale(p + Vector3(-0.13, 0, 0), Vector3(-1, 0, 0), 0.32); O.peep_flash = 0.12
			O.toz.emit(p, Vector3(-1, -0.4, 0), 40, 2.6); O.isik.sondur(); O.flash_cut = 0.5; O.oyuncu.shake(0.04, 0.2); sus(0.7)
			for j in isler:
				if j.id == "sayac": j.loud = false
		if t > T + 9.0: O.dunya.disk_hiz[i] = w0; return true
		return false)
	return true

# sokak camı ağarır, sıcak bir ses; tam kola uzanırken elektrik gider
func _sahteCikis(test: bool) -> bool:
	if sahte != null: return false
	if test: O.oyuncu.place(Vector3(-0.8, 1.7, 5.6), PI)
	sahte = {"cut": false, "cik": 0.0}; Ses.duck(0.25, 1, 20); Ses.h_relief(null if test else Vector3(0, 2.8, 6.7)); O.say("Sokak kapısından ışık geliyor. Dışarıda sabah olmuş gibi, kapı da aralık.", 6)
	calistir("sahteCikis", true, func(t, dt):
		if sahte == null: return true
		if sahte.cut: return false
		var bitti: bool = t > Cfg.OLAY.sahteCikis.patience or not O.in_stair(); sahte.cik = sahte.cik + dt if bitti else 0.0; parilti(maxf(0.0, 1.0 - sahte.cik) if bitti else minf(1.0, t / 1.8))
		if sahte.cik >= 1.0: parilti(0.0); sahte = null; return true
		var p: Vector3 = O.oyuncu.pos
		if t > 1.2 and absf(p.y - 1.7) < 0.3 and Vector2(p.x - 0.08, p.z - 6.7).length() < 0.75: cikis_kes()
		return false)
	return true
func cikis_kes() -> void: ## elektrik gider, birinci kat sahanlığına dönülür. İlerleme aynen kalır.
	if sahte == null or sahte.cut: return
	sahte.cut = true; Ses.unhush(); Ses.h_cut(null); O.ui.karart(1.0, 0.0); O.oyuncu.shake(0.12, 0.3); O.otomat.left = 0.0; O.frozen = 2.6; sus(0.9)
	O.later(1.9, func():
		parilti(0.0)
		sahte = null
		O.oyuncu.place(Vector3(0.2, 3.4, 1.7), 0.0)
		O.ui.karart(0.0, 1.4)
		O.say("Çıkamadın. Kendini yine birinci katta buldun. Bina seni daha bırakmıyor.", 5)
		O.kaydet(true))
func parilti(k: float) -> void:
	O.dunya.mal("sabah").albedo_color.a = 0.42 * k * (0.5 + 0.5 * Ayar.flas()); O.dunya.n("sabah").visible = k > 0.0; O.isik.sid("stair", Cfg.SOKAK_MERDIVEN * (1.0 + 2.6 * k)); O.isik.l.stair.light_color = Color("e6e8a4") if k > 0.02 else Color("b4bfd0")

# ---- Final inişi: beş korku da kurulur, hepsi sessizliğe düşer ----
const FINAL_Y := [6.4, 5.2, 4.2, 3.0, 1.95]
func final_inis() -> void:
	if not O.f("clockStopped") or O.finale >= 5 or O.finale_busy > O.time or O.oyuncu.pos.y >= FINAL_Y[O.finale] or not O.in_stair(): return
	var t := 0.0
	match O.finale:
		0:
			var q := 0.0
			for i in 16: q += lerpf(0.5, 0.09, i / 16.0); O.later(q, func(): Ses.tick(Vector3(-1.4, O.oyuncu.pos.y + 1, 5), i / 16.0))
			t = 4.0
		1: Ses.wind(Vector3(0, 6, 7), 4); t = 3.9
		2: Ses.scrape(Vector3(-1.5, 4.9, 1.4)); O.later(0.9, func(): Ses.breath(Vector3(-1.5, 4.9, 1.4))); t = 2.5
		3: Ses.crackle(Vector3(0, 1.2, 0), 3); Ses.ring(Vector3(0, 1, -1)); t = 2.8
		4: Ses.creak(Vector3(0, -2, 1), 0.6, 1.8); O.later(1.2, func(): Ses.thud(Vector3(0, -3, 1), 0.5)); O.later(1.7, func(): Ses.thud(Vector3(0, -2, 1), 0.7)); t = 2.2
	O.finale += 1; O.finale_busy = O.time + t + 1.6
	O.later(t, func():
		Ses.silence(1.5)
		O.flash_cut = 0.5
		if O.finale == 5: O.later(1.8, func(): O.say("Sesler bitti. Artık kapıya şifreyi girebilirsin.", 4)))
