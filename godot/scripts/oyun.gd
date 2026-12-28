extends Node3D
## Ana sahne: parçaları bağlar, kare döngüsünü ve oyun akışını yürütür.

const EN_UZUN_KARE := 0.05

var isik_kilit := false ## fotoğraf çekilirken ışıklara dokunulmaz
var _yavas := 0.0
var _kucult := 1.0

func _ready() -> void:
	O.oyun = self; O.state = "menu"; O.modal = null; O.time = 0.0; O.zone = "koridor"
	O.dunya = _ekle(Dunya.new()); O.oyuncu = _ekle(Oyuncu.new()); O.isik = _ekle(Isik.new()); O.etki = _ekle(Etkilesim.new()); O.korku = _ekle(Korku.new()); O.olay = _ekle(Olaylar.new()); O.foto = _ekle(Foto.new()); O.pusu = _ekle(Pusu.new()); O.hava = _ekle(Hava.new()); O.siluet = _ekle(Siluet.new()); O.canavar = _ekle(Canavar.new()); O.hava.ortam = $Ortam.environment; O.ui = $Arayuz; O.toz = $Toz
	O.oyuncu.kamera = $Kamera; O.isik.kamera = $Kamera; O.dunya.kur($Bina); O.isik.kur($Isiklar); O.korku.kur(); O.etki.kur()
	get_window().min_size = Vector2i(960, 600) # daha küçük pencerede küçük yazılar okunmuyor
	O.oyuncu.fov_simdi = Ayar.d.fov; Ayar.degisti.connect(_ayar); _ayar("")

func _ekle(n: Node) -> Node: add_child(n); return n
func _ayar(k: String) -> void:
	if k in ["", "quality", "resolution", "shadows", "sharpness", "bloom", "fpsLimit", "fullscreen"]: _kucult = 1.0; Ayar.grafik_uygula(get_viewport(), $Ortam.environment)

