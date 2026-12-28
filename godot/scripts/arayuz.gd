class_name Arayuz
extends CanvasLayer
## HUD, notlar, tuş takımı, defter, menü, ayarlar ve hata ayıklama paneli. Bütün arayüz kodla kurulur.

const AMBER := Color("e0a24a")
const KEMIK := Color("d8cfbd")
const SOLUK := Color("a89e8b")

var _mono := SystemFont.new()
var _serif := SystemFont.new()
var _tema := Theme.new()

var _ekran: ColorRect
var _donuk: TextureRect
var _hud: Control
var _ipucu: Control
var _ipucu_yazi: Label
var _hedef: Label
var _pil: ColorRect
var _pil_kap: Control
var _basinc: Label
var _toast: Label
var _mesaj: Label
var _altyazi: VBoxContainer
var _kart: VBoxContainer
var _kart_b: Label
var _kart_a: Label
var _perde: ColorRect
var _modal: Control
var _menu: Control
var _ayarlar: Control
var _son: Control
var _debug: PanelContainer
var _dbg_yazi: Label
var debug_acik := false
var _mesaj_t := 0.0
var _hud_t := 0.0
var _toast_t := 0.0
var _altlar := []
var _sekme := 0
var _alanlar: VBoxContainer
var _sekmeler: HBoxContainer
var _onceki_ipucu := ""

func _ready() -> void:
	_mono.font_names = ["Consolas", "Courier New", "monospace"]; _serif.font_names = ["Georgia", "Times New Roman", "serif"]
	_tema.default_font_size = 15; _tema_kur()
	_donuk = TextureRect.new(); _donuk.visible = false; _donuk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _donuk.stretch_mode = TextureRect.STRETCH_SCALE; _tam(_donuk, self)
	_ekran = ColorRect.new(); var m := ShaderMaterial.new(); m.shader = load("res://shaders/ekran.gdshader"); _ekran.material = m; _tam(_ekran, self)
	_hud_kur()
	_mesaj = _yazi("", 17); _mesaj.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _mesaj.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _mesaj.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; _golge(_mesaj); add_child(_mesaj); _yer(_mesaj, 0.5, 0.85, -310, -120, 310, 0); _mesaj.modulate.a = 0
	_altyazi = VBoxContainer.new(); _altyazi.alignment = BoxContainer.ALIGNMENT_END; _altyazi.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_altyazi); _yer(_altyazi, 1, 1, -300, -200, -26, -58)
	_kart = VBoxContainer.new(); _kart.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_kart); _yer2(_kart, 0, 0.3, 1, 0.3, 0, 0, 0, 120); _kart_b = _yazi("", 54, AMBER); _kart_a = _yazi("", 17); _kart.modulate.a = 0
	for l in [_kart_b, _kart_a]: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _golge(l); _kart.add_child(l)
	_modal = Control.new(); _modal.theme = _tema; _tam(_modal, self); _modal.visible = false
	_perde = ColorRect.new(); _perde.color = Color.BLACK; _perde.modulate.a = 0; _tam(_perde, self)
	_menu_kur(); _ayar_kur(); _son_kur(); _debug_kur()

# ---- Küçük yardımcılar ----
func _tam(c: Control, ata: Node) -> void: c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; ata.add_child(c)
func _yer(c: Control, ax: float, ay: float, l: float, t: float, r: float, b: float) -> void: _yer2(c, ax, ay, ax, ay, l, t, r, b)
func _yer2(c: Control, x0: float, y0: float, x1: float, y1: float, l: float, t: float, r: float, b: float) -> void:
	c.anchor_left = x0; c.anchor_top = y0; c.anchor_right = x1; c.anchor_bottom = y1; c.offset_left = l; c.offset_top = t; c.offset_right = r; c.offset_bottom = b
func _yazi(t: String, boy := 15, renk := KEMIK, font: Font = null) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", boy); l.add_theme_color_override("font_color", renk); l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if font: l.add_theme_font_override("font", font)
	return l
func _golge(l: Label) -> void: l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75)); l.add_theme_constant_override("outline_size", 5)
func _kutu(zemin: Color, kenar: Color, ic := 10, cizgi := 1, yaricap := 3) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = zemin; s.border_color = kenar; s.set_border_width_all(cizgi); s.set_corner_radius_all(yaricap); s.content_margin_left = ic; s.content_margin_right = ic; s.content_margin_top = ic * 0.7; s.content_margin_bottom = ic * 0.7; return s
func _tema_kur() -> void:
	var n := _kutu(Color("1c1811"), Color("5a4d38"), 13); var h := _kutu(Color("241f16"), AMBER, 13); var d := _kutu(Color("14110c"), Color("3a3225"), 13); var o := _kutu(Color(0, 0, 0, 0), AMBER, 13, 2)
	for t in ["Button", "OptionButton"]:
		_tema.set_stylebox("normal", t, n); _tema.set_stylebox("hover", t, h); _tema.set_stylebox("pressed", t, h); _tema.set_stylebox("disabled", t, d); _tema.set_stylebox("focus", t, o); _tema.set_color("font_color", t, KEMIK); _tema.set_color("font_hover_color", t, KEMIK); _tema.set_color("font_disabled_color", t, SOLUK)
	_tema.set_stylebox("panel", "PopupMenu", _kutu(Color("17140f"), Color("4a4132")))
	_tema.set_stylebox("grabber_area", "HSlider", _kutu(AMBER, AMBER, 3)); _tema.set_stylebox("grabber_area_highlight", "HSlider", _kutu(AMBER, AMBER, 3)); _tema.set_stylebox("slider", "HSlider", _kutu(Color("3b3326"), Color("3b3326"), 3))
