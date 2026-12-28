extends Node
## Ses katmanı. Her oyun olayı sounds/ içinde birkaç çeşitlemeyle hazır durur (ad_0.wav, ad_1.wav...).
## ses -> boğukluk kademesi -> grup (Ortam / Oyun / Korku) -> Kisma (sessizlik) -> Master (kompresör, sınırlayıcı)
##                         \-> Yanki (oda ya da merdiven boşluğu)

const TAVAN := 28
const KADEMELER := [18000.0, 5500.0, 2200.0, 900.0, 350.0]
const GRUP := {"amb": "Ortam", "sfx": "Oyun", "scare": "Korku"}
const GRUP_SES := {"amb": 0.55, "sfx": 0.75, "scare": 1.0}

class Birim:
	var ses; var yanki; var pos = null; var kazanc := 1.0; var ref := 1.8; var rolloff := 1.0
	var oncelik := 1; var t0 := 0.0; var kisma := -1.0; var kisma_sure := 0.0; var grup := "sfx"; var dongu := false; var oluyor := false; var sizma := 1.0; var wet := 0.5; var hedef = null

class Egri: ## zaman çizelgeli kazanç
	var n := [[0.0, 1.0]]
	func deger(t: float) -> float:
		if t <= n[0][0]: return n[0][1]
		for i in range(1, n.size()):
			if t < n[i][0]: return lerpf(n[i - 1][1], n[i][1], (t - n[i - 1][0]) / maxf(n[i][0] - n[i - 1][0], 0.0001))
		return n.back()[1]
	func kur(t: float, l: Array) -> void: # l: [[süre, hedef], ...]
		var y := [[t, deger(t)]]; var u := t
		for q in l: u += q[0]; y.append([u, q[1]])
		n = y

var t := 0.0
var banka := {}
var birimler: Array[Birim] = []
var bekleyen := []
var son := {}
var donguler := {}
var sus := Egri.new()
var kis := Egri.new()
var ortam_sev := 1.0
var _ortam_hedef := 1.0
var _ortam_hiz := 1.0
var sonraki := {}
var tik_t := 0.0
var yavas := 0.0
var basladi := false
var tepe := -80.0
var _yanki: AudioEffectReverb
var _oda := 1.0 # 1 oda, 0 merdiven
var _oda_hedef := 1.0
var _yanki_sev := 0.2
var _yanki_hedef := 0.2

func _ready() -> void:
	_yollar()
	var kaz = JSON.parse_string(FileAccess.get_file_as_string("res://sounds/kazanc.json"))
	for ad in kaz:
		banka[ad] = []
		for i in kaz[ad].size():
			var s: AudioStreamWAV = load("res://sounds/%s_%d.wav" % [ad, i])
			if ad.begins_with("d_"):
				s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(s.get_length() * s.mix_rate)
			banka[ad].append([s, kaz[ad][i]])
	Ayar.degisti.connect(func(_k): karisim())
	karisim()

func _yollar() -> void:
	var ekle := func(ad: String, hedef: String) -> int:
		var i := AudioServer.bus_count; AudioServer.add_bus(i); AudioServer.set_bus_name(i, ad); AudioServer.set_bus_send(i, hedef); return i
	var c := AudioEffectCompressor.new(); c.threshold = -12; c.ratio = 12; c.attack_us = 3000; c.release_ms = 150; c.gain = 6.0; AudioServer.add_bus_effect(0, c)
	var l := AudioEffectHardLimiter.new(); l.ceiling_db = -0.9; AudioServer.add_bus_effect(0, l)
	ekle.call("Kisma", "Master")
	for g in ["Ortam", "Oyun", "Korku", "Yanki"]:
		ekle.call(g, "Kisma")
		for i in KADEMELER.size():
			var b: int = ekle.call("%s%d" % [g, i], g)
			if i > 0:
				var f := AudioEffectLowPassFilter.new(); f.cutoff_hz = KADEMELER[i]; f.resonance = 0.5; AudioServer.add_bus_effect(b, f)
	_yanki = AudioEffectReverb.new(); _yanki.dry = 0.0; _yanki.wet = 1.0; _yanki.spread = 0.8; _yanki.hipass = 0.0; _yanki.predelay_feedback = 0.0
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Yanki"), _yanki)

