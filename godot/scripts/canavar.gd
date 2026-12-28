class_name Canavar
extends Node
## Kısa süreli takip. Yalnızca kapı ardından çıkar, her kapıdan değil: beş kapı oyunun tohumundan seçilir, kayıtla birlikte aynı kalır.
## Önce kapıdan sana giden yolu, sonra senin izini yerde sürünerek izler; duvardan geçmez. Işık onu etkilemez.
## Biter: aradaki kapı kapanınca, çok uzaklaşınca, süre dolunca. Yakalarsa ölüm yok: ekran kararır, fener söner, pil azalır.
## Aşama başına en fazla bir kez, 1. aşamada hiç gelmez. Ayarlardan kapatılabilir.

## kapı -> [iki yanındaki noktalar, kilidini açan bayrak]. Kilitli kapıdan çıkmaz.
const KAPILAR := {
	"salon": [Vector3(-1.9, 0, -4.15), Vector3(0, 0, -4.15), ""], "kitchen": [Vector3(1.9, 0, -5.75), Vector3(0, 0, -5.75), ""], "main": [Vector3(0, 0, -1.4), Vector3(0, 0, 1.5), "peeped"],
	"meter": [Vector3(0.9, -3.4, -1.3), Vector3(0.9, -3.4, 1.5), "meterOpen"], "d6": [Vector3(0, 3.4, -1.5), Vector3(0, 3.4, 1.5), "d6open"], "roof": [Vector3(0.2, 6.8, -1.3), Vector3(0, 6.8, 1.5), "roofOpen"],
	"d5": [Vector3(-3.1, 3.4, 1.2), Vector3(-0.3, 3.4, 1.45), "d5in"], "dark": [Vector3(-4.75, 3.4, 5.7), Vector3(-4.75, 3.4, 3.4), "tersOk"], "back": [Vector3(1.8, 0, -2.3), Vector3(0, 0, -2.3), "rec2"]}
const ARA := 0.25 ## iz noktaları arası (m)

var acik := false
var _g: Node3D
var _govde: Node3D
var _bas: Node3D
var _kol := []
var _bacak := []
var _iz: Array[Vector3] = []
var _yer := 0 ## izde en son geçilen nokta
var tekinsiz := [] ## bu oyunda ardından çıkabileceği kapılar
var _t := 0.0
var _sure := 0.0
var _adim := 0.0
var _faz := 0.0
var _hir := 0.0
var _yokla := 0.0
var _bekle := 0.0
var _asama := 0
var _bitiyor := 0.0
var _duruyor := 0.0 ## kapıda kaldığı süre