func _dugme(t: String, fn: Callable, ana := false) -> Button:
	var b := Button.new(); b.text = t; b.pressed.connect(fn)
	if ana:
		b.add_theme_stylebox_override("normal", _kutu(AMBER, AMBER, 24)); b.add_theme_stylebox_override("hover", _kutu(Color("f0b762"), AMBER, 24)); b.add_theme_stylebox_override("pressed", _kutu(Color("f0b762"), AMBER, 24)); b.add_theme_font_size_override("font_size", 17)
		for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(c, Color("1a1206"))
	return b
func _bosalt(c: Node) -> void:
	for q in c.get_children(): c.remove_child(q); q.queue_free()

# ---- HUD ----
func _hud_kur() -> void:
	_hud = Control.new(); _tam(_hud, self); _hud.visible = false
	var nokta := ColorRect.new(); nokta.color = Color(KEMIK, 0.55); nokta.mouse_filter = Control.MOUSE_FILTER_IGNORE; _hud.add_child(nokta); _yer(nokta, 0.5, 0.5, -1.5, -1.5, 1.5, 1.5)
	var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation", 8); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; _hud.add_child(h); _yer(h, 0.5, 0.56, -500, 0, 500, 26); _ipucu = h; h.visible = false
	var e := _yazi("E", 13, KEMIK, _mono); e.add_theme_stylebox_override("normal", _kutu(Color(0, 0, 0, 0.55), Color("8d8473"), 7)); h.add_child(e); _ipucu_yazi = _yazi(""); _golge(_ipucu_yazi); h.add_child(_ipucu_yazi)
	_hedef = _yazi("", 16); _golge(_hedef); _hedef.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _hedef.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; _hud.add_child(_hedef); _yer(_hedef, 0, 1, 26, -90, 426, -22)
	_pil_kap = ColorRect.new(); _pil_kap.color = Color(KEMIK, 0.16); _hud.add_child(_pil_kap); _yer(_pil_kap, 0, 1, 26, -103, 116, -100); _pil = ColorRect.new(); _pil.color = AMBER; _pil_kap.add_child(_pil)
	_basinc = _yazi("", 14, Color("f0b9a2")); _golge(_basinc); _basinc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _hud.add_child(_basinc); _yer(_basinc, 0.5, 0, -200, 22, 200, 44)
	_toast = _yazi("", 13, SOLUK); _golge(_toast); _toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; _hud.add_child(_toast); _yer(_toast, 1, 1, -426, -44, -26, -24); _toast.modulate.a = 0

func say(t: String, sn: float) -> void: _mesaj.text = t; _mesaj.modulate.a = 1.0; _mesaj_t = maxf(sn, 1.0 + t.length() * 0.065) # uzun yazı ekranda daha uzun kalır
func toast(t: String) -> void: _toast.text = t; _toast.modulate.a = 1.0; _toast_t = 2.2
func show_card(n: int) -> void:
	_kart_b.text = "%d. %s" % [n, Gorevler.ASAMA[n][0]]; _kart_a.text = Gorevler.ASAMA[n][1]
	var w := create_tween(); w.tween_property(_kart, "modulate:a", 1.0, 1.1); w.tween_interval(3.4); w.tween_property(_kart, "modulate:a", 0.0, 1.1)
func ipucu_yaz(t: String) -> void:
	if t != _onceki_ipucu: _onceki_ipucu = t; _ipucu_yazi.text = t
	_ipucu.visible = t != ""
func basinc(ac: bool) -> void:
	_basinc.visible = ac
	if ac: var t := maxi(0, ceili(O.pressure)); _basinc.text = "Basınç: %d:%02d   %d / 4 vana" % [t / 60, t % 60, O.S.vclosed]
func karart(h: float, sn: float) -> void:
	if sn <= 0.0: _perde.modulate.a = h
	else: create_tween().tween_property(_perde, "modulate:a", h, sn)
func dondur(r: Image) -> void: ## fotoğraf çekilirken ekrandaki son görüntüyü tut
	_donuk.visible = r != null
	if r: _donuk.texture = ImageTexture.create_from_image(r)

