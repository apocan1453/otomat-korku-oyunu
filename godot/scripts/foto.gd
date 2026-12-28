class_name Foto
extends Node
## Binanın içinden boş kareler: oyun motoruyla çekilir, fotoğraf kâğıdına basılır.

var hazir := false
var _mesgul := false
var _gv: SubViewport
var _kam: Camera3D

func _ready() -> void:
	_gv = SubViewport.new(); _gv.size = Vector2i(768, 576); _gv.render_target_update_mode = SubViewport.UPDATE_DISABLED; _gv.positional_shadow_atlas_size = 2048; add_child(_gv)
	_kam = Camera3D.new(); _kam.fov = 66; _kam.near = 0.05; _kam.far = 40; _gv.add_child(_kam); _kam.current = true

## Işıkları çekim için değiştirir; bu birkaç karede oyuncu ekranında son görüntü durur.
func _cek(liste: Array) -> Array:
	while _mesgul: await get_tree().process_frame
	_mesgul = true
	await RenderingServer.frame_post_draw
	O.ui.dondur(get_viewport().get_texture().get_image())
	var L: Dictionary = O.isik.l; var ad := ["flash", "fill", "otomat", "base", "salon", "room", "peep"]; var sak := {}; var film: Array = O.dunya.ns("negs", 3).map(func(m): return m.visible); var out := []
	for a in ad: sak[a] = [L[a].visible, L[a].light_energy, L[a].transform]
	O.oyun.isik_kilit = true; O.siluet.kapat(); O.canavar.kapat() # fotoğraflar boş çıkmalı
	for q in liste:
		for a in ad:
			if not (a == "room" and q[1].y > 3 and q[1].x < -1.8): L[a].visible = false
		for i in 3: O.dunya.n("negs_%d" % i).visible = false
		_kam.position = q[0]; _kam.look_at(q[1]); O.isik.nisan("flash", q[0], q[1]); O.isik.sid("flash", 26.0); L.fill.position = q[0]; O.isik.sid("fill", 3.0)
		_gv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		for i in 3: await RenderingServer.frame_post_draw
		out.append(ImageTexture.create_from_image(_gv.get_texture().get_image()))
	_gv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	for a in ad: L[a].visible = sak[a][0]; L[a].light_energy = sak[a][1]; L[a].transform = sak[a][2]
	for i in 3: O.dunya.n("negs_%d" % i).visible = film[i]
	O.oyun.isik_kilit = false; await RenderingServer.frame_post_draw; O.ui.dondur(null); _mesgul = false
	return out

func duvar_fotolari() -> void: # karanlık odadaki üç fotoğraf
	hazir = true; var t: Array = await _cek(O.P.spots.map(func(i): return O.YERLER[i]))
	for i in 3:
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/foto_duvar.gdshader"); m.set_shader_parameter("resim", t[i]); O.dunya.n("photos_%d" % i).set_surface_override_material(0, m); O.dunya.n("photos_%d" % i).set_meta("resim", t[i])

func son_foto() -> void: ## tam durduğun yerin fotoğrafı, sensiz
	O.photo_busy = true; var h: Vector3 = O.oyuncu.head; var t: Array = await _cek([[Vector3(-4.75, 5.05, 4.95), h + Vector3(0, -0.5, 0.3)]])
	if not O.has("foto"): O.S.notes.append("foto")
	O.later(0.5, func(): O.ui.foto(t[0], Notlar.LISTE.foto.t, Notlar.metin("foto"), _son_kapandi))

func _son_kapandi() -> void:
	O.later(0.9, func(): O.korku.liste[1].fire(false))
	O.later(5.2, func():
		O.photo_busy = false
		O.set_flag("banyo")
		O.say("Fotoğraf makinesi kendi kendine patladı. Salonda telefon çalıyor.", 5))
