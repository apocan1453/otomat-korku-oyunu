class_name Korku
extends Node
## Yönetmen: gerilim biriktirir, aynı anda tek korku kurar, sonra susturur. Beş ana korku burada.

var builder = null
var last_fire := -99.0
var silence_at := 0.0
var silence_dur := 0.0
var liste: Array = []

class Tetik:
	var k: Korku; var id: String; var cfg: Dictionary; var pending := false; var last := -999.0; var t := 0.0; var building := false; var data := {}; var oyna := randf_range(Cfg.OYNAMA[0], Cfg.OYNAMA[1])
	func _init(k_: Korku, id_: String) -> void: k = k_; id = id_; cfg = Cfg.KORKU[id]
	func rule() -> Dictionary: return cfg["s%d" % O.S.stage]
	func gain() -> float: return rule().get("gain", 1.0) * cfg.gain
	func scripted() -> bool: return false
	func _update(_dt: float) -> void: pass
	func _fire(_test: bool, _g: float, _v: String) -> void: pass
	func _cancel() -> void: pass
	func ready() -> bool: var r := rule(); return r.on and not (r.get("once", false) and O.S.sc.has("%s@%d" % [id, O.S.stage]))
	func available() -> bool: return ready() and (scripted() or (O.S.stageTime > rule().delay * oyna and O.time - last > rule().cooldown * oyna))
	func begin() -> void:
		if not building: building = true; t = 0.0; data = {}; k.builder = self
	func cancel() -> void:
		if building:
			building = false; _cancel(); data = {}
			if k.builder == self: k.builder = null
	func update(dt: float) -> void:
		if not k.can_build(self): cancel(); return
		if building: t += dt
		_update(dt)
	func fire(test: bool) -> void: ## test: konumsuz çalar, bekleme sürelerini ve aşama sınırını atlar
		if pending: return
		_cancel(); building = false; data = {}; last = O.time; oyna = randf_range(Cfg.OYNAMA[0], Cfg.OYNAMA[1]); var r := rule()
		if not test: var a := "%s@%d" % [id, O.S.stage]; O.S.sc[a] = O.S.sc.get(a, 0) + 1
		k.last_fire = O.time; k.builder = null; Ses.unhush()
		if not test and r.get("silent", false): O.tension = 0.0; k.after(0.02, 1.5, true); return # kurulum var, patlama yok
		pending = true; Ses.duck(); var g := gain(); var v: String = r.get("variant", "")
		O.later(Cfg.ON_KISMA.time, func():
			pending = false
			k.fired(self)
			if not test: O.pusu.artci()
			_fire(test, g, v))

func can_build(s: Tetik) -> bool:
	return s.available() and not O.olay.busy() and (builder == null or builder == s) and silence_at == 0.0 and O.modal == null and O.frozen <= 0.0 and (s.scripted() or (O.session > Cfg.KORKU_BASLANGIC and O.time - last_fire > Cfg.KORKU_ARASI))
func after(sn: float, sure := -1.0, zorla := false) -> void:
	if not Ayar.d.silence and not zorla: return
	if O.time + sn > silence_at: silence_at = O.time + sn; silence_dur = sure if sure >= 0.0 else randf_range(Cfg.SESSIZLIK[0], Cfg.SESSIZLIK[1])
func fired(s: Tetik) -> void: last_fire = O.time; builder = null; O.tension = 0.0; O.scares += 1; after(s.cfg.silenceAfter, s.cfg.get("silence", -1.0))
func guncelle(dt: float) -> void:
	for s in liste: s.update(dt)
	O.tension = minf(1.0, O.tension + dt * Cfg.GERILIM_ARTISI)
	if silence_at > 0.0 and O.time >= silence_at: silence_at = 0.0; Ses.silence(silence_dur)
func bekliyor() -> bool: return liste.any(func(s): return s.pending)
func hepsi() -> void:
	for s in liste: s.fire(true)
func sifirla() -> void:
	for s in liste: s.cancel(); s.last = -999.0; s.pending = false
	last_fire = -99.0

func kur() -> void: liste = [Komurluk.new(self, "komurluk"), Gozetleme.new(self, "gozetleme"), Panjur.new(self, "panjur"), Petek.new(self, "petek"), Telefon.new(self, "telefon")]

