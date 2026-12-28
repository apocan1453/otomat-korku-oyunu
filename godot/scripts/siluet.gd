class_name Siluet
extends Node
## Silüetler. Kovalamaz, dokunmaz; bakınca yok olur. Türler:
## uzak: ileride ayakta durur. kenar: göz ucunda belirir. gecen: önünden bir yandan öbür yana geçer. cam: pencerenin ya da sokak kapısının ardındadır.

const AD := {"uzak": "İleride duran silüet", "kenar": "Göz ucunda silüet", "gecen": "Geçen silüet", "cam": "Camın ardında silüet"}
## bölge -> [ayak noktası, oyuncunun olması gereken en az/en çok y]
const CAM := {"salon": [Vector3(-7.0, -0.1, -4.1), -1.0, 1.0], "daire5": [Vector3(-8.0, 3.3, 2.5), 3.0, 4.0], "merdiven": [Vector3(0.12, 1.7, 7.08), 0.4, 3.2]}

var acik := false
var tur := ""
var _g: Node3D
var _sapka: Node3D
var _bas: Node3D
var _mal: ShaderMaterial
var _t := 0.0
var _omur := 0.0
var _bakis := 0.0
var _sabir := 0.5
var _solma := 0.0 ## >0 iken siliniyor
var _hedef := Vector3.ZERO
var _sonraki := 0.0
var _pus: MeshInstance3D ## cam ardındakinin arkasındaki sokak lambası pusu; karaltıyı bu gösterir
var _pus_sid := 0.0

func kur() -> void: kapat(); _sonraki = randf_range(Cfg.SILUET.ilk[0], Cfg.SILUET.ilk[1])

func _ready() -> void:
	_mal = ShaderMaterial.new(); _mal.shader = load("res://shaders/siluet.gdshader"); _g = Node3D.new(); _g.name = "Silüet"; add_child(_g); _g.visible = false
	var koni := func(ust: float, alt: float, boy: float) -> CylinderMesh: var c := CylinderMesh.new(); c.top_radius = ust; c.bottom_radius = alt; c.height = boy; c.radial_segments = 20; return c
	var kapsul := func(r: float, boy: float) -> CapsuleMesh: var c := CapsuleMesh.new(); c.radius = r; c.height = boy; return c
	var kure := func(r: float) -> SphereMesh: var c := SphereMesh.new(); c.radius = r; c.height = r * 2.0; return c
	_parca(_g, koni.call(0.17, 0.27, 0.92), Vector3(0, 0.86, 0), Vector3(1, 1, 0.62)); _parca(_g, koni.call(0.175, 0.17, 0.3), Vector3(0, 1.36, 0), Vector3(1, 1, 0.6)) # palto
	_parca(_g, kapsul.call(0.075, 0.4), Vector3(0, 1.475, 0), Vector3(1, 1, 0.8), Vector3(0, 0, PI / 2)) # omuzlar
	for s in [-1.0, 1.0]:
		_parca(_g, kapsul.call(0.05, 0.86), Vector3(0.232 * s, 1.08, 0.01), Vector3.ONE, Vector3(0, 0, 0.09 * s)); _parca(_g, kapsul.call(0.035, 0.2), Vector3(0.27 * s, 0.62, 0.01)); _parca(_g, kapsul.call(0.062, 0.5), Vector3(0.09 * s, 0.24, 0)); _parca(_g, kapsul.call(0.045, 0.24), Vector3(0.09 * s, 0.045, 0.05), Vector3.ONE, Vector3(PI / 2, 0, 0))
	_pus = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(4.2, 4.2); _pus.mesh = q; _pus.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.albedo_texture = load("res://textures/puff.png"); m.disable_fog = true; m.render_priority = 1; _pus.material_override = m; _pus.visible = false; add_child(_pus)
	_bas = Node3D.new(); _bas.position = Vector3(0, 1.56, 0); _g.add_child(_bas); _parca(_bas, koni.call(0.048, 0.1, 0.15), Vector3(0, 0.01, 0)); _parca(_bas, kure.call(0.105), Vector3(0, 0.17, 0), Vector3(0.86, 1.18, 0.95))
	_sapka = Node3D.new(); _bas.add_child(_sapka); _parca(_sapka, koni.call(0.185, 0.185, 0.014), Vector3(0, 0.235, 0)); _parca(_sapka, koni.call(0.095, 0.112, 0.12), Vector3(0, 0.3, 0))

func _parca(ata: Node, m: Mesh, p: Vector3, olcek := Vector3.ONE, don := Vector3.ZERO) -> void:
	var i := MeshInstance3D.new(); i.mesh = m; i.material_override = _mal; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.transform = Transform3D(Basis.from_euler(don).scaled(olcek), p); ata.add_child(i)

func kapat() -> void: acik = false; _solma = 0.0; _g.visible = false

func guncelle(dt: float) -> void:
	_pus_sid = move_toward(_pus_sid, (0.42 if _g.position.z > 5.0 else 0.3) if acik and tur == "cam" else 0.0, dt * (0.4 if acik else 1.2)); _pus.visible = _pus_sid > 0.0; (_pus.material_override as StandardMaterial3D).albedo_color = Color(1.0, 0.92, 0.74, _pus_sid)
	if acik: _yasa(dt); return
	if O.time < _sonraki or O.modal != null or not O.pusu.uygun() or O.time - O.korku.last_fire < 7.0: return
	var l := ["cam", "cam", "kenar", "kenar", "uzak", "gecen"] if O.S.stage > 1 else ["cam", "kenar"]
	if not goster(l.pick_random()): _sonraki = O.time + randf_range(2.0, 5.0)