func fare(kilitle: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if kilitle and O.state == "play" and O.modal == null and not O.ui.debug_acik else Input.MOUSE_MODE_VISIBLE

# ---- Girdi ----
func _input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		if O.state == "play" and O.modal == null and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: O.oyuncu.look(e.screen_relative)
		return
	if not (e is InputEventKey) or not e.pressed or e.echo: return
	var yut := true; var rakam := -1
	if e.physical_keycode >= KEY_0 and e.physical_keycode <= KEY_9: rakam = e.physical_keycode - KEY_0
	elif e.physical_keycode >= KEY_KP_0 and e.physical_keycode <= KEY_KP_9: rakam = e.physical_keycode - KEY_KP_0
	if e.is_action("debug"): O.ui.debug_degis()
	elif O.state == "menu" and e.is_action("duraklat"):
		if O.ui.menu_open(): O.ui.close_settings()
		elif e.physical_keycode == KEY_O: O.ui.open_settings()
	elif O.state != "play": yut = false
	elif e.is_action("defter"):
		if O.modal != null: O.ui.close_modal()
		else: O.ui.open_book()
	elif O.modal != null:
		var pad: bool = O.modal.has("pad")
		if e.physical_keycode == KEY_ESCAPE or (e.is_action("etkilesim") and not pad): O.ui.close_modal()
		elif pad and rakam >= 0: O.modal.pad.call(rakam)
		elif pad and e.physical_keycode == KEY_BACKSPACE: O.modal.pad.call(-1)
		else: yut = false
	elif e.is_action("duraklat"): duraklat()
	elif e.is_action("etkilesim"): O.etki.kullan()
	elif e.is_action("fener"): _fener()
	elif e.is_action("pil"): _pil()
	elif O.ui.debug_acik and rakam >= 0 and rakam <= 5:
		if rakam == 0: O.korku.hepsi()
		else: O.korku.liste[rakam - 1].fire(true)
	else: yut = false
	if yut: get_viewport().set_input_as_handled()

func _unhandled_input(e: InputEvent) -> void: # debug paneli açıkken sahneye tıklamak imleci kilitler
	if e is InputEventMouseButton and e.pressed and O.state == "play" and O.modal == null: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_FOCUS_OUT and O.state == "play" and O.ui and not O.ui.debug_acik and not OS.has_feature("test"): duraklat()
	elif w == NOTIFICATION_WM_CLOSE_REQUEST and O.state in ["play", "pause"]: O.kaydet(true)

func _fener() -> void:
	if not O.flash_on and O.S.battery <= 0.01: Ses.click(null, 0.3, 1500); O.say("Pil bitmiş. R ile değiştir." if O.S.cells else "Pil bitmiş. Fener kapalıyken biraz toparlar."); return
	O.flash_on = not O.flash_on; Ses.click(null, 0.4, 2600 if O.flash_on else 1900)
func _pil() -> void:
	if not O.S.cells: O.say("Yedek pil yok.", 2); return
	if O.S.battery > 0.9: O.say("Pil dolu.", 2); return
	O.S.cells -= 1; O.S.battery = minf(1.0, O.S.battery + Cfg.PIL.perCell); Ses.click(null, 0.5, 2100); O.say("Pil değişti. Yedek: %d" % O.S.cells, 2.2); O.kaydet(true)

# ---- Kare döngüsü ----
func _process(ham: float) -> void:
	var dt := minf(ham, EN_UZUN_KARE); O.time += dt
	if O.state == "play": _oyna(dt); _uyarla(ham)
	elif O.state == "menu": O.oyuncu.head = $Kamera.position; O.isik.menu(); O.oyuncu.fov_guncelle(dt)
	elif O.state == "end" and not isik_kilit: O.isik.otomat(dt)
	if not isik_kilit: O.isik.guncelle(dt)
	O.dunya.ilerlet(dt)

func _oyna(dt: float) -> void:
	if O.modal == null: O.run_time += dt; O.session += dt; O.S.stageTime += dt
	if O.frozen > 0.0: O.frozen -= dt
	O.oyuncu.hareket(dt); O.oyuncu.gorus(dt); O.oyuncu.kafa(dt); O.cizelge_isle()
	if O.state != "play": return
	O.korku.guncelle(dt)
	if O.modal == null: _hayatta(dt); O.olay.final_inis()
	O.etki.basinc(dt); O.dunya.bozulmalar()
	if O.S.stage == 5 and O.zone == "arka" and not O.f("sawBack"): O.set_flag("sawBack")
	O.etki.banyo(); O.olay.guncelle(dt); O.pusu.guncelle(dt); O.hava.guncelle(dt); O.siluet.guncelle(dt); O.canavar.guncelle(dt)
	if O.S.stage == 4 and O.zone == "daire5" and not O.f("d5in"): O.set_flag("d5in")
	if O.S.stage == 4 and O.S.bath >= 3 and not O.f("banyo") and not O.photo_busy: O.set_flag("banyo")
	if O.f("tersOk") and not O.foto.hazir and O.S.stage >= 4: O.foto.duvar_fotolari()
	if O.ringing() and O.hold.phone <= O.time:
		O.ring_t -= dt
		if O.ring_t <= 0.0: O.ring_t = 4.2; Ses.ring(O.YER.phone5 if O.f("banyo") else O.YER.phone)
	if O.f("cut") and not O.f("peeped") and O.zone != "koridor":
		O.knock -= dt
		if O.knock <= 0.0: O.knock = 9.0; Ses.thud(O.YER.door, 0.9); O.later(0.45, func(): Ses.thud(O.YER.door, 0.9))
	O.etki.guncelle(); Ses.update_ambience(dt, {"tension": maxf(O.tension, O.dread), "stair": O.echoing(), "clock": O.YER.clock, "zone": O.zone, "pipes": O.S.vclosed < 4, "power": O.powered(), "gerilim": O.hava.gerilim})
	if not isik_kilit: O.isik.otomat(dt)

func _hayatta(dt: float) -> void: # pil ve karanlık
	var B := Cfg.PIL; var D := Cfg.KARANLIK
	if O.flash_on:
		O.S.battery = maxf(0.0, O.S.battery - dt / B.drain)
		if O.S.battery <= 0.0: O.flash_on = false; Ses.click(null, 0.4, 1500); O.say("Fenerin pili bitti. R ile değiştir." if O.S.cells else "Fenerin pili bitti.")
	elif O.S.battery < B.trickleMax: O.S.battery += dt * B.trickle
	var tehlike: bool = O.S.stage >= 2 and not (O.S.stage == 5 and O.f("clockStopped")) and (O.echoing() or O.zone == "daire6") and not O.lit()
	O.dread = clampf(O.dread + dt * ((D.torch if O.flash_on else D.dark) if tehlike else -D.light), 0, 1)
	if O.dread > D.warn and not O.warned: O.warned = true; O.say("Karanlıkta çok kaldın. Hemen bir ışığa git, yoksa kendini kapının önünde bulacaksın.", 4)
	if O.dread < 0.2: O.warned = false
	if O.dread >= 1.0: # ölüm yok: karanlık seni kapına geri bırakır, ilerleme korunur
		O.dread = 0.0; O.S.faints += 1; O.otomat.left = 0.0; O.ui.karart(1.0, 1.4); Ses.thud(null, 0.8); Ses.silence(1.5); O.frozen = 2.4
		O.later(1.6, func():
			O.oyuncu.place(Vector3(0.2, 0, 1.7), 0.0)
			O.ui.karart(0.0, 1.4)
			O.say("Karanlıkta fazla kaldın. Kendini yine Daire 4'ün önünde buldun. Yaptıkların duruyor.", 5)
			O.kaydet(true))

func _uyarla(dt: float) -> void: # kare hızı uzun süre düşük kalırsa çözünürlüğü kademeli azaltır
	if dt > 0.4: return
	var taban := minf(42.0, (Ayar.d.fpsLimit if Ayar.d.fpsLimit else 999) * 0.8); _yavas = _yavas + dt if Engine.get_frames_per_second() < taban else maxf(0.0, _yavas - dt)
	if _yavas > 3.0 and _kucult > 0.6: _yavas = 0.0; _kucult = maxf(0.6, _kucult * 0.85); get_viewport().scaling_3d_scale = Cfg.KADEME[Ayar.d.quality].olcek * Ayar.d.resolution * _kucult

# ---- Akış ----
func basla(kayit) -> void:
	O.S = kayit if kayit != null else O.yeni(randi() % 1000000000); O.P = O.bulmaca(O.S.seed); O.dunya.build_run(); O.dunya.apply_world(); Ses.start_ambience(); Ses.ambience(1.0, 0.1); Ses.unhush()
	O.state = "play"; O.otomat.left = 0.0; O.time = 0.0; O.pusu.kur(); O.hava.kur(); O.siluet.kur(); O.canavar.kur(); O.session = 0.0; O.run_time = O.S.runTime; O.clock_target = O.S.clock; O.clock_shift = O.S.clock; O._son_adim = O.adim().id
	var p = O.S.pos; var K: Dictionary = O.KONTROL[O.S.stage]
	if kayit != null and p != null and not O.dunya.hits(p.x, p.y, p.z): O.oyuncu.place(Vector3(p.x, p.y, p.z), p.yaw)
	else: O.oyuncu.place(K.p, K.yaw)
	for q in [["hatch", "hatch"], ["gateOpen", "gate"]]:
		if O.f(q[0]): O.dunya.kapi[q[1]].v = 1.0; O.dunya.kapi[q[1]].apply()
	if O.f("clockStopped"): Ses.ambience(0.25, 0.5); O.finale = O.olay.FINAL_Y.filter(func(y): return O.oyuncu.pos.y < y).size()
	if O.f("signed") and not O.f("cut"): O.later(2, O.etki.elektrik_kes)
	if O.f("cut") and not O.f("peeped") and O.S.sc.has("gozetleme@1"): O.S.f.peeped = 1 # patlama ile kilit arasında kapatılmış kayıt
	for q in [["safeOpen", "son"], ["banyo", "foto"]]: # not açılmadan çıkılmışsa defterden eksik kalmasın
		if (O.f(q[0]) or (q[1] == "foto" and O.S.bath >= 3)) and not O.has(q[1]): O.S.notes.append(q[1])
	O.ui.oyuna_gec(); fare(true)
	if kayit != null: O.ui.toast("Kayıttan devam"); O.ui.show_card(O.S.stage); O.progress()
	else: O.ui.show_card(1); O.say("Daire 4'tesin, kapı arkandan kilitlendi. F: fener. Tab: ne yapacağını gösterir.", 6); O.kaydet(true)

func duraklat() -> void:
	if O.state != "play": return
	O.ui.close_modal(true); O.kaydet(true); O.state = "pause"; get_tree().paused = true; O.ui.open_settings(); fare(false)
func surdur() -> void:
	if O.state != "pause": return
	O.state = "play"; get_tree().paused = false; fare(true)

func bitir() -> void:
	O.state = "end"; O.kayit_sil(); fare(false); Ses.creak(null, 0.6, 1.4); O.ui.son_ekran()
	await get_tree().create_timer(1.7).timeout; Ses.ot(null, false)
	await get_tree().create_timer(0.6).timeout; Ses.silence(600)

func yeniden() -> void: ## ana menüye dön: her şey sıfırdan kurulur
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; get_tree().paused = false; Ses.sifirla(); O.sifirla(); get_tree().reload_current_scene()