static func yakin_petek(): return O.YER.radiator if O.zone == "salon" else O.YER.radiator6 if O.zone == "daire6" else null
static func yakin_panjur() -> String: return "B" if O.zone == "daire6" else "A" if O.zone == "koridor" and O.kayma == 0.0 and O.oyuncu.pos.z < -5.0 else ""
static func delik() -> Dictionary: # hangi gözetleme deliği
	match O.S.stage:
		1: return {"p": Vector3(0, 1.52, 0.1), "dir": Vector3(0, 0, -1), "z": "koridor"}
		2: return {"p": Vector3(-1.54, 1.52, 1.45), "dir": Vector3(1, 0, 0), "z": "merdiven"}
		4: return {"p": O.MAKINE, "dir": Vector3(1, -0.05, 0.4).normalized(), "z": "karanlik"}
	return {"p": Vector3(-1.54, 4.92, 1.45), "dir": Vector3(1, 0, 0), "z": "merdiven"}
static func hale(p: Vector3, yon: Vector3, boy := 1.0) -> void:
	var h: Node3D = O.dunya.n("halo"); h.transform = Transform3D(Basis.looking_at(-yon, Vector3.UP).scaled(Vector3.ONE * boy), p)

class Komurluk extends Tetik:
	func _update(_dt: float) -> void:
		var p: Vector3 = O.oyuncu.pos; var alt: bool = O.S.stage == 2 and p.y < -1.95 and p.z > 2; var uzak: bool = O.S.stage >= 3 and p.y > 3 and p.y < 4.6 and p.z > 2.6
		if (alt or uzak) and not building: begin(); data.bekle = randf_range(0.3, 2.2); Ses.creak(O.YER.hatch if alt else null, 0.4, 0.5)
		if building and t > data.get("bekle", 0.5): fire(false)
	func _fire(test: bool, g: float, v: String) -> void:
		var uzak: bool = not test and O.oyuncu.pos.y > 1; var p = null if test else Vector3(0, O.oyuncu.pos.y - 3, 1.4) if uzak else O.YER.hatch
		Ses.boom(p, g); O.oyuncu.shake(cfg.shake * (0.6 if uzak else 1.0), cfg.shakeTime); O.flicker = 0.12
		if O.S.stage >= 2: O.S.f.hatch = 1; O.dunya.kapi.hatch.ayarla(1.0, 6.0)
		if v == "cift": O.later(0.55, func():
			Ses.boom(p, g * 0.8)
			O.oyuncu.shake(cfg.shake * 0.5, 0.3))
		O.toz.emit(Vector3(0, -2.8, 0.4), Vector3(0, 0.15, 1), 120, 4.2); O.later(0.25, func(): O.toz.emit(Vector3(0, -2.9, 0.4), Vector3(0, 0.1, 1), 60, 2))

class Gozetleme extends Tetik:
	func scripted() -> bool: return O.S.stage == 1 and O.f("cut") and not O.f("peeped")
	func _update(dt: float) -> void:
		var q := Korku.delik(); var sc := scripted()
		if (O.S.stage == 1 and not sc) or O.S.stage == 4: return
		var m = O.dunya.kapi.main; var ok: bool = O.zone == q.z and (O.S.stage != 1 or (m.v == 0.0 and m.t == 0.0)); var g: Dictionary = O.oyuncu.gaze(q.p)
		if not ok or g.d > cfg.radius: cancel(); return
		if not building:
			begin(); data.sure = cfg.gazeTime * randf_range(0.6, 4.0); Ses.scrape(q.p)
			if sc: O.say("Kapının öbür tarafında bir şey var. Deliğe bakmaya devam et.", 3.5)
		data.b = data.get("b", 0.7) - dt
		if data.b <= 0.0: data.b = 2.4; Ses.breath(q.p)
		data.gaze = data.get("gaze", 0.0) + dt if g.dot > cfg.gazeDot else 0.0
		if t > 0.8 and data.gaze >= data.get("sure", cfg.gazeTime): fire(false)
	func _fire(test: bool, g: float, v: String) -> void:
		var q := Korku.delik(); Ses.chain_flash(null if test else q.p, g); O.chain_swing = 1.0; var sn: float = cfg.flashMs / 1000.0
		if v == "fener": O.flash_cut = 2.2
		else: O.later(0.06, func():
			O.isik.nisan("peep", q.p, q.p + q.dir * 5.0)
			Korku.hale(q.p + q.dir * 0.05, q.dir)
			O.peep_flash = sn)
		O.later(0.06 + sn, func():
			O.flash_cut = maxf(O.flash_cut, 1.3)
			O.isik.sondur())
		if not test and O.S.stage == 1: O.later(3.2, func():
			Ses.lock(O.YER.door)
			O.set_flag("peeped")
			O.later(0.6, func():
				Ses.paper()
				O.say("Kapının kilidi açıldı. Altından içeri bir kâğıt attılar, yerde duruyor.", 5)))