func _ready() -> void:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/canavar.gdshader")
	var goz := StandardMaterial3D.new(); goz.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; goz.albedo_color = Color(0.4, 0.36, 0.25); var agiz := StandardMaterial3D.new(); agiz.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; agiz.albedo_color = Color(0.002, 0.001, 0.001)
	var parca := func(ata: Node3D, mesh: Mesh, p: Vector3, o := Vector3.ONE, mal: Material = m) -> void: var i := MeshInstance3D.new(); i.mesh = mesh; i.material_override = mal; i.position = p; i.scale = o; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ata.add_child(i)
	var kapsul := func(r: float, h: float) -> CapsuleMesh: var c := CapsuleMesh.new(); c.radius = r; c.height = h; return c
	var kure := func(r: float) -> SphereMesh: var c := SphereMesh.new(); c.radius = r; c.height = r * 2.0; return c
	var eklem := func(ata: Node3D, p: Vector3, d: Vector3) -> Node3D: var n := Node3D.new(); n.position = p; n.rotation = d; ata.add_child(n); return n
	_g = Node3D.new(); _g.name = "Canavar"; add_child(_g); _g.visible = false
	_govde = eklem.call(_g, Vector3(0, 0.24, -0.4), Vector3(1.4, 0, 0)) # kalça; yere paralel
	parca.call(_govde, kapsul.call(0.115, 0.5), Vector3(0, 0.18, 0), Vector3(1.05, 1, 0.8)); parca.call(_govde, kapsul.call(0.15, 0.52), Vector3(0, 0.48, -0.03), Vector3(1.15, 1, 0.85))
	for i in 6: parca.call(_govde, kure.call(0.028), Vector3(0, 0.12 + i * 0.1, -0.13 - sin(i * 0.6) * 0.02), Vector3(0.8, 1.3, 1)) # omurga çıkıntıları
	for i in 4:
		for s in [-1.0, 1.0]: parca.call(_govde, kapsul.call(0.012, 0.2), Vector3(0.085 * s, 0.36 + i * 0.075, 0.075), Vector3(1, 1, 1)) # kaburga
	var boyun: Node3D = eklem.call(_govde, Vector3(0, 0.74, 0.0), Vector3(-0.42, 0, 0)); parca.call(boyun, kapsul.call(0.045, 0.3), Vector3(0, 0.1, 0))
	_bas = eklem.call(boyun, Vector3(0, 0.25, 0), Vector3(-1.05, 0, 0)); parca.call(_bas, kure.call(0.105), Vector3(0, 0.07, 0.015), Vector3(0.78, 1.35, 0.98)); parca.call(_bas, kapsul.call(0.05, 0.2), Vector3(0, -0.075, 0.045), Vector3(0.85, 1.0, 0.75)); parca.call(_bas, kure.call(0.034), Vector3(0, -0.09, 0.088), Vector3(0.7, 1.7, 0.4), agiz) # ağız boşluğu
	for s in [-1.0, 1.0]: parca.call(_bas, kure.call(0.0065), Vector3(0.036 * s, 0.09, 0.124), Vector3.ONE, goz)
	for s in [-1.0, 1.0]:
		var omuz: Node3D = eklem.call(_govde, Vector3(0.19 * s, 0.62, 0.0), Vector3(-0.5, 0, 0.12 * s)); parca.call(omuz, kapsul.call(0.036, 0.56), Vector3(0, -0.25, 0)); var dirsek: Node3D = eklem.call(omuz, Vector3(0, -0.5, 0), Vector3(-0.35, 0, 0)); parca.call(dirsek, kapsul.call(0.028, 0.58), Vector3(0, -0.26, 0))
		for q in 4: var p: Node3D = eklem.call(dirsek, Vector3((q - 1.5) * 0.02, -0.53, 0), Vector3(-0.25, 0, (q - 1.5) * 0.14)); parca.call(p, kapsul.call(0.008, 0.19), Vector3(0, -0.09, 0))
		_kol.append([omuz, dirsek])
		var but: Node3D = eklem.call(_g, Vector3(0.095 * s, 0.23, -0.42), Vector3.ZERO); parca.call(but, kapsul.call(0.05, 0.5), Vector3(0, -0.22, 0)); var diz: Node3D = eklem.call(but, Vector3(0, -0.45, 0), Vector3.ZERO); parca.call(diz, kapsul.call(0.036, 0.5), Vector3(0, -0.22, 0)); parca.call(diz, kapsul.call(0.032, 0.22), Vector3(0, -0.44, 0.06), Vector3(1, 0.4, 1.6)); _bacak.append([but, diz])

func kur() -> void:
	kapat(); iz_sil(); _asama = 0; var r = O.Tohum.new(int(O.S.seed) + 7919)
	tekinsiz = r.karistir(["salon", "kitchen", "main"]).slice(0, 2) + r.karistir(["meter", "d6", "roof"]).slice(0, 2) + r.karistir(["d5", "dark", "back"]).slice(0, 1)
func iz_sil() -> void: _iz.clear(); kapat() ## ışınlanmadan sonra eski iz geçersizdir
func kapat() -> void:
	acik = false; _bitiyor = 0.0
	if _g: _g.visible = false

func _hazir() -> bool: return Ayar.d.canavar and O.S.stage > 1 and O.S.stageTime >= _bekle and not O.S.hz.has("takip@%d" % O.S.stage) and O.pusu.uygun() and O.time - O.korku.last_fire > 12.0

func guncelle(dt: float) -> void:
	if acik:
		if _iz.back().distance_to(O.oyuncu.pos) >= ARA: _iz.append(O.oyuncu.pos)
		_kos(dt); return
	if _asama != O.S.stage: _asama = O.S.stage; _bekle = O.S.stageTime + randf_range(Cfg.TAKIP.ilk[0], Cfg.TAKIP.ilk[1])
	_yokla -= dt
	if _yokla > 0.0 or not _hazir(): return
	_yokla = 0.5
	if randf() < 0.3: # sırtın dönükken, yakındaki bir kapının ardından
		for k in tekinsiz:
			if baslat(k): return

## Oyuncu bir kapıyı kendi açtığında: bazen ardında o vardır.
func kapi_acildi(kapi) -> void:
	for k in tekinsiz:
		if O.dunya.kapi[k] == kapi and not acik and _hazir() and randf() < 0.5: baslat(k, true)