func _process(dt: float) -> void:
	if O.state != "pause":
		if _mesaj_t > 0.0: _mesaj_t -= dt
		elif _mesaj.modulate.a > 0.0: _mesaj.modulate.a = maxf(0.0, _mesaj.modulate.a - dt / 0.35)
	if _toast_t > 0.0: _toast_t -= dt
	else: _toast.modulate.a = maxf(0.0, _toast.modulate.a - dt / 0.4)
	_mesaj.visible = not _ayarlar.visible; _kart.visible = not _ayarlar.visible; _altyazi.visible = not _ayarlar.visible
	_altyazi_guncelle()
	_hud_t -= dt
	if _hud_t > 0.0: return
	_hud_t = 0.12
	var ol: Olaylar = O.olay
	var k: float = (0.62 + O.tension * 0.2 + ((ol.level * 0.6 + ol.press * 0.35) if ol else 0.0)) * Ayar.d.claustro * 2.0 + (0.0 if O.state == "menu" else O.dread * 0.6 + O.hava.kararma() * minf(1.0, Ayar.d.claustro * 2.0)); if O.hava: (_ekran.material as ShaderMaterial).set_shader_parameter("gren", lerpf(0.07, 0.12, O.hava.gerilim))
	(_ekran.material as ShaderMaterial).set_shader_parameter("karartma", clampf(k, 0, 1))
	if O.state == "play": _hedef.text = O.adim().goal.call(); _pil.size = Vector2(90.0 * O.S.battery, 3); _pil_kap.modulate.a = 1.0 if O.flash_on or O.S.battery < 0.3 else 0.25
	if debug_acik: _debug_yaz()

# ---- Altyazı ----
func _yon(p) -> String:
	if p == null: return ""
	var y: Oyuncu = O.oyuncu; var d: Vector3 = p - y.head
	if d.length() < 1.3: return " yanında"
	if absf(d.y) > 1.9 and absf(d.y) > Vector2(d.x, d.z).length() * 0.6: return " yukarıda" if d.y > 0 else " aşağıda"
	var a := atan2(d.x * cos(y.yaw) - d.z * sin(y.yaw), -d.x * sin(y.yaw) - d.z * cos(y.yaw))
	return " önünde" if absf(a) < 0.7 else " arkanda" if absf(a) > 2.4 else " sağda  →" if a > 0 else " solda  ←"
func caption(t: String, p = null) -> void:
	if not Ayar.d.captions or O.state != "play": return
	for q in _altlar:
		if q.t == t: q.tam = t + _yon(p); q.son = O.time + 2.2; _altyazi_ciz(); return
	_altlar.append({"t": t, "tam": t + _yon(p), "son": O.time + 2.2})
	if _altlar.size() > 3: _altlar.pop_front()
	_altyazi_ciz()
func _altyazi_ciz() -> void:
	_bosalt(_altyazi)
	for q in _altlar: var l := _yazi(q.tam); l.size_flags_horizontal = Control.SIZE_SHRINK_END; l.add_theme_stylebox_override("normal", _kutu(Color(0, 0, 0, 0.72), Color(0, 0, 0, 0), 10, 0)); _altyazi.add_child(l)
func _altyazi_guncelle() -> void:
	var n := _altlar.size()
	if n == 0: return
	_altlar = _altlar.filter(func(q): return q.son > O.time and Ayar.d.captions)
	if _altlar.size() != n: _altyazi_ciz()

# ---- Açılır pencereler ----
func open_modal(ic: Control, ek := {}) -> void:
	O.modal = ek; _bosalt(_modal); var p := ColorRect.new(); p.color = Color(0, 0, 0, 0.66); _tam(p, _modal); p.mouse_filter = Control.MOUSE_FILTER_STOP
	var c := CenterContainer.new(); _tam(c, _modal); c.add_child(ic); _modal.visible = true; _ipucu.visible = false; O.oyun.fare(false)
func close_modal(sessiz := false) -> void:
	if O.modal == null: return
	var m = O.modal; O.modal = null; _modal.visible = false; _bosalt(_modal)
	if not sessiz:
		O.oyun.fare(true)
		if m.has("after") and m.after.is_valid(): m.after.call()

func _kagit(gen: float) -> Array: # [dış, içerik]: uzun not ekrana sığmazsa kaydırılır
	var dis := PanelContainer.new(); var s := _kutu(Color("cfc3a2"), Color("cfc3a2"), 38, 0, 0); s.content_margin_top = 30; s.shadow_color = Color(0, 0, 0, 0.6); s.shadow_size = 24; dis.add_theme_stylebox_override("panel", s)
	var k := ScrollContainer.new(); k.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; dis.add_child(k); var v := VBoxContainer.new(); v.custom_minimum_size.x = gen; v.add_theme_constant_override("separation", 4); k.add_child(v)
	var sigdir := func(): k.custom_minimum_size = Vector2(gen + 4, minf(v.get_combined_minimum_size().y, get_viewport().get_visible_rect().size.y * 0.86 - 60))
	v.minimum_size_changed.connect(sigdir); sigdir.call_deferred(); return [dis, v]
func _govde(t: String, boy: int, renk: Color, font: Font) -> Label: var l := _yazi(t, boy, renk, font); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; return l
func _kagit_dugme(t: String, fn: Callable) -> Button: var b := _dugme(t, fn); b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; b.add_theme_stylebox_override("normal", _kutu(Color("3a2d1b"), Color("3a2d1b"), 13)); b.add_theme_color_override("font_color", Color("efe4c6")); return b
func _bosluk(h: float) -> Control: var c := Control.new(); c.custom_minimum_size.y = h; return c

