extends Node
## O: oyunun ortak durumu. Kaydedilen her şey S içinde, tohumdan üretilen çözümler P içindedir.

const ROMA := ["I", "II", "III", "IV"]
const FIS := ["elektrik", "su", "havagazı"]
const SIGORTA := [
	{"n": "yeşil", "a": 6, "c": Color("2f7d43")}, {"n": "kırmızı", "a": 10, "c": Color("a32a1e")},
	{"n": "mavi", "a": 20, "c": Color("2c56a0")}, {"n": "sarı", "a": 25, "c": Color("d0a51f")}]
const TERS := ["çerçeve", "sandalye", "bardak", "takvim", "saat", "vazo"]
const BANYOLAR := ["Geliştirici", "Durdurucu", "Sabitleyici"]
const FIS_GERI := [["rE", "Elektrik fişini koridordaki sigorta kutusuna koy"], ["rS", "Su fişini mutfak dolabına koy"], ["rG", "Havagazı fişini balkondaki gaz saatine koy"]]
const TEPSI := [-5.75, -4.7, -3.65]
const MAKINE := Vector3(-6.3, 4.95, 5.35)
const SAFT := [-3.4, 3.4]
const KATLAR := [-3.4, 0.0, 3.4, 6.8]
## [kamera, bakılan yer, filmin yeri, ipucu adı]
const YERLER := [
	[Vector3(4.5, 1.6, -4.75), Vector3(4.75, 0.2, -6.7), Vector3(4.9, 0.03, -6.35), "Daire 4 mutfağının balkonu"],
	[Vector3(0.9, 8.4, -0.35), Vector3(-1.0, 7.2, -2.2), Vector3(-1.15, 6.83, -2.15), "çatıdaki tank odası"],
	[Vector3(-0.95, 0, 5.65), Vector3(1.1, -1.5, 6.4), Vector3(1.0, -1.67, 6.05), "bodruma inerken merdivenin döndüğü yer"],
	[Vector3(1.0, -1.6, -0.4), Vector3(-0.9, -3.1, -2.2), Vector3(-0.35, -3.37, -1.45), "bodrumdaki sayaç odası"],
	[Vector3(1.2, 5.1, -0.7), Vector3(-2.4, 3.6, -4.4), Vector3(-2.6, 3.43, -4.75), "Daire 6"],
	[Vector3(3.5, 1.7, -5.9), Vector3(1.4, 0.2, -5.1), Vector3(1.05, 0.03, -4.6), "Daire 4 mutfağı"]]
const PILLER := [Vector3(-4.55, 1.1, -2.2), Vector3(3.3, 0.915, -6.85), Vector3(4.35, 0.03, -6.8), Vector3(1.42, -2.44, -2.0), Vector3(-1.45, -1.225, 6.42),
	Vector3(0.9, 6.83, -2.2), Vector3(-1.45, 3.43, -0.3), Vector3(2.1, 0.03, -1.5), Vector3(-6.3, 3.43, 4.25), Vector3(-2.35, 4.2, 6.0)]
const YER := {
	"hatch": Vector3(0, -2.7, 0.5), "door": Vector3(0, 1.52, 0.1), "radiator": Vector3(-5.65, 0.55, -4.1), "radiator6": Vector3(-3.2, 3.95, -2.8), "phone": Vector3(-2.25, 0.82, -2.24),
	"phone5": Vector3(-3.3, 4.22, 0.64), "d5": Vector3(-1.6, 4.6, 1.45), "clock": Vector3(-2.25, 1.85, -2.06), "street": Vector3(0, 2.8, 6.7), "shutter": Vector3(0, 1.6, -7.3), "shutter6": Vector3(-3.6, 4.9, -2.8)}
const KONTROL := {
	1: {"p": Vector3(0, 0, -0.75), "yaw": 0.0}, 2: {"p": Vector3(0, 0, -1.6), "yaw": PI}, 3: {"p": Vector3(0.8, 1.7, 6.1), "yaw": 0.0},
	4: {"p": Vector3(-0.2, 3.4, 1.7), "yaw": 1.4}, 5: {"p": Vector3(0, 0, -3.6), "yaw": PI}}

# Düğümler: oyun.gd kurar
var oyun; var dunya; var oyuncu; var isik; var etki; var korku; var olay; var ui; var toz; var foto; var pusu; var hava; var siluet; var canavar

var S := yeni(1)
var P := {}