func _sev(bus: String, v: float) -> void: AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), linear_to_db(maxf(v, 0.00001)))

func karisim() -> void:
	_sev("Oyun", GRUP_SES.sfx); _sev("Korku", GRUP_SES.scare * Ayar.d.scarePeak)

# ---- Boğukluk: başka odadaki ses tizini kaybeder ----
func bogukluk(p) -> int:
	if p == null or O.oyuncu == null: return 0
	var h: Vector3 = O.oyuncu.head; var d := h.distance_to(p); var dy := absf(p.y - h.y)
	var duvar: bool = d > 1.2 and (dy > 2.6 or O.dunya.sight_blocked(h, p))
	var hz := clampf((1500.0 if duvar else 15000.0) * exp(-d / (11.0 if duvar else 16.0)) * (0.55 if dy > 2.3 else 1.0), 260.0, 18000.0)
	var en := 0
	for i in KADEMELER.size():
		if absf(log(KADEMELER[i] / hz)) < absf(log(KADEMELER[en] / hz)): en = i
	return en

func uzaklik(b: Birim) -> float:
	if b.pos == null or O.oyuncu == null: return 1.0
	return b.ref / (b.ref + b.rolloff * (maxf(O.oyuncu.head.distance_to(b.pos), b.ref) - b.ref))

## Tek olay. o: gain, pos, wet, ref, rolloff, prio, bus, delay, jit (hız sapması), gj (kazanç sapması), pitch
func cal(ad: String, o := {}):
	if o.get("delay", 0.0) > 0.0:
		var q := o.duplicate(); q.delay = 0.0; bekleyen.append([t + o.delay, ad, q]); return null
	var onc: int = o.get("prio", 1)
	if birimler.size() >= TAVAN:
		var kurban: Birim = null
		for b in birimler:
			if not b.oluyor and (kurban == null or b.oncelik < kurban.oncelik or (b.oncelik == kurban.oncelik and b.t0 < kurban.t0)): kurban = b
		if kurban == null or kurban.oncelik > onc: return null
		kes(kurban)
	var l: Array = banka[ad]; var i := randi() % l.size()
	if l.size() > 1 and i == son.get(ad, -1): i = (i + 1) % l.size()
	son[ad] = i
	var jit: float = o.get("jit", 0.03); var gj: float = o.get("gj", 0.0); var hiz: float = o.get("pitch", 1.0) * (1.0 + randf_range(-jit, jit))
	var b := Birim.new(); b.pos = o.get("pos"); b.t0 = t; b.oncelik = onc; b.grup = o.get("bus", "sfx"); b.ref = o.get("ref", 1.8); b.rolloff = o.get("rolloff", 1.0); b.dongu = o.get("loop", false)
	b.kazanc = o.get("gain", 1.0) * l[i][1] * (1.0 + randf_range(-gj, gj)); b.wet = o.get("wet", 0.5)
	var kad := bogukluk(b.pos)
	if b.pos != null:
		var p := AudioStreamPlayer3D.new(); p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED; p.attenuation_filter_cutoff_hz = 20500; p.max_db = 6.0; p.panning_strength = 1.4 if Ayar.d.soundMode == "kulaklik" else 0.7; p.position = b.pos; b.ses = p
	else: b.ses = AudioStreamPlayer.new()
	b.ses.stream = l[i][0]; b.ses.pitch_scale = hiz; b.ses.bus = GRUP[b.grup] + str(kad); add_child(b.ses)
	if b.wet > 0.0:
		b.yanki = AudioStreamPlayer.new(); b.yanki.stream = l[i][0]; b.yanki.pitch_scale = hiz; b.yanki.bus = "Yanki" + str(kad); add_child(b.yanki)
	_seviye(b)
	var bas: float = randf() * l[i][0].get_length() if b.dongu else 0.0
	b.ses.play(bas)
	if b.yanki: b.yanki.play(bas)
	birimler.append(b)
	return b