func _not(id: String, geri = null) -> Control:
	var q := _kagit(490); var v: VBoxContainer = q[1]; var n: Dictionary = Notlar.LISTE[id]; var kalin := FontVariation.new(); kalin.base_font = _serif; kalin.variation_embolden = 0.7
	v.add_child(_govde(n.t, 20, Color("211a11"), kalin)); v.add_child(_govde(n.k, 13, Color("6b5836"), _serif)); v.add_child(_bosluk(10)); _not_govde = _govde(Notlar.metin(id), 17, Color("211a11"), _serif); v.add_child(_not_govde); v.add_child(_bosluk(12))
	v.add_child(_kagit_dugme("Deftere dön" if geri != null else "Bırak (E)", geri if geri != null else func(): close_modal())); return q[0]
func read_note(id: String, sonra := Callable()) -> void:
	Ses.paper(); var yeni: bool = not O.has(id)
	if yeni: O.S.notes.append(id)
	open_modal(_not(id), {"after": sonra})
	if yeni: O.dunya.apply_world(); O.progress()
## Pusu için: notun gövdesi bir an değişir, sonra aynen geri gelir.
var _not_govde: Label
func not_acik() -> bool: return O.modal != null and is_instance_valid(_not_govde) and _not_govde.is_inside_tree()
func not_degis(yazi: String, sn: float) -> void:
	var l := _not_govde; var eski := l.text; l.custom_minimum_size.y = l.size.y; l.text = yazi; l.add_theme_font_size_override("font_size", 40); l.add_theme_color_override("font_color", Color("8e1d16"))
	await get_tree().create_timer(sn, false).timeout
	if is_instance_valid(l): l.text = eski; l.add_theme_font_size_override("font_size", 17); l.add_theme_color_override("font_color", Color("211a11"))
func sars() -> void: ## açık pencere darbe almış gibi titrer
	var w := create_tween(); var g: float = 16.0 * Ayar.d.shake
	for i in 6: w.tween_property(_modal, "position", Vector2(randf_range(-g, g), randf_range(-g, g)) * (1.0 - i / 6.0), 0.035)
	w.tween_property(_modal, "position", Vector2.ZERO, 0.04)
func foto(resim: Texture2D, baslik: String, metin: String, sonra := Callable()) -> void:
	Ses.paper(); var q := _kagit(490); var v: VBoxContainer = q[1]; var r := TextureRect.new(); r.texture = resim; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.custom_minimum_size = Vector2(400, 300); r.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; var m := ShaderMaterial.new(); m.shader = load("res://shaders/foto_ekran.gdshader"); r.material = m
	v.add_child(_govde(baslik, 20, Color("211a11"), _serif)); v.add_child(r); v.add_child(_bosluk(8)); v.add_child(_govde(metin, 17, Color("211a11"), _serif)); v.add_child(_bosluk(8)); v.add_child(_kagit_dugme("Bırak (E)", func(): close_modal())); open_modal(q[0], {"after": sonra})

func open_book() -> void:
	var s: Dictionary = O.adim(); var dis := PanelContainer.new(); dis.add_theme_stylebox_override("panel", _kutu(Color("14110c"), Color("4a4132"), 32, 1, 4)); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 34); dis.add_child(h)
	var L := VBoxContainer.new(); L.custom_minimum_size.x = 370; L.add_theme_constant_override("separation", 7); h.add_child(L); var R := VBoxContainer.new(); R.custom_minimum_size.x = 420; h.add_child(R)
	L.add_child(_yazi("%d. %s" % [O.S.stage, Gorevler.ASAMA[O.S.stage][0]], 22, AMBER)); L.add_child(_govde(s.goal.call(), 18, KEMIK, null))
	for q in s.subs: var bitti: bool = q[1].call(); var t: String = q[0].call() if q[0] is Callable else q[0]; L.add_child(_govde(("●  " if bitti else "○  ") + t, 15, Color("7f7768") if bitti else Color("cfc6b4"), null))
	var a := str(O.S.stage); var kalan: int = O.S.hints[a]
	if s.id in O.S.hinted: var l := _govde(s.hint.call(), 15, KEMIK, null); l.add_theme_stylebox_override("normal", _kutu(Color("221c12"), Color("221c12"), 14)); L.add_child(l)
	else:
		var b := _dugme("İpucu kullan (kalan %d)" % kalan if kalan else "Bu aşamada ipucu kalmadı", func(): O.S.hints[a] -= 1; O.S.hinted.append(s.id); O.kaydet(true); open_book()); b.disabled = kalan <= 0; b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; L.add_child(b)
	L.add_child(_yazi("Kalan ipucu: %d   Yedek pil: %d" % [O.S.hints[a], O.S.cells], 13, SOLUK)); var kp := _dugme("Kapat (Tab)", func(): close_modal()); kp.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; L.add_child(kp)
	R.add_child(_yazi("İpucu defteri", 22, AMBER))
	if O.S.notes.is_empty(): R.add_child(_govde("Okuduğun notlar ve duyduğun kayıtlar burada toplanır.", 13, SOLUK, null))
	var k := ScrollContainer.new(); k.custom_minimum_size.y = minf(460, O.S.notes.size() * 46.0); k.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; R.add_child(k); var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; k.add_child(v)
	for id in O.tersi(O.S.notes):
		if not Notlar.LISTE.has(id): continue
		var b := _dugme(Notlar.LISTE[id].t, func(): open_modal(_not(id, open_book))); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_child(b)
		var g := _yazi(Notlar.LISTE[id].k.split(",")[0] + "  ", 13, SOLUK); g.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; g.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; b.add_child(g); g.set_anchors_preset(Control.PRESET_FULL_RECT)
	open_modal(dis)

