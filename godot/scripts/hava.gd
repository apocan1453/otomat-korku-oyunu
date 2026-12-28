class_name Hava
extends Node
## Oyunun havası. Tek bir gerilim değeri (0-1) uğultuyu, kalp atışını, sisi, kararmayı ve lambaların titremesini birlikte sürer.
## Kaynağını göstermeyen sesler rastgele aralıkla gelir; bazen de hiçbir şey gelmez, bina susar.

## [en erken aşama, ağırlık]
const SESLER := {"fisilti": [1, 3], "tirnak": [1, 3], "inilti": [1, 3], "sessizlik": [1, 1], "kosma": [2, 3], "surukleme": [2, 2], "yayli": [2, 2], "kutu": [3, 1]}

var gerilim := 0.0
var lamba := 1.0 ## bütün lambaların çarpanı
var ortam: Environment
var son := ""
var _sonraki := 0.0
var _kalp := 0.0
var _titreme := 0.0
var _titreme_sonraki := 0.0
var _hedef := 1.0
var _adim := 0.0

func kur() -> void: gerilim = 0.0; _sonraki = randf_range(18.0, 35.0); _titreme_sonraki = randf_range(15.0, 40.0)

func guncelle(dt: float) -> void:
	var sakin: bool = O.f("clockStopped") or O.olay.sahte != null
	var h: float = clampf(maxf(O.tension * 0.7, maxf(O.dread, O.pusu.dalma * 0.6)) + O.S.stage * 0.05, 0.0, 1.0)
	gerilim += ((h * 0.4 if sakin else h) - gerilim) * O.k(0.5 if h > gerilim else 0.9, dt)
	_lamba(dt); _gorunum()
	if dinliyor(): return
	_kalp -= dt
	if gerilim > 0.5 and _kalp <= 0.0 and O.korku.silence_at == 0.0:
		var g := (gerilim - 0.5) * 2.0; _kalp = lerpf(1.15, 0.55, g); Ses.kalp(lerpf(0.08, 0.42, g))
	if O.time > _sonraki and not sakin and O.time - O.korku.last_fire > 5.0 and O.korku.builder == null and not O.olay.busy() and O.frozen <= 0.0: cal(sec())

func _process(_dt: float) -> void:
	if O.state == "menu": lamba = 1.0

## Oyuncunun kulağıyla çözdüğü anlarda (vuruş, tık, telefon) hiçbir ses eklenmez.
func dinliyor() -> bool: return O.hold.knock > O.time or O.hold.phone > O.time or O.bath != null or O.ringing()

func sec() -> String:
	var l := []
	for a in SESLER:
		if O.S.stage >= SESLER[a][0] and a != son:
			for i in SESLER[a][1]: l.append(a)
	return l.pick_random()

func _duvar() -> Vector3: # oyuncunun yanındaki ya da arkasındaki duvarın içi
	var h: Vector3 = O.oyuncu.head; var y: Vector3 = O.oyuncu.ahead().rotated(Vector3.UP, [PI / 2, -PI / 2, PI].pick_random()); return h + y * (O.dunya.ray_distance(h, y, 4.0) + 0.15) + Vector3(0, randf_range(-0.7, 0.3), 0)

func cal(ad: String) -> void:
	var h: Vector3 = O.oyuncu.head; var yan := Vector3(randf_range(-2.5, 2.5), 0, randf_range(-2.5, 2.5))
	match ad:
		"fisilti": Ses.fisilti(h - O.oyuncu.ahead() * randf_range(0.6, 1.6))
		"tirnak": Ses.tirnak(_duvar())
		"kosma": Ses.kosma(h + yan + Vector3(0, 1.9, 0), h - yan + Vector3(0, 1.9, 0))
		"surukleme": Ses.surukleme(h + yan + Vector3(0, 2.1, 0))
		"inilti": Ses.inilti(h + yan * 2.0 + Vector3(0, randf_range(-4, 4), 0))
		"yayli": Ses.yayli(lerpf(0.10, 0.22, gerilim))
		"kutu": Ses.kutu(h + yan.normalized() * 5.0 + Vector3(0, randf_range(-1, 3), 0))
		"sessizlik": Ses.duck(0.0, 3.0, 6.0); O.later(randf_range(7.0, 10.0), func(): if not dinliyor(): Ses.tirnak(_duvar()))
	son = ad; _sonraki = O.time + randf_range(20.0, 62.0) * lerpf(1.15, 0.65, gerilim)

func _lamba(dt: float) -> void: # şebeke hiç tam oturmaz; ara sıra ışık çöker gibi olur
	if O.time > _titreme_sonraki: _titreme = randf_range(0.35, 1.4); _titreme_sonraki = O.time + randf_range(25.0, 80.0) * lerpf(1.1, 0.5, gerilim)
	if _titreme > 0.0:
		_titreme -= dt; _adim -= dt
		if _adim <= 0.0: _adim = randf_range(0.04, 0.14); _hedef = 1.0 - randf_range(0.0, 0.8) * Ayar.flas()
	else: _hedef = 0.95 + 0.05 * sin(O.time * 13.0) * sin(O.time * 2.7)
	lamba = lerpf(lamba, _hedef, O.k(28, dt))

func cok(sn: float) -> void: _titreme = sn; _adim = 0.0 ## ışıklar bir an çöker

func _gorunum() -> void:
	ortam.fog_density = lerpf(0.024, 0.055, gerilim); ortam.adjustment_saturation = lerpf(0.86, 0.62, gerilim); ortam.adjustment_contrast = lerpf(1.02, 1.07, gerilim)

## Ekran kenarı: gerilimle daralır, nefes alır gibi oynar.
func kararma() -> float: return gerilim * 0.12 + sin(O.time * lerpf(1.1, 2.2, gerilim)) * 0.05 * gerilim