func _seviye(b: Birim) -> void:
	var k := b.kazanc * b.sizma
	if b.kisma >= 0.0: k *= maxf(b.kisma / maxf(b.kisma_sure, 0.001), 0.0)
	b.ses.volume_db = linear_to_db(maxf(k * uzaklik(b), 0.00001))
	if b.yanki: b.yanki.volume_db = linear_to_db(maxf(k * b.wet, 0.00001))

func kes(b, sure := 0.02) -> void:
	if b == null or b.oluyor: return
	b.oluyor = true; b.kisma = sure; b.kisma_sure = sure

func _birak(b: Birim) -> void:
	b.ses.queue_free()
	if b.yanki: b.yanki.queue_free()

func tasi(b, p: Vector3) -> void:
	if b and is_instance_valid(b.ses) and b.pos != null: b.pos = p; b.ses.position = p

func _process(dt: float) -> void:
	t += dt
	for i in range(bekleyen.size() - 1, -1, -1):
		if bekleyen[i][0] <= t: var q = bekleyen.pop_at(i); cal(q[1], q[2])
	for i in range(birimler.size() - 1, -1, -1):
		var b := birimler[i]
		if b.kisma >= 0.0: b.kisma -= dt
		if (b.oluyor and b.kisma <= 0.0) or (not b.ses.playing and t - b.t0 > 0.1): _birak(b); birimler.remove_at(i); continue
		if b.hedef != null: tasi(b, b.pos.move_toward(b.hedef, dt * 2.6))
		_seviye(b)
	var sp := 1.25 if Ayar.d.soundMode == "hoparlor" else 1.0
	ortam_sev = move_toward(ortam_sev, _ortam_hedef, dt * _ortam_hiz)
	_sev("Ortam", GRUP_SES.amb * ortam_sev * Ayar.d.ambience * sp * kis.deger(t))
	_sev("Kisma", sus.deger(t) * 0.8 * Ayar.d.master)
	var a := 1.0 - exp(-4.0 * dt); _oda = lerpf(_oda, _oda_hedef, a); _yanki_sev = lerpf(_yanki_sev, _yanki_hedef, a)
	_yanki.room_size = lerpf(0.78, 0.25, _oda); _yanki.damping = lerpf(0.62, 0.85, _oda); _yanki.predelay_msec = lerpf(28.0, 8.0, _oda); _sev("Yanki", _yanki_sev)
	tepe = maxf(AudioServer.get_bus_peak_volume_left_db(0, 0), AudioServer.get_bus_peak_volume_right_db(0, 0))

# ---- Sessizlik ----
func duck(sev := 0.55, sn := 0.2, tut := 1.6) -> void: kis.kur(t, [[sn, sev], [tut, sev], [1.2, 1.0]])
func duck_after(sn: float) -> void: kis.kur(t, [[sn, kis.deger(t)], [0.012, 0.0], [1.4, 0.0], [1.4, 1.0]])
func silence(sn: float) -> void: ## mutlak boşluk
	sus.kur(t, [[0.03, 0.0], [sn, 0.0], [2.6, 1.0]]); bekleyen.clear()
	for b in birimler:
		if not b.dongu: kes(b, 0.03)
func unhush() -> void: sus.kur(t, [[0.008, 1.0]])
func ambience(sev: float, sn: float) -> void: _ortam_hedef = sev; _ortam_hiz = absf(sev - ortam_sev) / maxf(sn, 0.01)

# ---- Bina nefesi ----
func start_ambience() -> void:
	if basladi: return
	basladi = true
	for q in [["d_govde", null, 0.5], ["d_ruzgar", null, 0.5], ["d_sayac", Vector3(1.5, 1.9, 1), 0.4], ["d_petek", Vector3(-5.65, 0.5, -4.1), 0.5], ["d_kapi", Vector3(0, 0.15, 0.15), 0.45], ["d_mazgal", Vector3(0, -2.7, 0.1), 0.9], ["d_gerilim", null, 1.0]]:
		var b: Birim = cal(q[0], {"bus": "amb", "prio": 9, "loop": true, "pos": q[1], "wet": 0.12, "ref": 1.5, "rolloff": 1.3, "jit": 0.02}); b.sizma = 0.0; donguler[q[0]] = {"b": b, "sev": q[2], "hedef": 0.0}
	sonraki = {"pipe": 6.0, "water": 16.0, "far": 26.0, "creak": 14.0, "settle": 20.0}