func keypad(baslik: String, cevap: String, tamam: Callable) -> void:
	var n := cevap.length(); var dis := PanelContainer.new(); dis.add_theme_stylebox_override("panel", _kutu(Color("1b1d1c"), Color("4b504c"), 20, 1, 6)); var v := VBoxContainer.new(); v.custom_minimum_size.x = 260; v.add_theme_constant_override("separation", 9); dis.add_child(v)
	v.add_child(_govde(baslik, 14, Color("b9b3a3"), null)); var cik := _yazi("", 34, Color("e7b25a"), _mono); cik.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; cik.add_theme_stylebox_override("normal", _kutu(Color("060806"), Color("060806"))); v.add_child(cik)
	var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 7); g.add_theme_constant_override("v_separation", 7); v.add_child(g); var d := {"v": "", "mesgul": false}
	var goster := func(): cik.text = " ".join((d.v + "_".repeat(n - d.v.length())).split(""))
	goster.call(); var kimlik := {}
	var bas := func(r: int):
		if d.mesgul: return
		Ses.click(null, 0.35, 1900 + r * 60); d.v = d.v.left(-1) if r < 0 else d.v + str(r); goster.call()
		if d.v.length() < n: return
		d.mesgul = true
		if d.v == cevap:
			Ses.lock(null); await get_tree().create_timer(0.35, false).timeout
			if O.modal != null and is_instance_valid(dis) and dis.is_inside_tree(): close_modal(); tamam.call()
		else:
			cik.add_theme_color_override("font_color", Color("ff6a52")); Ses.thud(null, 0.4); await get_tree().create_timer(0.65, false).timeout
			if is_instance_valid(cik): d.v = ""; d.mesgul = false; cik.add_theme_color_override("font_color", Color("e7b25a")); goster.call()
	for r in [1, 2, 3, 4, 5, 6, 7, 8, 9, -1, 0]: var b := _dugme("Sil" if r < 0 else str(r), func(): bas.call(r)); b.custom_minimum_size = Vector2(82, 48); b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_override("font", _mono); b.add_theme_font_size_override("font_size", 18); g.add_child(b)
	v.add_child(_dugme("Vazgeç (Esc)", func(): close_modal())); kimlik.pad = bas; open_modal(dis, kimlik)

# ---- Menü ----
func _perdeli(renk: Color) -> Control:
	var c := Control.new(); c.theme = _tema; _tam(c, self); var g := Gradient.new(); g.set_color(0, renk); g.set_color(1, Color(renk, 0.05)); g.add_point(0.5, Color(renk, 0.75)); var t := GradientTexture2D.new(); t.gradient = g; var r := TextureRect.new(); r.texture = t; r.stretch_mode = TextureRect.STRETCH_SCALE; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _tam(r, c); r.mouse_filter = Control.MOUSE_FILTER_STOP; return c
var _m_devam: Button
var _m_yeni: Button
var _m_bilgi: Label
var _silme_onayi := false
func _menu_kur() -> void:
	_menu = _perdeli(Color(0.02, 0.016, 0.012, 0.94)); var v := VBoxContainer.new(); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 14); _menu.add_child(v); _yer2(v, 0.08, 0, 0.08, 1, 0, 0, 480, 0)
	v.add_child(_yazi("Otomat", 96, AMBER)); v.add_child(_govde("17 Aralık 1978. Gece yarısı. Bir evrak memurusun. İşin basit: boş bir apartmandaki Daire 4'e bir teslim tutanağı bırakıp çıkacaksın. Ama bu binada zaman geriye akıyor ve kapı arkandan kilitleniyor.", 16, KEMIK, null))
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 18); v.add_child(g)
	for q in [["W A S D", "Yürü"], ["Shift", "Koş"], ["Fare", "Bak"], ["E", "Etkileşim: kapı, otomat, vana, not, ahize"], ["F / R", "El feneri / pil değiştir"], ["Tab / J", "Görev ve ipucu defteri"], ["Esc / O", "Duraklat, ayarlar"], ["F3 / H", "Debug paneli"]]: g.add_child(_yazi(q[0], 14, AMBER, _mono)); g.add_child(_yazi(q[1], 14))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); v.add_child(h); _m_devam = _dugme("Devam et", func(): O.oyun.basla(O.kayit_oku()), true); _m_yeni = _dugme("Yeni oyun", _yeni_oyun, true); h.add_child(_m_devam); h.add_child(_m_yeni); h.add_child(_dugme("Ayarlar", open_settings)); h.add_child(_dugme("Çık", func(): get_tree().quit()))
	_m_bilgi = _yazi("", 13, SOLUK); v.add_child(_m_bilgi); v.add_child(_govde("Ani yüksek sesler ve kısa ışık çakmaları içerir. Kulaklıkla oyna, sesi önce kısık ayarla.", 13, SOLUK, null)); menu_yenile()
func menu_yenile() -> void:
	var k = O.kayit_oku(); _m_devam.visible = k != null; _silme_onayi = k == null; _m_yeni.text = "Yeni oyun"; _m_bilgi.visible = k != null
	if k != null: _m_bilgi.text = "Kayıt: %d. aşama, %s. Süre %s." % [k.stage, Gorevler.ASAMA[k.stage][0], sure(k.runTime)]