var state := "menu"
var modal = null ## null ya da { pad: Callable, after: Callable }
var time := 0.0
var run_time := 0.0
var session := 0.0
var street_sweep := 0.0
var tension := 0.0
var still := 0.0
var dread := 0.0
var warned := false
var pressure := 0.0
var press_armed := false
var press_tick := 0.0
var finale := 0
var finale_busy := 0.0
var flicker := 0.0
var otomat := {"left": 0.0, "relay": 0.0, "pos": Vector3(0.75, 1.2, 0.3)}
var flash_on := false
var flash_cut := 0.0
var strobe = null
var peep_flash := 0.0
var clock_shift := 0.0
var clock_target := 0.0
var clock_jump := 0.0
var chain_swing := 0.0
var zincir := false
var gust := 0.0
var shut := ""
var shut_t := 0.0
var frozen := 0.0
var knock := 0.0
var ring_t := 0.0
var blink = null ## göz kırpma sırasında { k }
var bath = null ## tepsideki kâğıt { i, t0, n }
var photo_busy := false
var kayma := 0.0
var sw := []
var brk := []
var scares := 0
var hold := {"phone": 0.0, "knock": 0.0, "valve": 0.0}
var zone := "koridor"
var _cizelge := []
var _son_adim = null

# ---- Yardımcılar ----
func f(k: String) -> bool: return bool(S.f.get(k, 0))
func has(id: String) -> bool: return id in S.notes
func later(t: float, fn: Callable) -> void: _cizelge.append({"t": time + t, "fn": fn})
func rnd(a: float, b: float) -> float: return randf_range(a, b)
func smooth(t: float) -> float: return t * t * (3.0 - 2.0 * t)
func k(hiz: float, dt: float) -> float: return 1.0 - exp(-hiz * dt)
func say(t: String, sn := 3.6) -> void: ui.say(t, sn)

func cizelge_isle() -> void:
	for i in range(_cizelge.size() - 1, -1, -1):
		if i < _cizelge.size() and _cizelge[i].t <= time:
			var q = _cizelge.pop_at(i)
			q.fn.call()

# ---- Tohumlu rastgelelik: HTML sürümüyle aynı diziyi üretir (mulberry32) ----
class Tohum:
	var s: int
	func _init(t: int) -> void: s = t & 0xFFFFFFFF
	func sayi() -> float:
		s = (s + 0x6D2B79F5) & 0xFFFFFFFF
		var t := ((s ^ (s >> 15)) * (1 | s)) & 0xFFFFFFFF
		t = ((t + (((t ^ (t >> 7)) * (61 | t)) & 0xFFFFFFFF)) & 0xFFFFFFFF) ^ t
		return float((t ^ (t >> 14)) & 0xFFFFFFFF) / 4294967296.0
	func tam(a: int, b: int) -> int: return a + int(floor(sayi() * (b - a + 1)))
	func karistir(l: Array) -> Array:
		var a := l.duplicate()
		for i in range(a.size() - 1, 0, -1):
			var j := tam(0, i); var g = a[i]; a[i] = a[j]; a[j] = g
		return a
	func rakamlar(n: int, a: int, b: int) -> Array: # hepsi farklı, tersi kendisi değil
		while true:
			var l := []; var tek := {}
			for i in n: var q := tam(a, b); l.append(q); tek[q] = 1
			if tek.size() == n: return l
		return []

func bulmaca(seed_: int) -> Dictionary:
	var r := Tohum.new(seed_)
	var yuk := ["Su motoru", "Merdiven", "Kalorifer", "Kapı otomatiği"]
	var am := r.karistir([0, 1, 2, 3]); var p := {}
	p.brk = r.rakamlar(4, 0, 3); p.water = r.rakamlar(3, 1, 9); p.stopped = r.tam(1, 6); p.loads = r.karistir(yuk)
	p.amps = {}
	for i in 4: p.amps[yuk[i]] = am[i]
	p.meters = r.karistir([1, 3, 5, 8]).map(func(d): return d * 10000 + r.tam(100, 9999))
	p.rec1 = r.rakamlar(3, 1, 6); p.roof = r.rakamlar(4, 1, 9); p.knocks = r.rakamlar(3, 1, 6)
	p.bal = [r.tam(1, 4), r.tam(1, 4), r.tam(1, 4)]
	p.line = r.karistir([1, 2, 3, 4]); p.order = r.rakamlar(4, 1, 4); p.fis = r.rakamlar(3, 1, 9); p.safe = r.karistir([0, 1, 2]); p.tutanak = r.rakamlar(4, 1, 9)
	p.ters = r.karistir([0, 0, 0, 0, 1, 1]); p.spots = r.karistir([0, 1, 2, 3, 4, 5]).slice(0, 3); p.bath = r.rakamlar(3, 4, 9)
	return p

