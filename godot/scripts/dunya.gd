class_name Dunya
extends Node
## Bina: kapılar, eşyalar, çarpışma ve dünyanın bayraklara göre kurulması.
## Çarpışma kutuları bina.tscn içindeki "Carpisma" düğümünden okunur; editörden taşınıp eklenebilir.

class Kapi:
	var g: Node3D; var closed: float; var open: float; var v: float; var t: float; var speed: float; var w: float; var col = null
	func _init(g_: Node3D, a: Array, col_) -> void: g = g_; closed = a[0]; open = a[1]; v = a[2]; t = v; speed = a[3]; w = a[4]; col = col_; apply()
	func apply() -> void:
		g.rotation = Vector3(0, lerpf(closed, open, O.smooth(clampf(v, 0, 1))), 0)
		if col: col.on = v < 0.35
	func ayarla(t_: float, hiz := 0.0) -> void:
		t = t_
		if hiz > 0.0: speed = hiz
	func ilerlet(dt: float) -> bool:
		if v == t: return false
		v = move_toward(v, t, speed * dt); apply(); return true
	func kol() -> Vector3: return g.to_global(Vector3(w - 0.12, 1.02, 0))

class Kutu:
	var a: Vector3; var b: Vector3; var on: bool; var sert: bool

## [kapalı açı, açık açı, başlangıç, hız, genişlik]
const KAPILAR := {
	"main": [0.0, 1.68, 0.0, 0.75, 0.9], "salon": [-PI / 2, -PI * 0.97, 0.8, 1.3, 0.92], "hatch": [0.0, -2.0, 0.0, 6.0, 0.0], "shutL": [0.0, 1.95, 0.82, 1.0, 0.0], "shutR": [0.0, -1.95, 0.7, 1.0, 0.0],
	"kitchen": [-PI / 2, -0.06, 0.0, 1.2, 0.9], "balcony": [-PI / 2, -PI * 0.96, 0.0, 1.2, 0.8], "back": [-PI / 2, -0.06, 0.0, 0.9, 0.9], "meter": [0.0, 1.62, 0.0, 0.9, 0.8], "d6": [0.0, 1.62, 0.0, 0.8, 0.9], "roof": [0.0, 1.62, 0.0, 0.7, 0.9],
	"gate": [0.0, 1.45, 0.0, 0.6, 0.0], "shutL2": [-PI / 2, -PI, 0.8, 1.0, 0.0], "shutR2": [PI / 2, PI, 0.7, 1.0, 0.0], "d5": [-PI / 2, -PI * 0.96, 0.0, 0.5, 0.9], "dark": [0.0, -1.62, 0.0, 0.8, 0.9]}
const EGIM := 1.7 / 2.8

var bina: Node3D
var _ad := {}
var kutular: Array[Kutu] = []
var ozel := {} ## adlı çarpışma kutuları
var kapi := {}
var zeminler := []
var disk_hiz := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var igne_hedef := [0.0, 0.0, 0.0]
var don := {} ## vana çarkları: hedef açı
var tur := {}
var vana := {"fly": false, "vel": Vector3.ZERO, "floor": 0.0, "donus": Vector3.ZERO}
var ahize := 0.0
var ahize5 := 0.0
var bozulma := []

func n(ad: String): return _ad[ad]
func ns(on: String, adet: int) -> Array: return range(adet).map(func(i): return _ad["%s_%d" % [on, i]])

func kur(b: Node3D) -> void:
	bina = b; _topla(b)
	for c in b.get_node("Carpisma").get_children():
		if not (c is CollisionShape3D) or not (c.shape is BoxShape3D): continue
		var q := Kutu.new(); var y: Vector3 = c.shape.size / 2.0; q.a = c.global_position - y; q.b = c.global_position + y; q.on = not c.disabled; q.sert = c.get_meta("sert", c.shape.size.y >= 1.95); kutular.append(q)
		if String(c.name).begins_with("c_"): ozel[String(c.name).substr(2)] = q
	for a in KAPILAR: kapi[a] = Kapi.new(n("kapi_" + a), KAPILAR[a], ozel.get("kapi_" + a))
	for a in ["lens", "halo", "sabah", "aralik_0", "aralik_1", "calendar", "sock_0", "sock_1", "sock_2", "sock_3", "photos_0", "photos_1", "photos_2"]: # çalışırken değişen malzemeler paylaşılmasın
		var m: MeshInstance3D = n(a); m.set_surface_override_material(0, m.get_active_material(0).duplicate())
	n("halo").get_active_material(0).cull_mode = BaseMaterial3D.CULL_DISABLED
	var z := func(x0, x1, z0, z1, y, e): zeminler.append([x0, x1, z0, z1, y, e])
	for q in [[-7, -1.6, 0.25, 7, 3.4], [-6, 5.3, -7.2, 0.25, 0.0], [-1.7, 1.7, -3.7, 0.25, -3.4], [-3.5, 1.7, -5.3, 0.25, 3.4], [-1.7, 1.7, -3.7, 0.25, 6.8]]: z.call(q[0], q[1], q[2], q[3], q[4], 0.0)
	for y in O.KATLAR: z.call(-1.7, 1.7, 0.25, 2.6, y, 0.0)
	for y in [-1.7, 1.7, 5.1]: z.call(-1.7, 1.7, 5.4, 6.9, y, 0.0)
	for y in [-3.4, 0.0, 3.4]: z.call(-1.7, 0.0, 2.6, 5.4, y, EGIM); z.call(0.0, 1.7, 2.6, 5.4, y + 3.4, -EGIM)
	_bozulma_kur()