func update_ambience(dt: float, w: Dictionary) -> void:
	if not basladi: return
	yavas -= dt
	if yavas <= 0.0: # saniyede dört kez: uzaklık, duvar ve bölge
		yavas = 0.25; var sp := 0.7 if Ayar.d.soundMode == "hoparlor" else 1.0; var dis: bool = w.zone == "balkon"
		_oda_hedef = 0.0 if w.stair else 1.0; _yanki_hedef = (0.55 if w.stair else 0.03 if dis else 0.2) * sp
		var sev := {"d_govde": 0.34 + w.tension * 0.4 + (0.15 if w.stair else 0.0), "d_ruzgar": (0.95 if dis else 0.5 if w.zone in ["tank", "daire6"] else 0.24) + w.tension * 0.14, "d_sayac": 0.5 if w.power else 0.22,
			"d_petek": 0.5 + w.tension * 0.2 if w.pipes else 0.0, "d_kapi": 0.32 + w.tension * 0.25, "d_mazgal": 0.8 + w.tension * 0.3, "d_gerilim": 0.05 + 0.5 * pow(w.gerilim, 1.4)}
		tasi(donguler.d_petek.b, Vector3(-3.2, 3.95, -2.8) if O.oyuncu.pos.y > 2.5 else Vector3(-5.65, 0.5, -4.1))
		for a in donguler:
			var q = donguler[a]; q.hedef = sev[a] * q.sev
			var kad: int = bogukluk(q.b.pos) if q.b.pos != null else ((0 if dis else 3) if a == "d_ruzgar" else 2 if a == "d_gerilim" else 4)
			var yol := "Ortam%d" % kad
			if q.b.ses.bus != yol: q.b.ses.bus = yol
	for a in donguler: donguler[a].b.sizma = lerpf(donguler[a].b.sizma, donguler[a].hedef, 1.0 - exp(-2.0 * dt))
	tik_t += dt
	if tik_t >= 1.0: tik_t = fmod(tik_t, 1.0); clock_tick(w.clock)
	for a in sonraki:
		sonraki[a] -= dt
		if sonraki[a] > 0.0: continue
		var acele: float = 1.0 - w.tension * 0.45; var p: Vector3 = O.oyuncu.pos; var yakin := p + Vector3(randf_range(-4, 4), randf_range(2, 4), randf_range(-4, 4))
		match a:
			"pipe":
				if w.pipes: pipe()
				sonraki[a] = randf_range(9, 21) * acele
			"water":
				if w.pipes: water()
				sonraki[a] = randf_range(30, 60)
			"far":
				if randf() < 0.5: ferry()
				else: car()
				sonraki[a] = randf_range(45, 85)
			"creak": creak(yakin, 0.13, randf_range(0.5, 1)); sonraki[a] = randf_range(18, 42) * acele
			"settle": cal("oturma", {"bus": "amb", "pos": yakin, "gain": 0.22, "wet": 0.9, "prio": 0}); sonraki[a] = randf_range(25, 60) * acele

func clock_tick(p) -> void: cal("saat", {"bus": "amb", "pos": p, "gain": 0.34, "wet": 0.25, "prio": 0, "jit": 0.015, "gj": 0.1})
func pipe() -> void:
	var p := Vector3(-5.6 if randf() < 0.5 else 1.4, O.oyuncu.pos.y + randf_range(-1, 2.5), randf_range(-5, 3)); var d := 0.0
	for i in 1 + int(randf_range(1, 4)): cal("boru", {"bus": "amb", "pos": p, "gain": randf_range(0.2, 0.42), "delay": d, "prio": 0, "wet": 0.8}); d += randf_range(0.13, 0.55)