func baslat(k: String, acan := false) -> bool:
	var q: Array = KAPILAR[k]; var y: Oyuncu = O.oyuncu; var kapi = O.dunya.kapi[k]
	if acik or O.modal != null or (q[2] != "" and not O.f(q[2])) or (O.S.vclosed > 0 and O.S.vclosed < 4): return false
	var orta: Vector3 = (q[0] + q[1]) / 2.0; var u := orta.distance_to(y.pos)
	if absf(q[0].y - y.pos.y) > 0.5 or u > (3.5 if acan else 7.0) or (not acan and u < 1.7): return false
	var bas: Vector3 = q[0] if q[0].distance_to(y.pos) > q[1].distance_to(y.pos) else q[1] # kapının oyuncuya uzak yanı
	if not acan:
		if y.gaze(orta + Vector3(0, 1.0, 0)).dot > 0.35: return false # kapıya bakıyorsa gelmez
		if kapi.v > 0.0 and not O.dunya.sight_blocked(y.head, bas + Vector3(0, 0.4, 0)): return false # açık kapıdan görünüyorsa belirmez
	var yol := _yol(bas, y.pos, kapi.col)
	if yol.size() < 2: return false
	O.siluet.kapat(); _iz = yol; acik = true; _yer = 0; _t = 0.0; _faz = 0.0; _adim = 0.4; _hir = 0.0; _duruyor = 0.0; _sure = randf_range(Cfg.TAKIP.sure[0], Cfg.TAKIP.sure[1]); _g.position = bas; _g.rotation = Vector3.ZERO; _g.visible = true
	if kapi.t < 1.0: kapi.ayarla(1.0, 0.9)
	if not acan: Ses.creak(kapi.kol(), 0.7, 1.6)
	var ilk: bool = not O.S.hz.keys().any(func(w): return w.begins_with("takip@")); O.S.hz["takip@%d" % O.S.stage] = 1; O.korku.last_fire = O.time
	if ilk: O.later(1.2, func(): O.say("Kapının ardından bir şey çıktı. Koş (Shift), araya bir kapı koyup kapat.", 4))
	return true

## Kapının ardından oyuncuya giden en kısa yol; düz gidilebilen yerlerde ara noktalar atılır.
func _yol(a: Vector3, b: Vector3, kapi_kutu) -> Array[Vector3]:
	var W: Dunya = O.dunya; var eski: bool = kapi_kutu.on; kapi_kutu.on = false; var kuyruk := [a]; var once := {Vector3i.ZERO: null}; var yer := {Vector3i.ZERO: a}; var i := 0; var son = null
	while i < kuyruk.size() and i < 2600:
		var p: Vector3 = kuyruk[i]; i += 1; var k := Vector3i(roundi((p.x - a.x) / 0.2), roundi((p.y - a.y) * 2.0), roundi((p.z - a.z) / 0.2))
		if Vector2(p.x - b.x, p.z - b.z).length() < 0.25 and absf(p.y - b.y) < 0.6: son = k; break
		for d in [Vector3(0.2, 0, 0), Vector3(-0.2, 0, 0), Vector3(0, 0, 0.2), Vector3(0, 0, -0.2), Vector3(0.2, 0, 0.2), Vector3(-0.2, 0, 0.2), Vector3(0.2, 0, -0.2), Vector3(-0.2, 0, -0.2)]:
			var n: Vector3 = p + d; n.y = W.ground_at(n.x, n.z, p.y); var m := Vector3i(roundi((n.x - a.x) / 0.2), roundi((n.y - a.y) * 2.0), roundi((n.z - a.z) / 0.2))
			if once.has(m) or absf(n.y - p.y) > 0.4 or n.distance_to(a) > 11.0 or W.hits(n.x, p.y, n.z): continue
			once[m] = k; yer[m] = n; kuyruk.append(n)
	var ham: Array[Vector3] = []
	while son != null: ham.push_front(yer[son]); son = once[son]
	var yol: Array[Vector3] = []
	if ham.size() > 0:
		yol.append(ham[0]); var j := 0
		while j < ham.size() - 1:
			var h := ham.size() - 1
			while h > j + 1 and not _duz(ham[j], ham[h]): h -= 1
			j = h; yol.append(ham[j])
		yol.append(b)
	kapi_kutu.on = eski; return yol
func _duz(a: Vector3, b: Vector3) -> bool:
	if absf(a.y - b.y) > 0.05: return false
	var n := int(a.distance_to(b) / 0.04) + 1
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		if O.dunya.hits(p.x, p.y, p.z): return false
	return true

func _kapali(p: Vector3) -> bool: # izin üstüne sonradan kapanmış kapı
	for k in O.dunya.kapi:
		var c = O.dunya.kapi[k].col
		if c != null and c.on and p.x > c.a.x - 0.3 and p.x < c.b.x + 0.3 and p.z > c.a.z - 0.3 and p.z < c.b.z + 0.3 and p.y + 1.0 > c.a.y and p.y + 1.0 < c.b.y: return true
	return false