func _yeni_oyun() -> void:
	if not _silme_onayi: _silme_onayi = true; _m_yeni.text = "Kayıt silinecek, yine de başla"; return
	O.kayit_sil(); O.oyun.basla(null)
static func sure(s: float) -> String:
	var h := int(s / 3600); var m := int(fmod(s, 3600) / 60); return "%d sa %d dk" % [h, m] if h else "%d dk %d sn" % [m, int(fmod(s, 60))]
func oyuna_gec() -> void: _menu.visible = false; _hud.visible = true

func _son_kur() -> void:
	_son = Control.new(); _son.theme = _tema; _tam(_son, self); _son.visible = false; var z := ColorRect.new(); z.color = Color.BLACK; _tam(z, _son); z.mouse_filter = Control.MOUSE_FILTER_STOP
func son_ekran() -> void:
	_hud.visible = false; _mesaj_t = 0.0; _mesaj.modulate.a = 0; karart(1.0, 1.4); await get_tree().create_timer(2.6).timeout
	var c := CenterContainer.new(); _tam(c, _son); var v := VBoxContainer.new(); v.custom_minimum_size.x = 520; v.add_theme_constant_override("separation", 20); c.add_child(v)
	var a := _govde("Kapıyı açtın ve kendini yine o gece, binanın önünde buldun. Elinde aynı evrak var, içeri henüz girmemişsin. Bu sefer girmemeye karar verdin. Evrakı yırtıp attın ve yürüyüp gittin. Arkanda Daire 4'ün ışığı söndü.", 17, KEMIK, null); var kul := 15
	for q in O.S.hints.values(): kul -= q
	var b := _govde("Süre %s.  Defter %d / %d.  İpucu %d.  Karanlıkta kayboluş %d." % [sure(O.run_time), O.S.notes.size(), Notlar.LISTE.size(), kul, O.S.faints], 13, SOLUK, null)
	for l in [a, b]: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(l)
	var d := _dugme("Baştan oyna", func(): O.oyun.yeniden(), true); d.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(d); _son.visible = true

# ---- Ayarlar ----
var _a_baslik: Label
var _a_devam: Button
var _a_cik: Button
func _ayar_kur() -> void:
	_ayarlar = _perdeli(Color(0.02, 0.016, 0.012, 0.97)); _ayarlar.visible = false; var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); _ayarlar.add_child(v); _yer2(v, 0.05, 0.05, 0.05, 0.95, 0, 0, 660, 0)
	_a_baslik = _yazi("Ayarlar", 50, AMBER); v.add_child(_a_baslik); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 12); v.add_child(h); _a_devam = _dugme("Devam et", close_settings, true); h.add_child(_a_devam); _a_cik = _dugme("Ana menüye dön", func(): O.oyun.yeniden()); h.add_child(_a_cik)
	_sekmeler = HBoxContainer.new(); _sekmeler.add_theme_constant_override("separation", 6); v.add_child(_sekmeler); var k := ScrollContainer.new(); k.size_flags_vertical = Control.SIZE_EXPAND_FILL; k.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(k); _alanlar = VBoxContainer.new(); _alanlar.size_flags_horizontal = Control.SIZE_EXPAND_FILL; _alanlar.add_theme_constant_override("separation", 12); k.add_child(_alanlar)