func _topla(d: Node) -> void:
	if d is Node3D and not _ad.has(String(d.name)): _ad[String(d.name)] = d
	for c in d.get_children(): _topla(c)

func mal(ad: String) -> StandardMaterial3D: return n(ad).get_active_material(0)

# ---- Çarpışma, zemin, görüş ----
func ground_at(x: float, z: float, y: float) -> float:
	var en := -INF
	for f in zeminler:
		if x >= f[0] and x <= f[1] and z >= f[2] and z <= f[3]:
			var h: float = f[4] + (z - 2.6) * f[5]
			if h <= y + Cfg.BASAMAK and h > en: en = h
	return en if en > -INF else y

func hits(x: float, y: float, z: float) -> bool:
	var r := Cfg.YARICAP
	for c in kutular:
		if c.on and x + r > c.a.x and x - r < c.b.x and z + r > c.a.z and z - r < c.b.z and y + Cfg.BOY > c.a.y and y + 0.4 < c.b.y: return true
	return false

func _kesis(c: Kutu, o: Vector3, d: Vector3, uzak: float) -> float: # kutuya giriş uzaklığı, yoksa -1
	var t0 := 0.0; var t1 := uzak
	for e in 3:
		if absf(d[e]) < 0.000001:
			if o[e] < c.a[e] or o[e] > c.b[e]: return -1.0
		else:
			var u := (c.a[e] - o[e]) / d[e]; var v := (c.b[e] - o[e]) / d[e]
			t0 = maxf(t0, minf(u, v)); t1 = minf(t1, maxf(u, v))
			if t0 > t1: return -1.0
	return t0

func sight_blocked(a: Vector3, b: Vector3, haric = null) -> bool:
	for c in kutular:
		if c.on and c.sert and c != haric and _kesis(c, a, b - a, 0.94) >= 0.0: return true
	return false

func ray_distance(o: Vector3, d: Vector3, uzak: float) -> float:
	var en := uzak
	for c in kutular:
		if c.on:
			var t := _kesis(c, o, d, en)
			if t > 0.0: en = t
	return en

func ajar(a: String) -> bool: return kapi[a].v > 0.0

# ---- Tohuma bağlı levhalar ----
func build_run() -> void:
	_levha("yazi_su", "00" + O.birlestir(O.P.water), 0.3, 0.12, "e6e2d2", 0.7)
	for i in 4:
		_levha("yazi_sayac_%d" % i, str(O.P.meters[i]), 0.21, 0.08, "e6e2d2", 0.7); _levha("yazi_yuk_%d" % i, O.P.loads[i], 0.36, 0.07, "cbbf9c", 0.62); _levha("yazi_vana_%d" % i, "VANA %d" % O.P.line[i], 0.17, 0.07, "d8d0b6", 0.7)