func _kos(dt: float) -> void:
	if _bitiyor > 0.0:
		_bitiyor -= dt; _g.visible = fmod(_bitiyor, 0.12) > 0.05
		if _bitiyor <= 0.0: kapat()
		return
	_t += dt; O.hava.gerilim = maxf(O.hava.gerilim, 0.85); var y: Oyuncu = O.oyuncu; var u := _g.position.distance_to(y.pos)
	if O.modal != null or _t > _sure or u > 11.0: _bitir(); return
	if _t < 1.8: # önce yalnızca duyulur: hırıltı, sonra yürümeye başlar
		if _hir == 0.0: _hir = 2.0; Ses.hirilti(_g.position + Vector3(0, 0.4, 0))
		_g.rotation.y = atan2(y.pos.x - _g.position.x, y.pos.z - _g.position.z); _poz(dt, 0.0); return
	var son := _iz.size() - 1; var egim: bool = _g.position.z > 2.6 and _g.position.z < 5.4; var hiz: float = Cfg.TAKIP.hiz * (0.78 if egim else 1.0)
	var i := mini(_yer + 1, son)
	if _duruyor > 0.0 or _kapali(_g.position.move_toward(_iz[i], 0.3)):
		if _duruyor == 0.0:
			for q in 3: O.later(q * 0.45, func(): Ses.thud(_g.position + Vector3(0, 0.4, 0), 1.0))
		_duruyor += dt; _poz(dt, 0.0)
		if _duruyor > 1.6: kapat()
		return
	hiz *= 0.45 + 0.9 * absf(sin(_faz)) # her çekişte öne atılır
	var h := _g.position; var kalan := hiz * dt
	while kalan > 0.0:
		var hedef: Vector3 = _iz[_yer + 1] if _yer < _iz.size() - 1 else y.pos; var m := h.distance_to(hedef)
		if m > kalan: h = h.move_toward(hedef, kalan); break
		h = hedef; kalan -= m
		if _yer >= _iz.size() - 1: break
		_yer += 1
	h.y = O.dunya.ground_at(h.x, h.z, h.y)
	var d := h - _g.position; _g.position = h; d = (y.pos - h) if d.length() < 0.001 else d
	_g.rotation.y = lerp_angle(_g.rotation.y, atan2(d.x, d.z), O.k(9, dt)); _g.rotation.x = lerpf(_g.rotation.x, -atan2(d.y, Vector2(d.x, d.z).length()), O.k(6, dt)); _poz(dt, Cfg.TAKIP.hiz) # merdivende eğime yatar
	_adim -= dt * hiz
	if _adim <= 0.0: _adim = 0.95; Ses.surunme(h + Vector3(0, 0.1, 0))
	_hir -= dt
	if _hir <= 0.0: _hir = randf_range(2.2, 3.4); Ses.hirilti(h + Vector3(0, 0.4, 0))
	if u < 0.85: _yakala()

func _bitir() -> void: _bitiyor = 0.35; Ses.surunme(_g.position + Vector3(0, 0.2, 0))

func _yakala() -> void:
	kapat(); Ses.unhush(); Ses.boom(null, 0.7); Ses.hirilti(null); O.ui.karart(1.0, 0.0); O.oyuncu.shake(0.12, 0.35); O.frozen = 1.9; O.korku.last_fire = O.time; O.korku.after(0.8, 1.0)
	O.later(1.6, func():
		O.flash_on = false
		O.S.battery = maxf(minf(O.S.battery, 0.06), O.S.battery - 0.2)
		O.ui.karart(0.0, 1.2)
		O.say("Bir an her şey karardı. Yanında kimse yok. Fenerin pili azalmış.", 4.5)
		O.kaydet(true))

## Yerde sürünür: kollar sırayla öne uzanıp bedeni çeker, dirsekler sırtın üstüne kalkar, bacaklar arkadan sürüklenir.
## Açılar dünyaya göredir: 0 aşağı sarkar, -PI/2 öne, +PI/2 arkaya uzanır.
func _poz(dt: float, hiz: float) -> void:
	_faz += dt * hiz * 2.6; var f := floorf(_faz * 3.0) / 3.0; var ti := floorf(O.time * 9.0); var g := 1.27 + 0.07 * sin(f * 2.0)
	_govde.rotation = Vector3(g, 0.22 * sin(f), 0.1 * cos(f)); _bas.rotation = Vector3(0.06 - g + 0.08 * sin(ti * 1.7), 0.22 * sin(ti * 0.9), 0.3 * sin(ti * 0.37))
	for q in 2:
		var k := 0.5 - 0.5 * cos(f + PI * q) # 0 öne uzanmış, 1 çekmiş
		var ust := lerpf(-1.7, -4.0, k); _kol[q][0].rotation = Vector3(ust - g, 0, (0.3 if q else -0.3)); _kol[q][1].rotation.x = lerpf(-0.86, -0.42, k) - ust
		var b := 1.38 + 0.16 * sin(f + PI * q); _bacak[q][0].rotation = Vector3(b, (-0.28 if q else 0.28), 0); _bacak[q][1].rotation.x = 1.5 - b + 0.2 * k