func goster(ne: String, test := false) -> bool:
	if acik: return false
	var p = null; var y: Oyuncu = O.oyuncu; _hedef = Vector3.ZERO
	match ne:
		"cam":
			if CAM.has(O.zone) and y.pos.y >= CAM[O.zone][1] and y.pos.y <= CAM[O.zone][2]:
				var q: Vector3 = CAM[O.zone][0]
				if test or y.gaze(q + Vector3(0, 1.4, 0)).dot < 0.6: p = q # belirdiği an görülmesin
		"uzak": if test or _isikli(): p = _nokta(0.0, 0.3, 3.8, 7.0)
		"kenar": if test or _isikli(): p = _nokta(0.62, 0.85, 2.6, 5.0) if _lamba() else _nokta(0.36, 0.54, 2.6, 5.0) # lamba yoksa fener hüzmesinin kıyısı
		"gecen":
			if test or _isikli():
				var a = _nokta(0.1, 0.5, 3.2, 6.0)
				if a != null:
					var yan: Vector3 = y.ahead().cross(Vector3.UP) * (1.0 if randf() < 0.5 else -1.0); var u := 0.0
					while u < 2.6 and _bos(a + yan * (u + 0.2), a.y): u += 0.2
					if u >= 0.8: p = a; _hedef = a + yan * u
	if p == null: return false
	tur = ne; acik = true; _t = 0.0; _bakis = 0.0; _solma = 0.0; _sabir = randf_range(0.18, 0.75) if ne != "cam" else randf_range(0.6, 1.8); _omur = {"uzak": 7.0, "kenar": 4.0, "gecen": 9.0, "cam": 22.0}[ne]
	_sapka.visible = randf() < 0.6; _bas.rotation = Vector3(0, 0, [0.0, 0.0, 0.28, -0.34].pick_random()); _g.position = p; _g.scale = Vector3.ONE * randf_range(0.98, 1.06); _g.visible = true; _pus.position = p + (p - y.pos).normalized() * Vector3(1.2, 0, 1.2) + Vector3(0, 1.5, 0); _mal.set_shader_parameter("opak", 1.0); _don()
	O.S.hz["siluet_" + ne] = O.S.hz.get("siluet_" + ne, 0) + 1; return true

func _lamba() -> bool: return O.room_power() or (O.in_stair() and O.otomat.left > 0.0)
func _isikli() -> bool: return O.flash_on or _lamba() # karanlıkta kara bir şey görünmez
func _bos(p: Vector3, y: float) -> bool: return absf(O.dunya.ground_at(p.x, p.z, y) - y) < 0.35 and not O.dunya.hits(p.x, y, p.z)

## Bakış yönünden [a0, a1] radyan sapan, ayakta durulabilen ve arada duvar olmayan bir nokta.
func _nokta(a0: float, a1: float, d0: float, d1: float):
	var h: Vector3 = O.oyuncu.head; var ayak: float = O.oyuncu.pos.y
	for i in 24:
		var y: Vector3 = O.oyuncu.ahead().rotated(Vector3.UP, randf_range(a0, a1) * (1.0 if randf() < 0.5 else -1.0)); var u := randf_range(d0, d1); var p := h + y * u; p.y = ayak; var a := 0.0
		while a < u: a = minf(a + 0.3, u); p.y = O.dunya.ground_at(h.x + y.x * a, h.z + y.z * a, p.y) # merdivende basamakları izle
		if p.y - ayak > 2.4 or ayak - p.y > 0.4 or O.dunya.hits(p.x, p.y, p.z): continue
		if O.dunya.sight_blocked(h, p + Vector3(0, 1.6, 0)) or O.dunya.sight_blocked(h, p + Vector3(0, 1.0, 0)): continue
		return p
	return null

func _don() -> void: var d: Vector3 = O.oyuncu.pos - _g.position; _g.rotation = Vector3(0, atan2(d.x, d.z), 0)

func _yasa(dt: float) -> void:
	_t += dt
	if _solma > 0.0:
		_solma -= dt; _mal.set_shader_parameter("opak", clampf(_solma / 0.14, 0, 1))
		if _solma <= 0.0: kapat(); _sonraki = O.time + randf_range(Cfg.SILUET.bekleme[0], Cfg.SILUET.bekleme[1]) * lerpf(1.2, 0.7, O.hava.gerilim)
		return
	var g: Dictionary = O.oyuncu.gaze(_g.position + Vector3(0, 1.35, 0)); _bakis = _bakis + dt if g.dot > 0.95 else maxf(0.0, _bakis - dt * 0.5)
	if tur == "gecen":
		var d := _hedef - _g.position; d.y = 0.0; _g.position = _g.position.move_toward(Vector3(_hedef.x, _g.position.y, _hedef.z), dt * 2.3); _g.position.y = O.dunya.ground_at(_g.position.x, _g.position.z, _g.position.y)
		if d.length() < 0.05: _kaybol(false)
		else: _g.rotation = Vector3(0, atan2(d.x, d.z), 0)
	else: _don(); _g.rotation.z = sin(O.time * 0.8) * 0.012
	if _bakis > _sabir: _kaybol(true)
	elif g.d < (0.9 if tur == "cam" else 2.2) or _t > _omur or O.modal != null or (tur == "cam" and not CAM.has(O.zone)): _kaybol(false)

func _kaybol(goruldu: bool) -> void:
	_solma = 0.14
	if not goruldu: return
	O.tension = minf(1.0, O.tension + 0.25)
	match randi() % 4: # görüldüğü an her seferinde başka türlü biter
		0: O.hava.cok(0.5); Ses.click(null, 0.5, 1700)
		1: Ses.breath(O.oyuncu.head - O.oyuncu.ahead() * 0.6)
		2: O.later(randf_range(0.6, 1.4), func(): Ses.h_step(_g.position, 0.6))