func water() -> void: _alt("borudan su sesi"); cal("su", {"bus": "amb", "pos": Vector3(1.2, O.oyuncu.pos.y + 1.5, -6), "gain": 0.3, "prio": 0})
func ferry() -> void: _alt("uzakta vapur düdüğü"); cal("vapur", {"bus": "amb", "gain": 0.11, "prio": 0, "wet": 1.0})
func car() -> void: O.street_sweep = 1.0; cal("araba", {"bus": "amb", "pos": Vector3(-10, 2, -4), "ref": 5.0, "gain": 0.5, "prio": 0, "wet": 0.25})

func _alt(y: String, p = null) -> void:
	if O.ui: O.ui.caption(y, p)
func _yakin(on: String, d: float, l: Array) -> String: # hazır sürelerden en yakını
	var en = l[0]
	for q in l:
		if absf(q - d) < absf(en - d): en = q
	return "%s_%d" % [on, roundi(en * 100)]

# ---- Oyun sesleri ----
func step(tur: String, guc := 1.0) -> void:
	var tas := tur == "tas"; cal("adim_" + tur, {"gain": (0.34 if tas else 0.33) * guc, "gj": 0.06, "wet": 0.75 if tas else 0.3})
	if not tas and randf() < 0.08: creak(null, 0.09, 0.4)
func click(p, g := 0.5, hz := 2400.0) -> void:
	if hz >= 2700: cal("tik_metal", {"pos": p, "gain": g, "wet": 0.35})
	elif hz < 1150: cal("tik_agir", {"pos": p, "gain": g, "wet": 0.35})
	else: cal("tik_orta", {"pos": p, "gain": g, "wet": 0.35, "pitch": 0.8 + hz / 9000.0})
func ot(p, ac: bool) -> void: _alt("otomatın çıtı", p); cal("otomat_ac" if ac else "otomat_kapa", {"pos": p, "gain": 0.75 if ac else 0.95, "wet": 0.95, "ref": 2.4, "prio": 2})
func relay(p) -> void: cal("role", {"pos": p, "gain": 0.13, "prio": 0})
func creak(p, g := 0.3, sn := 1.0) -> void: _alt("gıcırtı", p); cal(_yakin("gicirti", sn, [0.4, 0.5, 0.6, 1.0, 1.4, 1.6, 1.8]), {"pos": p, "gain": g * 1.1, "wet": 0.55})
func lock(p) -> void: cal("kilit", {"pos": p, "gain": 0.75, "prio": 2})
func thud(p, g := 0.7) -> void: _alt("boğuk darbe", p); cal("darbe", {"pos": p, "gain": g * 1.05, "wet": 0.7, "prio": 2})
func ring(p) -> void:
	_alt("telefon çalıyor", p)
	for d in [0.0, 1.35]: cal("zil", {"pos": p, "ref": 4.0, "rolloff": 0.9, "gain": 0.5 if d > 0 else 0.55, "delay": d, "wet": 0.7, "prio": 3, "jit": 0.008})
func pulses(n: int, d: float) -> void:
	_alt("çevir tıkları")
	for i in n: cal("cevir", {"gain": 0.7, "delay": d + i * 0.34, "wet": 0.1, "prio": 3})
func knocks(p, n: int, d := 0.0) -> void:
	_alt("boru vuruşları", p)
	for i in n: cal("boru_vurus", {"pos": p, "ref": 3.0, "gain": 0.85, "delay": d + i * 0.62, "prio": 3, "wet": 0.6, "jit": 0.015})
func murmur(sn: float) -> void: _alt("anlaşılmaz konuşma"); cal(_yakin("mirilti", sn, [2.2, 2.6, 3.0, 3.6, 4.0]), {"gain": 0.42, "wet": 0.12, "prio": 3, "jit": 0.02})
func paper() -> void: cal("kagit", {"gain": 0.38, "wet": 0.2})