func birlestir(l: Array, ara := "") -> String: return ara.join(l.map(func(x): return str(x)))
func tersi(l: Array) -> Array: var a := l.duplicate(); a.reverse(); return a
func kod(ad: String):
	match ad:
		"water": return birlestir(tersi(P.water))
		"gate": return birlestir(tersi(P.rec1))
		"roof": return birlestir(P.roof)
		"knocks": return birlestir(P.knocks)
		"safe": return birlestir(P.safe.map(func(i): return P.fis[i])) + str(P.stopped)
		"exit": return birlestir(tersi(P.tutanak))
		"breakers": return tersi(P.brk)
		"valves": return tersi(P.order)
func salter_sirasi() -> Array: # büyük sayıdan küçüğe
	var s := [0, 1, 2, 3]; s.sort_custom(func(a, b): return P.meters[a] > P.meters[b]); return s
func gosterge(b: Array, i: int) -> int: return [b[0] + b[1], b[1] + b[2], b[0] + b[2]][i]
func fis_sirasi() -> Array: # oyuncunun kendi toplama sırasının tersi
	return tersi(S.notes.filter(func(n): return n in ["fisE", "fisS", "fisG"]))
func fis_geri_sayisi() -> int: return FIS_GERI.filter(func(q): return f(q[0])).size()
func say_bayrak(on: String, n: int) -> int: return range(n).filter(func(i): return f(on + str(i))).size()

# ---- Elektrik ----
func powered() -> bool: return f("board2") and not f("leverUp")
func home_power() -> bool: return (f("power1") and not f("cut")) or powered()
func room_power() -> bool:
	match zone:
		"mutfak", "arka", "salon", "koridor": return home_power()
		"sayac", "tank": return powered()
		"daire5", "karanlik": return f("tersOk") and powered()
	return false
func in_stair() -> bool: return zone == "merdiven"
func echoing() -> bool: return zone in ["merdiven", "sayac", "tank"]
func lit() -> bool: return (in_stair() and otomat.left > 0) or room_power() or (not echoing() and zone != "daire6")
func ringing() -> bool: return (f("board2") and not f("rec1")) or (f("banyo") and not f("rec2"))

# ---- Durum ve kayıt ----
func yeni(seed_: int) -> Dictionary:
	return {"version": 1, "savedAt": 0, "seed": seed_, "stage": 1, "stageTime": 0.0, "runTime": 0.0, "f": {}, "notes": [], "sock": [-1, -1, -1, -1], "bal": [0, 0, 0], "turned": [], "vclosed": 0,
		"cells": 0, "battery": 1.0, "picked": [], "hints": {"1": 3, "2": 3, "3": 3, "4": 3, "5": 3}, "hinted": [], "sc": {}, "clock": 0.0, "faints": 0, "pos": null, "rev": 2, "ters": null, "bath": 0, "hz": {}}

func kayit_oku(): # geçerli kayıt ya da null
	var h: Dictionary = Ayar.oku()
	if h.get("version") != 1 or not (h.get("seed") is float) or not (h.get("stage") is float) or not (h.get("f") is Dictionary) or not (h.get("notes") is Array):
		return null
	if h.stage < 1 or h.stage > 5:
		return null
	if h.get("rev", 1) < 2: # v1.0 kaydı dört aşamalıydı: eski 4. aşama artık 5.
		h.rev = 2; h.ters = null; h.bath = 0
		if h.stage == 4:
			h.stage = 5; h.ters = [1, 1, 1, 1, 1, 1]; h.bath = 3
			for q in ["d5in", "tersOk", "ng0", "ng1", "ng2", "banyo"]: h.f[q] = 1
			var sc := {}
			for q in h.get("sc", {}): sc[q.replace("@4", "@5")] = h.sc[q]
			h.sc = sc
	var s := yeni(int(h.seed))
	for q in s: # JSON bütün sayıları ondalıklı okur: tam sayılar geri çevrilir, türü uymayan alan varsayılan kalır
		if not h.has(q) or h[q] == null: continue
		var v = h[q]; var t = s[q]
		if t is int and (v is float or v is int): s[q] = int(v)
		elif t is float and v is float: s[q] = v
		elif q == "ters" and v is Array and v.size() == 6: s[q] = v.map(func(x): return int(x))
		elif q == "pos" and v is Dictionary and v.has_all(["x", "y", "z", "yaw"]): s[q] = v
		elif t is Array and v is Array and (q in ["notes", "picked", "turned", "hinted"] or v.size() == t.size()):
			s[q] = v.map(func(x): return int(x) if x is float else x)
		elif q == "hints" and v is Dictionary:
			for w in v:
				if s.hints.has(w): s.hints[w] = int(v[w])
		elif t is Dictionary and v is Dictionary: s[q] = v
	return s

