class_name Oyuncu
extends Node
## Birinci şahıs hareket, bakış, sarsıntı ve görüş açısı. Bakış, sarsıntı ve FOV birbirinden bağımsızdır.

var kamera: Camera3D
var pos := Vector3(0, 0, -0.75)
var vel := Vector3.ZERO
var walked := 0.0
var bob := 0.0
var kosuyor := false
var adim := Cfg.ADIM ## o anki adım boyu
var eye_y := Cfg.GOZ
var head := Vector3.ZERO
var fwd := Vector3.FORWARD
var yaw := 0.0
var pitch := 0.0

var _sars := Vector3.ZERO
var _sars_g := 0.0
var _sars_t := 0.0
var _sars_sure := 1.0
var _sars_tohum := 0.0
var fov_simdi := 75.0
var fov_hedef := 75.0
var fov_hiz := 4.0
var fov_tut := 0.0
var daralma := 0.0

func place(p: Vector3, y: float) -> void:
	pos = p; vel = Vector3.ZERO; eye_y = p.y + Cfg.GOZ; yaw = y; pitch = 0.0; O.zone = zone_of(pos)
	if O.canavar: O.canavar.iz_sil()

func look(d: Vector2) -> void:
	var s: float = Cfg.FARE * Ayar.d.sensitivity
	if Ayar.d.invertY: d.y = -d.y
	yaw -= clampf(d.x, -Cfg.FARE_TAVAN, Cfg.FARE_TAVAN) * s
	pitch = clampf(pitch - clampf(d.y, -Cfg.FARE_TAVAN, Cfg.FARE_TAVAN) * s, -1.5, 1.5)

static func zone_of(p: Vector3) -> String:
	if p.y > 3 and p.y < 5 and p.x < -1.72 and p.z > 0.25: return "karanlik" if p.z > 4.68 else "daire5"
	if p.z > 0.15: return "merdiven"
	if p.y > 5: return "tank"
	if p.y > 2: return "daire6"
	if p.y < -1: return "sayac"
	if p.x < -0.78: return "salon"
	if p.x > 3.97: return "balkon"
	if p.x > 0.78: return "mutfak" if p.z < -4 else "arka"
	return "koridor"

func gaze(p: Vector3) -> Dictionary: ## uzaklık ve bakış yönüyle uyum
	var v := p - head; var d := v.length(); return {"d": d, "dot": v.dot(fwd) / maxf(d, 0.0001)}

func ahead() -> Vector3: return Vector3(fwd.x, 0, fwd.z).normalized()

func hareket(dt: float) -> void:
	var g := Vector2.ZERO
	if O.modal == null and O.frozen <= 0.0: g = Vector2(Input.get_axis("sol", "sag"), Input.get_axis("geri", "ileri"))
	var n := maxf(g.length(), 1.0); var s := sin(yaw); var c := cos(yaw)
	var merd := (0.5 if O.f("clockStopped") else 0.8) if pos.z > 2.6 and pos.z < 5.4 else 1.0 # final inişi ağır
	var a := O.k(Cfg.IVME, dt)
	kosuyor = Input.is_action_pressed("kos") and g.y > 0.0 and not O.f("clockStopped") # yalnızca ileri; final inişi hep ağır
	var hiz := Cfg.HIZ * merd * (Cfg.KOSMA if kosuyor else 1.0)
	vel.x += ((-s * g.y + c * g.x) / n * hiz - vel.x) * a; vel.z += ((-c * g.y - s * g.x) / n * hiz - vel.z) * a
	var eski := pos; var nx := pos.x + vel.x * dt; var nz := pos.z + vel.z * dt
	if not O.dunya.hits(nx, pos.y, pos.z): pos.x = nx
	else: vel.x = 0.0
	if not O.dunya.hits(pos.x, pos.y, nz): pos.z = nz
	else: vel.z = 0.0
	pos.y = O.dunya.ground_at(pos.x, pos.z, pos.y); O.zone = zone_of(pos)
	var yol := Vector2(pos.x - eski.x, pos.z - eski.z).length()
	O.still = O.still + dt if yol < 0.002 and g == Vector2.ZERO else 0.0
	walked += yol
	if walked > adim: walked = 0.0; adim = Cfg.KOSU_ADIM if kosuyor else Cfg.ADIM; Ses.step("tas" if O.echoing() or O.zone in ["mutfak", "balkon"] else "parke", 1.45 if kosuyor else 1.0)
	bob = lerpf(bob, clampf(yol / maxf(dt, 0.0001) / Cfg.HIZ, 0.0, 1.35), O.k(8, dt))

func kafa(dt: float) -> void:
	eye_y += (pos.y + Cfg.GOZ - eye_y) * O.k(14, dt); var ph := walked / adim * PI
	head = Vector3(pos.x, eye_y + sin(ph) * Cfg.SALLANMA * bob + sin(O.time * 1.3) * 0.004, pos.z)
	kamera.position = head + _sars; kamera.rotation = Vector3(pitch, yaw, 0); fwd = -kamera.basis.z

func shake(g: float, sure: float) -> void:
	g *= Ayar.d.shake
	if g > 0.0 and g >= _sars_g * (1.0 - _sars_t / _sars_sure): _sars_g = g; _sars_sure = sure; _sars_t = 0.0; _sars_tohum = TAU / 1.31 * randi_range(1, 8)

func request_fov(f: float, hiz: float, tut: float) -> void:
	if not Ayar.d.scareZoom: return
	fov_hedef = Ayar.d.fov + (f - 75.0); fov_hiz = hiz; fov_tut = tut

func gorus(dt: float) -> void:
	if _sars_g > 0.0:
		_sars_t += dt; var q := 1.0 - _sars_t / _sars_sure
		if q <= 0.0: _sars_g = 0.0; _sars = Vector3.ZERO
		else: var t := _sars_t * 62.0 + _sars_tohum; _sars = Vector3(sin(t) * 0.55, cos(t * 1.31), sin(t * 0.83 + 2.0) * 0.55) * (_sars_g * q * q * 0.92)
	fov_guncelle(dt)

func fov_guncelle(dt: float) -> void:
	if fov_tut > 0.0: fov_tut -= dt
	if fov_tut <= 0.0: fov_hedef = Ayar.d.fov - daralma; fov_hiz = 4.0
	fov_simdi += (fov_hedef - fov_simdi) * O.k(fov_hiz, dt); kamera.fov = fov_simdi