# ---- Gerici sesler (tools/sfx/gerilim.py üretir) ----
func kalp(g: float) -> void: cal("kalp", {"gain": g, "wet": 0.05, "prio": 1, "jit": 0.02})
func fisilti(p) -> void: _alt("fısıltı", p); cal("fisilti", {"pos": p, "ref": 1.2, "gain": 0.26, "wet": 0.35, "prio": 2, "jit": 0.05})
func tirnak(p) -> void: _alt("duvarda tırnak sesi", p); cal("tirnak", {"pos": p, "ref": 1.4, "gain": 0.5, "wet": 0.4, "prio": 2, "jit": 0.08})
func surukleme(p) -> void: _alt("sürüklenen bir şey", p); cal("surukleme", {"pos": p, "ref": 2.4, "gain": 0.62, "wet": 0.6, "prio": 2, "jit": 0.06})
func inilti(p) -> void: _alt("metal iniltisi", p); cal("inilti", {"pos": p, "ref": 3.0, "gain": 0.42, "wet": 0.9, "prio": 2, "jit": 0.08})
func yayli(g: float) -> void: cal("yayli", {"gain": g, "wet": 0.7, "prio": 2, "jit": 0.04})
func kutu(p) -> void: _alt("uzakta müzik kutusu", p); cal("kutu", {"pos": p, "ref": 2.0, "gain": 0.3, "wet": 0.9, "prio": 2, "jit": 0.01})
func hirilti(p) -> void: _alt("arkada hırıltı", p); cal("hirilti", {"bus": "scare", "pos": p, "ref": 2.4, "gain": 0.6, "wet": 0.5, "prio": 4, "jit": 0.06})
func surunme(p) -> void: _alt("yerde sürünme", p); cal("surunme", {"bus": "scare", "pos": p, "ref": 2.4, "gain": 0.8, "wet": 0.5, "prio": 3, "jit": 0.08})
func kosma(a: Vector3, b: Vector3) -> void: # tavanda bir uçtan öbür uca
	_alt("üst katta koşan ayaklar", a); var s = cal("kosma", {"pos": a, "ref": 2.4, "gain": 0.75, "wet": 0.5, "prio": 2, "jit": 0.08})
	if s: s.hedef = b

# ---- Beş korku ve kurulumları ----
func boom(p, g: float) -> void:
	_alt("metalik gümleme", p); cal("sBoom_p0", {"bus": "scare", "prio": 5, "pos": p, "ref": 4.5, "gain": g * 0.8, "wet": 0.95}); cal("sBoom_p1", {"bus": "scare", "prio": 5, "pos": p, "ref": 4.0, "gain": g * 0.5, "delay": 0.62 + randf() * 0.12, "wet": 0.9})
func scrape(p) -> void: _alt("kilitte sürtünme", p); cal("sScrape", {"bus": "scare", "prio": 3, "pos": p, "gain": 0.5, "wet": 0.35})
func breath(p) -> void: _alt("kesik nefes", p); cal("sBreath", {"bus": "scare", "prio": 3, "pos": p, "gain": 0.44, "wet": 0.12})
func chain_flash(p, g: float) -> void:
	_alt("zincir şakırtısı", p); cal("sChainFlash_p0", {"bus": "scare", "prio": 5, "pos": p, "ref": 2.6, "gain": g * 0.75, "wet": 0.2, "jit": 0.02}); cal("sChainFlash_p1", {"bus": "scare", "prio": 6, "pos": p, "ref": 3.4, "gain": g, "delay": 0.06, "wet": 0.06, "jit": 0.02}); duck_after(0.2)
func wind(p, sn: float): _alt("rüzgar yükseliyor", p); return cal(_yakin("sWind", sn, [3.0, 3.75, 4.0, 4.5, 5.0, 6.0]), {"bus": "scare", "prio": 4, "pos": p, "ref": 3.0, "gain": 0.7, "wet": 0.45, "jit": 0.01})
func slam(p, g: float, d := 0.0) -> void: _alt("panjur çarpması", p); cal("sSlam_b" if d > 0 else "sSlam_a", {"bus": "scare", "prio": 5, "pos": p, "ref": 4.5, "gain": g * 0.85, "delay": d, "wet": 0.75})
func glass(p, d := 0.0) -> void: _alt("cam çatlaması", p); cal("sGlass", {"bus": "scare", "prio": 4, "pos": p, "ref": 3.0, "gain": 0.42, "delay": d, "wet": 0.5})
func tick(p, k: float) -> void:
	_alt("petek vuruyor", p)
	if randf() < 0.12 and k > 0.2 and k < 0.9: k *= 0.5
	cal("sTick_%d" % (roundi(k * 5) * 2), {"bus": "scare", "prio": 2, "pos": p, "ref": 2.6, "gain": (0.3 + k * 0.5) * randf_range(0.78, 1.1), "wet": 0.45, "delay": randf() * 0.035, "jit": 0.07})