func kaydet(sessiz := false) -> void:
	if state != "play" and state != "pause":
		return
	var p: Vector3 = oyuncu.pos
	S.savedAt = Time.get_unix_time_from_system() * 1000.0; S.runTime = run_time; S.clock = clock_target
	S.pos = {"x": snappedf(p.x, 0.01), "y": snappedf(p.y, 0.01), "z": snappedf(p.z, 0.01), "yaw": snappedf(oyuncu.yaw, 0.01)}
	var veri := S.duplicate(true); veri.settings = Ayar.d.duplicate()
	var ok: bool = Ayar.yaz(veri)
	if not sessiz: ui.toast("Kayıt alındı" if ok else "Kayıt alınamadı: dosya yazılamıyor")

func kayit_sil() -> void: Ayar.yaz({"settings": Ayar.d.duplicate()}) # ilerleme silinir, ayarlar kalır

# ---- Görev akışı ----
func adim() -> Dictionary:
	for s in Gorevler.liste():
		if not s.done.call(): return s
	return Gorevler.liste().back()

func progress() -> void: ## her ilerlemeden sonra: aşama geçişi, kayıt noktası
	var now := adim()
	if now.id != _son_adim:
		var ilk = _son_adim == null; _son_adim = now.id
		if now.st > S.stage: enter_stage(now.st)
		if not ilk: kaydet()
	else: kaydet(true)

func enter_stage(n: int) -> void:
	S.stage = n; S.stageTime = 0.0; dread = 0.0; ui.show_card(n); dunya.apply_world()
	if n == 4: later(6, func(): Ses.creak(YER.d5, 0.8, 1.6); say("Birinci katta bir kapı gıcırdadı. Daire 5'in kapısı açılmış.", 5))

func set_flag(k_: String) -> void: S.f[k_] = 1; dunya.apply_world(); progress()

func jump_stage(n: int) -> void: ## debug: önceki aşamaları tamamlanmış say
	S = yeni(S.seed)
	for s in Gorevler.liste():
		if s.st < n:
			S.f.merge(s.get("force", {}), true)
			for id in s.get("notes", []):
				if not has(id): S.notes.append(id)
			if s.has("apply"): s.apply.call()
	S.stage = n; S.cells = 2; _son_adim = adim().id; dread = 0.0; pressure = 0.0; press_armed = false; finale = 0; otomat.left = 0.0; sw = []; brk = []; bath = null
	ui.close_modal(true); ui.show_card(n); dunya.apply_world(); oyuncu.place(KONTROL[n].p, KONTROL[n].yaw); kaydet()

func sifirla() -> void: ## oturumluk bütün değerleri başlangıca döndürür
	S = yeni(1); P = {}; modal = null; time = 0.0; run_time = 0.0; session = 0.0; street_sweep = 0.0; tension = 0.0; still = 0.0; dread = 0.0; warned = false; pressure = 0.0; press_armed = false; press_tick = 0.0; finale = 0; finale_busy = 0.0; flicker = 0.0
	otomat = {"left": 0.0, "relay": 0.0, "pos": Vector3(0.75, 1.2, 0.3)}; flash_on = false; flash_cut = 0.0; strobe = null; peep_flash = 0.0; clock_shift = 0.0; clock_target = 0.0; clock_jump = 0.0; chain_swing = 0.0; zincir = false; gust = 0.0; shut = ""; shut_t = 0.0
	frozen = 0.0; knock = 0.0; ring_t = 0.0; blink = null; bath = null; photo_busy = false; kayma = 0.0; sw = []; brk = []; scares = 0; hold = {"phone": 0.0, "knock": 0.0, "valve": 0.0}; zone = "koridor"; _cizelge = []; _son_adim = null