func _levha(ad: String, yazi: String, w: float, h: float, zemin: String, oran: float) -> void:
	var m: MeshInstance3D = n(ad); var s := StandardMaterial3D.new(); s.albedo_color = Color(zemin); s.roughness = 0.8; m.set_surface_override_material(0, s)
	var l: Label3D = m.get_node_or_null("Yazi")
	if l == null: l = Label3D.new(); l.name = "Yazi"; m.add_child(l)
	l.text = yazi; l.font_size = 64; l.outline_size = 0; l.modulate = Color("1d1710"); l.shaded = true; l.double_sided = false; l.position = Vector3(0, 0, 0.002); l.alpha_cut = Label3D.ALPHA_CUT_OPAQUE_PREPASS
	var f := ThemeDB.fallback_font; var g := f.get_string_size(yazi, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x
	l.pixel_size = minf(h * oran / 64.0, w * 0.92 / maxf(g, 1.0))

# ---- Dünyayı bayraklara göre kur ----
func apply_world() -> void:
	if O.P.is_empty(): return
	var S: Dictionary = O.S; var P: Dictionary = O.P
	for i in 4:
		n("brk_%d" % i).position.y = 1.52 if O.f("fisE") or i in O.brk else 1.47
		n("fuses_%d" % i).visible = not O.f("fu%d" % i); mal("sock_%d" % i).albedo_color = Color("050505") if S.sock[i] < 0 else O.SIGORTA[S.sock[i]].c
		n("sw_%d" % i).rotation = Vector3(-0.5 if O.f("board2") or i in O.sw else 0.5, 0, 0)
	for i in 6: disk_hiz[i] = 0.0 if i + 1 == P.stopped else [-1.3, -0.8, 1.9, -2.2, -1.6, 0.9][i]
	n("lever").rotation = Vector3(0, 0, 2.4 if O.f("board1") and not O.f("leverUp") else 0.0); n("handle").visible = not O.f("handle"); n("d6key").visible = not O.f("d6key")
	for i in 3: igne_hedef[i] = 2.1 - O.gosterge(S.bal, i) * 0.525; n("needles_%d_mark" % i).rotation = Vector3(0, 0, 2.1 - O.gosterge(P.bal, i) * 0.525)
	n("crack").visible = O.f("crackA"); n("crack2").visible = O.f("crackB")
	if O.f("hatch"): kapi.hatch.t = 1.0
	if O.f("gateOpen"): kapi.gate.t = 1.0
	mal("calendar").albedo_texture = load("res://textures/calendar%d.webp" % S.stage)
	for id in Notlar.LISTE:
		if Notlar.LISTE[id].has("at"): n("not_" + id).visible = Notlar.acik(id)
	for i in O.PILLER.size(): n("cells_%d" % i).visible = not (i in S.picked)
	if S.ters == null: S.ters = P.ters.duplicate()
	for i in 3:
		var m: Node3D = n("negs_%d" % i); m.position = O.YERLER[P.spots[i]][2]; m.rotation = Vector3(-PI / 2, 0, i * 0.9 + 0.3); m.visible = S.stage == 4 and O.f("tersOk") and not O.f("ng%d" % i)
	if S.stage >= 4 and kapi.d5.t == 0.0 and not O.f("d5in"): kapi.d5.ayarla(0.2, 0.12)

# ---- Kare başına eşya hareketi ----
func ilerlet(dt: float) -> void:
	for a in kapi: kapi[a].ilerlet(dt)
	if not O.korku.liste[2].building: O.gust = lerpf(O.gust, 0.0, O.k(3, dt))
	var gu: float = O.gust; O.shut_t = maxf(0.0, O.shut_t - dt); var tm: float = O.time
	for q in [["A", "shutL", "shutR", 1.6, -1.4], ["B", "shutL2", "shutR2", -2.9, 2.85]]:
		if O.shut == q[0] and O.shut_t > 0.0: continue
		var o := 1.1 + gu * 5.0
		kapi[q[1]].g.rotation = Vector3(0, q[3] + sin(tm * o) * (0.05 + gu * 0.28), 0); kapi[q[2]].g.rotation = Vector3(0, q[4] + sin(tm * o * 1.15 + 1.0) * (0.05 + gu * 0.3), 0)
	for i in 3: n("laundry_%d" % i).rotation = Vector3(sin(tm * (0.9 + gu * 4.0) + i) * (0.05 + gu * 0.5) + gu * 0.35, 0, 0)
	if O.chain_swing > 0.0: O.chain_swing -= dt * 0.7; n("chain").rotation = Vector3(0, 0, (1.25 if O.zincir else 0.0) + sin(tm * 17.0) * 0.6 * maxf(0.0, O.chain_swing))
	var e9 := O.k(9, dt); var a4: Node3D = n("handset"); var a5: Node3D = n("handset5")
	a4.position.y += ((0.36 if ahize > 0 else 0.145) - a4.position.y) * e9; a4.rotation = Vector3(0, 0, lerpf(a4.rotation.z, 0.8 if ahize > 0 else 0.0, e9)); a5.position.y += ((0.36 if ahize5 > 0 else 0.145) - a5.position.y) * e9
	if O.S.get("ters") != null:
		for i in 6:
			var g: Node3D = n("ters_%d" % i); var x: bool = i in [1, 2, 5]; var aci: float = g.get_meta("aci", 0.0); aci += ((PI if O.S.ters[i] else 0.0) - aci) * O.k(7, dt); g.set_meta("aci", aci); g.rotation = Vector3(aci, 0, 0) if x else Vector3(0, 0, aci)
	for ad in don:
		var w: Node3D = n(ad); var q: Array = don[ad]; q[1] += (q[0] - q[1]) * O.k(6, dt); w.rotation = Vector3(0, 0, q[1])
	for i in 3: var g: Node3D = n("needles_%d_n" % i); var z: float = g.get_meta("aci", igne_hedef[i]); z += (igne_hedef[i] + sin(tm * 11.0) * 0.012 - z) * O.k(4, dt); g.set_meta("aci", z); g.rotation = Vector3(0, 0, z)
	for i in 6: n("discs_%d" % i).rotate_y(disk_hiz[i] * dt)
	if not (O.state != "menu" and O.f("clockStopped")): n("timerHand").rotate_x(dt * 0.6)
	if vana.fly:
		var v: Node3D = n("valve"); var u: float = vana.floor + 0.045; vana.vel.y -= 9.8 * dt; v.position += vana.vel * dt; vana.donus += Vector3(14, 0, 9) * dt; v.rotation = vana.donus
		if v.position.y < u:
			v.position.y = u
			if absf(vana.vel.y) > 0.8: Ses.click(v.position, 0.5, 2100)
			vana.vel *= Vector3(0.55, -0.42, 0.55)
			if absf(vana.vel.y) < 0.35: vana.fly = false
	O.clock_shift += (O.clock_target - O.clock_shift) * O.k(20, dt); var dk: float = 197.0 - O.run_time / 60.0 + O.clock_shift # saat geriye işler
	n("mHand").rotation = Vector3(0, 0, fmod(dk / 60.0, 1.0) * TAU); n("hHand").rotation = Vector3(0, 0, fmod(dk / 720.0, 1.0) * TAU); n("sHand").rotation = Vector3(0, 0, -floorf(fmod(O.run_time, 60.0)) / 60.0 * TAU)
	if O.clock_jump > 0.0: O.clock_jump = maxf(0.0, O.clock_jump - dt * 2.2); var c: Node3D = n("clock"); c.rotation = Vector3(0, 0, sin(O.clock_jump * 40.0) * 0.16 * O.clock_jump); c.position.z = -2.03 - 0.05 * O.clock_jump
	O.toz.ilerlet(dt)

func cevir(ad: String, aci: float) -> void:
	if not don.has(ad): don[ad] = [0.0, 0.0]
	don[ad][0] += aci

func duvar(ad: String, acik: bool, z := INF) -> void: ## korku olaylarının yürüyen duvarları
	n(ad).visible = acik; ozel[ad].on = acik
	if z != INF: n(ad).position.z = z

# ---- Bakılmayan yerde değişen eşyalar ----
func _gorunmez(p: Vector3) -> bool: var g: Dictionary = O.oyuncu.gaze(p); return g.dot < 0.25 or g.d > 7.0
func koy(ad: String, p: Vector3, y: float) -> void: n(ad).position = p; n(ad).rotation = Vector3(0, y, 0)
func _bozulma_kur() -> void:
	bozulma = [
		[func(): return O.f("placed") and O.zone != "salon", func(): koy("chair", Vector3(-3.0, 0, -2.95), PI * 0.75)],
		[func(): return O.f("balKey") and _gorunmez(n("frame").position), func(): n("frame").rotation = Vector3(0, 0, -0.19)],
		[func(): return O.f("mailKey") and O.oyuncu.pos.y < -1.5, func(): koy("shoes", Vector3(-0.75, 0, 0.62), PI / 2)],
		[func(): return O.f("meterOpen") and O.oyuncu.pos.y < -3 and kapi.main.t > 0, func():
			kapi.main.ayarla(0.0, 2.4)
			O.later(0.6, func():
				Ses.thud(Vector3(0, 1, 0.3), 1.0)
				O.say("Yukarıda bir kapı kapandı."))],
		[func(): return O.S.stage >= 3 and O.oyuncu.pos.y > 5.5, func(): koy("shoes", Vector3(0.5, 3.4, 0.6), PI / 2)],
		[func(): return O.S.stage >= 3 and O.S.vclosed >= 1 and O.zone != "salon", func(): koy("chair", Vector3(-2.3, 0, -3.0), PI)],
		[func(): return O.S.stage >= 5 and O.zone != "salon", func(): koy("shoes", Vector3(-2.3, 0, -3.5), -PI / 2)]]
func bozulmalar() -> void:
	for i in range(bozulma.size()):
		if bozulma[i] != null and bozulma[i][0].call(): var q = bozulma[i]; bozulma[i] = null; q[1].call()