func steam(p, g: float, hz := 1400) -> void:
	_alt("buhar patlaması", p); cal("sSteam_%d_p0" % hz, {"bus": "scare", "prio": 5, "pos": p, "ref": 4.5, "gain": g * 0.85, "wet": 0.55}); cal("sSteam_%d_p1" % hz, {"bus": "scare", "prio": 4, "pos": p, "ref": 4.0, "gain": 0.36, "delay": 0.24, "wet": 0.85})
func crackle(p, sn: float): _alt("hat cızırtısı", p); return cal(_yakin("sCrackle", sn, [1.6, 2.0, 3.0, 4.5]), {"bus": "scare", "prio": 3, "pos": p, "gain": 0.55, "wet": 0.08})
func bell(p, g: float) -> void: _alt("sağır edici zil", p); cal("sBell_p0", {"bus": "scare", "prio": 6, "pos": p, "ref": 4.5, "gain": g * 0.95, "wet": 0.35, "jit": 0.02}); cal("sBell_p1", {"bus": "scare", "prio": 4, "pos": p, "ref": 3.0, "gain": 0.3, "delay": 0.35, "wet": 0.6})

# ---- Ek korku sesleri ----
func h_step(p, g := 0.7): _alt("ayak sesi", p); return cal("hStep", {"bus": "scare", "prio": 3, "pos": p, "ref": 2.6, "gain": g, "gj": 0.06, "wet": 0.85})
func h_ring(p): _alt("zil", p); return cal("hRing", {"bus": "scare", "prio": 3, "pos": p, "ref": 3.0, "gain": 0.4, "wet": 0.8, "jit": 0.01})
func h_shaft(p) -> void: _alt("halat gıcırtısı", p); cal("hShaft", {"bus": "scare", "prio": 4, "pos": p, "ref": 3.0, "gain": 0.8, "wet": 0.9, "jit": 0.0})
func h_letter(p) -> void: _alt("metal kapak, itilen kâğıt", p); cal("hLetter_p0", {"bus": "scare", "prio": 3, "pos": p, "ref": 2.4, "gain": 0.7, "wet": 0.45}); cal("hLetter_p1", {"bus": "scare", "prio": 3, "pos": p, "ref": 2.0, "gain": 0.5, "delay": 1.5, "wet": 0.1})
func h_disc(p) -> void: _alt("hızlanan disk", p); cal("hDisc", {"bus": "scare", "prio": 4, "pos": p, "ref": 2.4, "gain": 0.75, "wet": 0.5, "jit": 0.01})
func h_spark(p) -> void: _alt("kıvılcım", p); cal("hSpark", {"bus": "scare", "prio": 5, "pos": p, "ref": 3.2, "gain": 0.9, "wet": 0.6})
func h_relief(p) -> void: _alt("sıcak bir uğultu", p); cal("hRelief", {"bus": "scare", "prio": 4, "pos": p, "ref": 5.0, "gain": 0.5, "wet": 0.8, "jit": 0.002})
func h_cut(p) -> void: _alt("elektrik kesildi", p); cal("hCut", {"bus": "scare", "prio": 6, "pos": p, "ref": 4.0, "gain": 1.0, "wet": 0.7})

func sifirla() -> void:
	for b in birimler: _birak(b)
	birimler.clear(); bekleyen.clear(); donguler.clear(); basladi = false; sus = Egri.new(); kis = Egri.new(); ortam_sev = 1.0; _ortam_hedef = 1.0; t = 0.0