func _sekme_listesi() -> Array:
	var yz := func(x): return "%d%%" % roundi(x * 100)
	var kt := [["dusuk", "Düşük"], ["orta", "Orta"], ["yuksek", "Yüksek"], ["ultra", "Ultra"]]; var ot := [["auto", "Ön ayara göre"]] + kt
	return [
		["Ses", [{"k": "master", "t": "Ana Ses", "f": yz, "s": 0.05}, {"k": "ambience", "t": "Ambiyans", "f": yz, "s": 0.05}, {"k": "scarePeak", "t": "Jumpscare Pik", "f": yz, "s": 0.05, "d": "Yalnızca ani patlamaların seviyesi."},
			{"k": "soundMode", "t": "Ses Modu", "o": [["kulaklik", "Kulaklık"], ["hoparlor", "Hoparlör"]], "d": "Kulaklık sesin yönünü daha belirgin verir."}, {"k": "silence", "t": "Sessizlik Penceresi", "d": "Jumpscare sonrası mutlak sessizlik. Final inişi her zaman sessiz biter."},
			{"b": "Stres testini çal", "t": "Stres Testi", "d": "Beş patlamayı aynı anda çalar, tepe değeri ölçer.", "act": _stres}]],
		["Grafik", [{"k": "quality", "t": "Kalite Ön Ayarı", "o": kt, "d": "Seçince aşağıdaki grafik ayarlarını da ön ayara döndürür."}, {"k": "resolution", "t": "Çözünürlük Ölçeği", "f": func(x): return "%.2fx" % x, "s": 0.05}, {"k": "shadows", "t": "Gölge Kalitesi", "o": ot}, {"k": "bloom", "t": "Bloom", "d": "Yalnızca ampul, lamba ve flaşlarda hafif hale."},
			{"k": "sharpness", "t": "Doku Keskinliği", "o": ot}, {"k": "fpsLimit", "t": "VSync / FPS Sınırı", "o": [[0, "VSync (ekran hızı)"], [30, "30 FPS"], [60, "60 FPS"], [120, "120 FPS"]]}, {"k": "fullscreen", "t": "Tam Ekran"}]],
		["Kamera ve kontroller", [{"k": "sensitivity", "t": "Fare Hassasiyeti", "f": func(x): return "%.2fx" % x, "s": 0.05}, {"k": "invertY", "t": "Y Ekseni Ters"}, {"k": "fov", "t": "Temel FOV", "f": func(x): return "%d°" % x, "s": 1.0}, {"k": "scareZoom", "t": "Jumpscare Zoom", "d": "Telefon patlamasındaki ani daralma."},
			{"k": "shake", "t": "Kamera Sarsıntısı", "f": yz, "s": 0.05}, {"k": "torchSway", "t": "El Feneri Sallantısı", "f": yz, "s": 0.05}]],
		["Erişilebilirlik", [{"k": "flashReduce", "t": "Flaş Azaltma", "f": yz, "s": 0.05, "d": "Lamba çakmalarının ve kapı flaşının şiddetini düşürür."}, {"k": "canavar", "t": "Takip Eden Yaratık", "d": "Kapatırsan kısa takip bölümleri hiç gelmez."}, {"k": "captions", "t": "Altyazı / Ses Göstergesi", "d": "Önemli sesleri yönüyle birlikte yazar."}, {"k": "claustro", "t": "Klostrofobi Modu", "f": yz, "s": 0.05, "d": "Ekran kenarlarındaki karartma. Daralma hissi rahatsız ediyorsa düşür."}]],
		["Kayıt", [{"b": "Varsayılanlara dön", "t": "Varsayılanlara Dön", "d": "Yalnızca ayarları sıfırlar, ilerlemen kalır.", "act": func(_b, n): Ayar.sifirla(); n.text = "Ayarlar varsayılana döndü."},
			{"b": "İlerlemeyi sil", "t": "Bulmaca / Save Sıfırla", "d": "Görevleri, notları ve bulmacaları siler, ayarların kalır.", "act": func(b, _n):
				if not b.has_meta("emin"): b.set_meta("emin", true); b.text = "Eminim, ilerlemeyi sil"; return
				O.state = "reset"; O.kayit_sil(); O.oyun.yeniden()}]]]

func _sekme_ciz() -> void:
	_bosalt(_sekmeler); _bosalt(_alanlar); var L := _sekme_listesi()
	for i in L.size():
		var b := _dugme(L[i][0], func(): _sekme = i; _sekme_ciz())
		if i == _sekme: b.add_theme_color_override("font_color", AMBER); b.add_theme_stylebox_override("normal", _kutu(Color("241f16"), AMBER, 13))
		_sekmeler.add_child(b)
	for q in L[_sekme][1]:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 20); _alanlar.add_child(h); var t := VBoxContainer.new(); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; t.add_theme_constant_override("separation", 1); h.add_child(t); t.add_child(_yazi(q.t, 16))
		if q.has("d"): t.add_child(_govde(q.d, 13, SOLUK, null))
		var c := VBoxContainer.new(); c.custom_minimum_size.x = 250; h.add_child(c)
		if q.has("act"): var n := _yazi("", 13, AMBER); var b := _dugme(q.b, func(): pass); b.pressed.connect(func(): q.act.call(b, n)); c.add_child(b); c.add_child(n)
		elif q.has("o"):
			var s := OptionButton.new(); c.add_child(s)
			for i in q.o.size():
				s.add_item(q.o[i][1])
				if q.o[i][0] == Ayar.d[q.k]: s.select(i)
			s.item_selected.connect(func(i):
				Ayar.ayarla(q.k, q.o[i][0])
				if q.k == "quality": _sekme_ciz.call_deferred())
		elif q.has("f"):
			var r := HBoxContainer.new(); c.add_child(r); var s := HSlider.new(); s.min_value = Cfg.SINIR[q.k][0]; s.max_value = Cfg.SINIR[q.k][1]; s.step = q.s; s.value = Ayar.d[q.k]; s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; s.custom_minimum_size.y = 26; r.add_child(s); var o := _yazi(q.f.call(Ayar.d[q.k]), 14); o.custom_minimum_size.x = 52; o.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; r.add_child(o)
			s.value_changed.connect(func(x): o.text = q.f.call(x); Ayar.ayarla(q.k, x))
		else:
			var b := Button.new(); b.toggle_mode = true; b.button_pressed = Ayar.d[q.k]; b.text = "Açık" if Ayar.d[q.k] else "Kapalı"; b.add_theme_stylebox_override("pressed", _kutu(AMBER, AMBER, 13)); b.add_theme_color_override("font_pressed_color", Color("1a1206")); b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN; b.custom_minimum_size.x = 92; c.add_child(b)
			b.toggled.connect(func(x): b.text = "Açık" if x else "Kapalı"; Ayar.ayarla(q.k, x))

func _input(e: InputEvent) -> void: # oyun duraklatılmışken ana sahne girdi almaz
	if O.state == "pause" and e.is_action_pressed("duraklat") and not e.is_echo(): close_settings(); get_viewport().set_input_as_handled()