class Panjur extends Tetik:
	func _update(_dt: float) -> void:
		var w := Korku.yakin_panjur()
		if not building:
			if w != "": begin(); data.w = w; data.dur = [4.0, 4.5, 5.0, 6.0].pick_random() if O.S.stage != 3 else [3.0, 3.75, 4.0, 4.5].pick_random(); data.wind = Ses.wind(O.YER.shutter if w == "A" else O.YER.shutter6, data.dur)
			return
		if w != data.w and not (data.w == "A" and O.zone == "mutfak"): cancel(); return
		O.gust = t / data.dur
		if t >= data.dur: fire(false)
	func _cancel() -> void:
		if data.get("wind") != null: Ses.kes(data.wind, 0.3)
	func _fire(test: bool, g: float, v: String) -> void:
		var B: bool = O.zone == "daire6"; var p = null if test else O.YER.shutter6 if B else O.YER.shutter; var l = O.dunya.kapi["shutL2" if B else "shutL"]; var r = O.dunya.kapi["shutR2" if B else "shutR"]; var s2: float = cfg.secondSlam
		O.shut = "B" if B else "A"; O.shut_t = 9.0; Ses.slam(p, g * 0.85); Ses.slam(p, g, s2); Ses.glass(p, s2 + 0.02)
		if v == "uc": Ses.slam(p, g * 0.9, s2 * 1.8); O.flash_cut = 0.7
		l.ayarla(0.0, 22.0); O.oyuncu.shake(0.04, 0.2); O.later(0.12, func(): l.ayarla(0.3, 3.0))
		O.later(s2, func():
			l.ayarla(0.0, 22.0)
			r.ayarla(0.0, 24.0)
			O.S.f["crackB" if B else "crackA"] = 1
			O.dunya.apply_world()
			O.oyuncu.shake(0.07, 0.28)
			O.toz.emit(Vector3(-3.3, 4.9, -2.8) if B else Vector3(0, 1.4, -6.9), Vector3(1, 0, 0) if B else Vector3(0, 0, 1), 20, 1.2))

class Petek extends Tetik:
	func _update(dt: float) -> void:
		var p = Korku.yakin_petek()
		if p == null or O.still == 0.0 or O.hold.phone > O.time or O.hold.knock > O.time: cancel(); return
		if not building:
			if O.still > cfg.stillTime: begin(); data.next = 0.0; data.esik = randf_range(0.5, 1.0)
			return
		var q := clampf(t / (cfg.buildTime * rule().get("build", 1.0)), 0, 1); data.next -= dt
		if data.next <= 0.0: data.next = lerpf(0.72, 0.065, pow(q, 0.7)); Ses.tick(p, q)
		if q >= data.esik: fire(false)
	func _fire(test: bool, g: float, v: String) -> void:
		var p = Korku.yakin_petek()
		if p == null: p = O.YER.radiator
		Ses.steam(null if test else p, g); O.toz.emit(p + Vector3(0.1, 0.2, 0.6), Vector3(1, 0.35, 0.1), 110, 4.5); O.oyuncu.shake(0.08 if v == "hizli" else 0.05, 0.25)
		if v == "hizli": O.later(0.5, func(): Ses.steam(null if test else p, g * 0.7, 1568)); O.flash_cut = 1.1
		var u: Dictionary = O.dunya.vana; O.dunya.n("valve").position = p + Vector3(0.05, 0.2, 0.6); u.floor = p.y - 0.55; u.fly = true; u.vel = Vector3(3.6, 2.6, 0.5); O.strobe = {"t": 0.0, "n": cfg.strobes, "on": cfg.strobeOn, "off": cfg.strobeOff}
		if O.zone == "salon": O.S.f.lampOff = 1

class Telefon extends Tetik:
	func _update(_dt: float) -> void:
		var g: Dictionary = O.oyuncu.gaze(O.YER.phone)
		if O.zone != "salon" or O.S.stage == 4 or g.d > cfg.radius or not O.home_power() or O.ringing() or O.hold.phone > O.time: cancel(); return
		if not building: begin(); data.sure = randf_range(1.8, cfg.lingerTime); data.c = Ses.crackle(O.YER.phone, cfg.lingerTime)
		if t >= data.sure: fire(false)
	func _cancel() -> void:
		if data.get("c") != null: Ses.kes(data.c, 0.05)
	func _fire(test: bool, g: float, v: String) -> void:
		var p = null if test else O.YER.phone5 if O.zone in ["daire5", "karanlik"] else O.YER.phone; Ses.bell(p, g)
		if v == "cift": O.later(0.36, func(): Ses.bell(p, g * 0.8))
		O.oyuncu.request_fov(cfg.fov, cfg.fovSpeed, cfg.fovHold); O.oyuncu.shake(0.03, 0.25); O.clock_target -= cfg.clockBackMin; O.clock_jump = 1.0