func menu_open() -> bool: return _ayarlar.visible
func open_settings() -> void:
	var ic: bool = O.state == "pause"; _a_baslik.text = "Duraklatıldı" if ic else "Ayarlar"; _a_devam.text = "Devam et" if ic else "Geri"; _a_cik.visible = ic; _sekme_ciz(); _ayarlar.visible = true; _menu.visible = false; _hud.visible = false; _a_devam.grab_focus()
func close_settings() -> void:
	_ayarlar.visible = false
	if O.state == "pause": O.oyun.surdur(); _hud.visible = true
	elif O.state == "menu": _menu.visible = true
func _stres(b: Button, n: Label) -> void:
	b.disabled = true; n.text = "Çalıyor…"; Ses.process_mode = Node.PROCESS_MODE_ALWAYS; Ses.unhush(); Ses.boom(null, 1.0); Ses.chain_flash(null, 0.95); Ses.slam(null, 1.0); Ses.slam(null, 1.0, 0.34); Ses.glass(null, 0.34); Ses.steam(null, 0.95); Ses.bell(null, 1.0); var tepe := -80.0; var t := 0.0
	while t < 2.2: await get_tree().process_frame; t += get_process_delta_time(); tepe = maxf(tepe, Ses.tepe)
	Ses.process_mode = Node.PROCESS_MODE_INHERIT
	if is_instance_valid(b): b.disabled = false; n.text = "Tepe %.1f dB" % tepe

# ---- Hata ayıklama ----
func _debug_kur() -> void:
	_debug = PanelContainer.new(); _debug.theme = _tema; _debug.visible = false; _debug.add_theme_stylebox_override("panel", _kutu(Color(0.03, 0.035, 0.03, 0.9), Color("3c4a3c"), 12)); add_child(_debug); _yer2(_debug, 1, 0, 1, 1, -322, 12, -12, -12); var k := ScrollContainer.new(); k.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; _debug.add_child(k)
	var v := VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_theme_constant_override("separation", 4); k.add_child(v); _dbg_yazi = _yazi("", 12, Color("b9d3b4"), _mono); v.add_child(_dbg_yazi)
	var ek := func(t: String, fn: Callable, ata: Node): var b := _dugme(t, func(): if O.state == "play": fn.call()); b.focus_mode = Control.FOCUS_NONE; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.add_theme_font_size_override("font_size", 12); ata.add_child(b)
	var i := 0
	for id in Cfg.KORKU: var n := i; ek.call("%d  %s" % [n + 1, Cfg.KORKU[id].label], func(): O.korku.liste[n].fire(true), v); i += 1
	ek.call("0  Stres testi (hepsi)", func(): O.korku.hepsi(), v)
	for id in Cfg.OLAY: ek.call("+  " + Cfg.OLAY[id].label, func():
		if not O.olay.tetikle(id, true): O.say("Bu olay şu an, bulunduğun yerde başlatılamıyor.", 2.5), v)
	for id in Pusu.AD: ek.call("!  " + Pusu.AD[id], func(): O.pusu.vur(id), v)
	for id in Siluet.AD: ek.call("#  " + Siluet.AD[id], func():
		if not O.siluet.goster(id, true): O.say("Silüet bulunduğun yerden gösterilemiyor.", 2.5), v)
	ek.call("*  Takip eden yaratık", func():
		if not Canavar.KAPILAR.keys().any(func(k): return O.canavar.baslat(k)): O.say("Yaratık yalnızca yakınındaki, kilitli olmayan ve bakmadığın bir kapının ardından çıkar.", 3), v)
	ek.call("Tetikleyicileri ve sayaçları sıfırla", func(): O.korku.sifirla(); O.S.sc = {}; O.S.hz = {}; O.olay.by = {}; O.olay.son = -99.0, v)
	var h := HFlowContainer.new(); v.add_child(h)
	for a in 5: ek.call("Aşama %d" % (a + 1), func(): O.jump_stage(a + 1), h)
	v.add_child(_govde("Sahneye tıklamak imleci kilitler. Panel açıkken 1-5 tetikler, 0 stres testi.", 12, Color("83987f"), null))
func debug_degis() -> void:
	debug_acik = not debug_acik; _debug.visible = debug_acik
	if O.state == "play" and O.modal == null: O.oyun.fare(not debug_acik)
func _debug_yaz() -> void:
	if O.P.is_empty(): _dbg_yazi.text = "Oyun başlamadı"; return
	var p: Vector3 = O.oyuncu.pos; _dbg_yazi.text = "Tepe dB          %.1f\nSes              %d / %d\nFOV              %.2f\nFPS              %d\nÇizim çağrısı    %d\nÇözünürlük       %.2fx\nAşama / adım     %d / %s\nKaranlık / pil   %.2f / %.2f\nGerilim          %.2f\nKonum            %.1f %.1f %.1f %s" % [Ses.tepe, Ses.birimler.size(), Ses.TAVAN, O.oyuncu.fov_simdi, Engine.get_frames_per_second(), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), get_viewport().scaling_3d_scale, O.S.stage, O.adim().id, O.dread, O.S.battery, O.tension, p.x, p.y, p.z, O.zone]
