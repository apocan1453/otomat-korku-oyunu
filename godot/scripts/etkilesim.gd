class_name Etkilesim
extends Node
## E tuşuyla kullanılan her şey. Kayıt: { at, act, label, on, reach, skip, bonus } (hepsi Callable; reach sayı).

var liste := []
var odak = null

func kur() -> void:
	var W: Dunya = O.dunya; var K: Dictionary = W.kapi; var V := func(x, y, z): return func(): return Vector3(x, y, z)
	var yer := func(ad): return func(): return W.n(ad).global_position
	var f := func(k): return O.f(k)
	liste = [
		_kapi(K.main, func(): return not O.f("peeped"), func(): return "Kapıyı dene", func(): deny(O.YER.door, "Kapı kilitli. Dışarıdan ses geldi, önce kapının deliğinden bak." if O.f("signed") else "Kapı arkandan kilitlenmiş, açılmıyor. Önce işini bitir.")),
		_kapi(K.salon), _kapi(K.kitchen),
		_kapi(K.balcony, func(): return not O.f("balOpen"), func(): return "Balkonun kilidini aç" if O.f("balKey") else "Balkon kapısını dene", func():
			if not O.f("balKey"): deny(K.balcony.kol(), "Balkon kilitli. Anahtarın yeri salondaki vitrinin üstündeki notta yazıyor."); return
			Ses.lock(K.balcony.kol()); O.set_flag("balOpen"); O.say("Kilit açıldı.", 2)),
		_kapi(K.back, func(): return not O.f("rec2"), func(): return "Kapıyı dene", func(): deny(K.back.kol(), "Arka oda içeriden kilitli. Şimdilik açılmıyor.")),
		_kapi(K.meter, func(): return not O.f("meterOpen"), func(): return "Sayaç odasının kilidini aç" if O.f("mailKey") else "Metal kapıyı dene", func():
			if not O.f("mailKey"): deny(K.meter.kol(), "Sayaç odası kilitli. Anahtarı bulman lazım."); return
			Ses.lock(K.meter.kol()); O.set_flag("meterOpen")),
		_kapi(K.d6, func(): return not O.f("d6open"), func(): return "Daire 6'nın kilidini aç" if O.f("d6key") else "Kapıyı dene", func():
			if not O.f("d6key"): deny(K.d6.kol(), "Daire 6 kilitli. Anahtarı çatıdaki odada asılı."); return
			Ses.lock(K.d6.kol()); O.set_flag("d6open")),
		_kapi(K.roof, func(): return not O.f("roofOpen"), func(): return "Asma kilide bak", func(): O.ui.keypad("Çatı kapısı. Daire 5 ve 6'daki kâğıtlardaki dört rakamı düz gir.", O.kod("roof"), func():
			O.set_flag("roofOpen"); O.say("Asma kilit elinde kaldı."))),
		_kapi(K.dark, func(): return not O.f("tersOk"), func(): return "Kapıyı dene", func(): deny(K.dark.kol(), "Karanlık oda kilitli. Önce salondaki altı eşyayı ters çevir.")),
		{"at": V.call(0.18, 2.8, 5.42), "on": func(): return not O.f("gateOpen"), "label": func(): return "Parmaklık (demir kapı) kilidi", "act": func():
			if O.S.stage < 2 or not O.f("rec1"): deny(Vector3(0.2, 2.8, 5.4), "Üst kata çıkan demir kapı. Üç rakamlı şifresini henüz bilmiyorsun."); return
			O.ui.keypad("Demir kapı. Telefonda duyduğun üç sayıyı tersten gir.", O.kod("gate"), func():
				Ses.creak(Vector3(0.8, 2.8, 5.4), 0.6, 1.6); O.set_flag("gateOpen"))},
		# aşama 1
		{"at": V.call(-3.7, 0.8, -3.9), "on": func(): return not O.f("placed") or (O.f("fisE") and O.f("fisS") and O.f("fisG") and not O.f("signed")), "label": func(): return "Tutanağı mühürle" if O.f("placed") else "Evrakı bırak", "act": _masa},
		{"at": V.call(2.78, 1.5, -4.46), "on": func(): return not O.f("fisS"), "label": func(): return "Kilitli dolap", "act": func(): O.ui.keypad("Mutfak dolabı. Üç rakam. Şifrenin ne olduğu yandaki notta yazıyor.", O.kod("water"), func():
			O.S.notes.append("fisS"); O.set_flag("fisS"); O.say("Dolap açıldı. Su fişini aldın."))},
		{"at": V.call(2.39, 1.38, -6.86), "label": func(): return "Su saatine bak", "act": func(): var w: String = O.birlestir(O.P.water); O.say("Saat 00%s gösteriyor ve geriye sayıyor. Son üç rakam: %s." % [w, w], 4)},
		{"at": func(): return W.n("frame").position + Vector3(0, -0.24, 0.05), "on": func(): return not O.f("balKey"), "reach": 2.1, "label": func(): return "Resmin arkasına bak", "act": func():
			Ses.click(W.n("frame").position, 0.5, 3400); O.set_flag("balKey"); O.say("Resmin arkasında balkon anahtarını buldun.")},
		{"at": yer.call("gas"), "on": func(): return not O.f("fisG"), "label": func(): return "Havagazı fişini al", "act": func():
			Ses.paper(); O.S.notes.append("fisG"); O.set_flag("fisG"); O.say("Havagazı fişini aldın.")},
		{"at": yer.call("switch"), "label": func(): return "Lamba anahtarı", "act": func():
			Ses.click(W.n("switch").position, 0.5, 1800)
			if not O.home_power(): O.say("Elektrik yok.", 2)
			else: O.S.f.lampOff = 0 if O.f("lampOff") else 1},
		{"at": func(): return O.YER.phone, "label": func(): return "Cevap ver" if O.ringing() and not O.f("banyo") else "Telefonu aç", "act": func(): telefon(4)},
		{"at": V.call(-1.65, 0.6, -5.72), "on": func(): return O.f("placed") and not O.f("stamp"), "reach": 1.9, "label": func(): return "Mühür çekmecesi", "act": func(): O.ui.keypad("Mühür çekmecesi. Takvimdeki gün ve ay, dört rakam, tersten.", "2171", func():
			O.set_flag("stamp"); O.say("Mührü aldın. Şimdi salondaki masada tutanağı mühürle."))},
		{"at": V.call(1.2, -2.35, -3.49), "on": func(): return O.f("safeOpen") and not O.f("leverUp"), "label": func(): return "Kolu kaldır", "act": func():
			if O.fis_geri_sayisi() < 3: deny(null, "Kol kıpırdamıyor. Önce üç fişi yerlerine koymalısın."); return
			Ses.thud(Vector3(1.2, -2, -3.5), 0.9); O.set_flag("leverUp"); O.otomat.left = 0.0; O.say("Elektrik kesildi. Sırada en üst kattaki merdiven ışığı saati var.", 5)},
		# aşama 2
		{"at": V.call(1.48, 1.9, 1.05), "reach": 1.5, "on": func(): return O.S.stage >= 2, "label": func(): return "Sayaçlara bak", "act": func(): O.say("Altı elektrik sayacı. İçlerindeki disklere bak: beşi dönüyor, biri duruyor. Altlarındaki numara daireyi gösteriyor.", 4)},
		{"at": func(): return O.YER.hatch, "on": func(): return O.S.stage >= 2 and K.hatch.t == 0.0, "label": func(): return "Mazgalı (demir ızgarayı) aç", "act": func(): O.korku.liste[0].fire(false)},
		{"at": func(): return W.n("lever").global_position + Vector3(0, 0.15, 0.05), "on": func(): return O.f("meterOpen") and not O.f("board1"), "label": func(): return "Kolu indir", "act": _kol},
		# aşama 3
		{"at": yer.call("d6key"), "on": func(): return not O.f("d6key"), "label": func(): return "Daire 6 anahtarını al", "act": func():
			Ses.click(null, 0.5, 3600); O.set_flag("d6key"); O.say("Daire 6'nın anahtarını aldın. Daire 6 bir kat aşağıda.", 2.6)},
		{"at": V.call(1.3, 4.65, -3.38), "on": func(): return not O.f("handle"), "label": func(): return "Alet dolabı", "act": func(): O.ui.keypad("Alet dolabı. Üç borudaki vuruş sayılarını sırayla gir.", O.kod("knocks"), func():
			O.set_flag("handle"); O.say("Vana kolunu aldın. Artık vanaları çevirebilirsin."))},
		# aşama 4
		{"at": K.d5.kol, "skip": func(): return K.d5.col, "reach": 1.9, "on": func(): return O.S.stage >= 4, "label": func(): return "Kapıyı it" if K.d5.t < 1.0 else "Kapıyı kapat", "act": func():
			var p: Vector3 = K.d5.kol(); var ac: bool = K.d5.t < 1.0; K.d5.ayarla(1.0 if ac else 0.0, 0.6); Ses.creak(p, 0.6, 1.4)
			if not ac: O.later(1.6, func(): Ses.thud(p, 0.6))},
		{"at": func(): return O.YER.phone5, "on": func(): return O.S.stage >= 4, "label": func(): return "Cevap ver" if O.ringing() else "Telefonu aç", "act": func(): telefon(5)},
		# aşama 5
		{"at": yer.call("safe"), "on": func(): return not O.f("safeOpen"), "label": func(): return "Kasa", "act": func(): O.ui.keypad("Kasa. Üç fişin mühür numarası, sonra duran sayacın dairesi. Hepsi defterde.", O.kod("safe"), func():
			O.set_flag("safeOpen")
			O.later(0.4, func(): O.ui.read_note("son", func(): O.say("Kasada bir de anahtar vardı: en üst kattaki ışık saatinin anahtarı.", 4))))},
		{"at": V.call(1.45, 8.2, 1.375), "on": func(): return not O.f("clockStopped"), "label": func(): return "Merdiven ışığı saatini durdur" if O.f("leverUp") else "Merdiven ışığı saati", "act": func():
			if not O.f("leverUp"): deny(null, "Saat durmuyor. Önce fişleri yerine koy, sonra bodrumdaki kolu kaldır." if O.f("safeOpen") else "Merdiven ışığının saati. Kutusu kilitli."); return
			Ses.lock(Vector3(1.4, 8.2, 1.4)); O.otomat.left = 0.0; O.set_flag("clockStopped"); Ses.ambience(0.25, 6); O.say("Saat durdu. Şimdi aşağı in ve sokak kapısından çık.", 5)},
		{"at": func(): return O.YER.street, "reach": 1.9, "label": func(): return "Dışarı çık" if O.olay.sahte != null else "Sokak kapısı", "act": _sokak},
		{"at": yer.call("zarf"), "reach": 2.2, "on": func(): return W.n("zarf").visible, "label": func(): return "Zarfı aç", "act": func():
			Ses.paper(); W.n("zarf").visible = false; O.say(Olaylar.ZARF[int(O.S.hz.get("mektup", 1)) % 4], 5)},
		{"at": yer.call("calendar"), "reach": 1.3, "label": func(): return "Takvime bak", "act": func(): O.say(["Takvim: 17 Aralık 1978, Pazar.", "Takvim 16 Aralık olmuş. Az önce 17 yazıyordu, zaman geriye gidiyor.", "Takvim 15 Aralık olmuş. Bir gün daha geriye gitti.", "Takvim 14 Aralık olmuş. Bir gün daha geriye gitti.", "Takvim 13 Aralık olmuş. Sen bu binaya dört gün sonra geleceksin."][O.S.stage - 1], 4)},
	]
	for i in 7: var p: Vector3 = W.n("buttons_%d" % i).position; _ek({"at": func(): return p, "label": func(): return "Merdiven ışığını yak", "act": func(): O.isik.bas(p)})
	for i in 4:
		_ek({"at": yer.call("brk_%d" % i), "on": func(): return not O.f("fisE"), "label": func(): return "Şalter " + O.ROMA[i], "act": _salter1.bind(i)})
		_ek({"at": yer.call("fuses_%d" % i), "on": func(): return O.S.stage >= 2 and not O.f("fu%d" % i) and (i < 3 or K.hatch.t > 0.0), "label": func(): return ["Yeşil", "Kırmızı", "Mavi", "Sarı"][i] + " sigortayı al", "act": func():
			Ses.click(null, 0.5, 3000); O.set_flag("fu%d" % i); O.say("%d amperlik %s sigortayı aldın." % [O.SIGORTA[i].a, O.SIGORTA[i].n], 2.4)})
		_ek({"at": yer.call("sock_%d" % i), "on": func(): return O.f("meterOpen") and not O.f("board1"), "label": func(): return "%s yuvası: %s" % [O.P.loads[i], "boş" if O.S.sock[i] < 0 else O.SIGORTA[O.S.sock[i]].n], "act": _yuva.bind(i)})
		_ek({"at": yer.call("sw_%d" % i), "on": func(): return O.f("board1") and not O.f("board2"), "label": func(): return "%d. şalter (%d)" % [i + 1, O.P.meters[i]], "act": _salter2.bind(i)})
		_ek({"at": yer.call("line_%d" % i), "on": func(): return O.S.stage == 3 and not (i in O.S.turned), "label": func(): return "%d numaralı vanayı kapat" % O.P.line[i], "act": _vana.bind(i)})
	for q in [["fisE", Vector3(-0.6, 1.6, -6.2)], ["fisS", Vector3(2.78, 1.5, -4.46)], ["fisG", Vector3(4.6, 1.42, -4.4)]]:
		_ek({"at": func(): return q[1], "on": func(): return O.f("safeOpen") and not O.f("r" + q[0][3]), "label": func(): return Notlar.LISTE[q[0]].t + "ni geri bırak", "act": _fis_geri.bind(q[0], q[1])})
	for i in 6:
		_ek({"at": yer.call("boxes_%d" % i), "on": func(): return not O.f("mailKey"), "label": func(): return "Posta kutusu %d" % (i + 1), "act": _posta.bind(i)})
		_ek({"at": yer.call("tersyer_%d" % i), "on": func(): return O.S.stage == 4 and not O.f("tersOk"), "label": func(): return "%s: %s, çevir" % [["Çerçeve", "Sandalye", "Bardak", "Takvim", "Saat", "Vazo"][i], "baş aşağı" if O.S.ters[i] else "düz"], "act": _ters.bind(i)})
	for q in [[Vector3(-5.55, 0.6, -4.1), "I", 0], [Vector3(-3.2, 4.05, -2.8), "II", 1], [Vector3(1.42, 7.75, -2.8), "III", 2]]:
		_ek({"at": func(): return q[0], "on": func(): return O.S.stage == 3 and not O.f("handle"), "reach": 1.6, "label": func(): return "Boruyu dinle (%s. rakam)" % q[1], "act": _dinle.bind(q[0], q[2])})
	for i in 3:
		_ek({"at": yer.call("bal_%d" % i), "on": func(): return O.f("roofOpen") and not O.f("balanced"), "label": func(): return "%s vanası (%d. diş)" % ["ABC"[i], O.S.bal[i]], "act": _denge.bind(i)})
		_ek({"at": yer.call("photos_%d" % i), "on": func(): return O.f("tersOk") and W.n("photos_%d" % i).has_meta("resim"), "label": func(): return "%d. fotoğrafa bak" % (i + 1), "act": func(): O.ui.foto(W.n("photos_%d" % i).get_meta("resim"), "%d. fotoğraf" % (i + 1), "Buradaki filmi aldın." if O.f("ng%d" % i) else "Binadan bir yer. Neresi olduğunu bul, film orada yerde duruyor.")})
		_ek({"at": yer.call("negs_%d" % i), "reach": 2.2, "on": func(): return W.n("negs_%d" % i).visible, "label": func(): return "Filmi al", "act": func():
			Ses.paper(); O.set_flag("ng%d" % i); O.say("Bir film şeridi aldın. Fotoğraftaki yer burası.", 4)})
		_ek({"at": V.call(O.TEPSI[i], 4.27, 6.4), "on": func(): return O.S.stage == 4 and not O.f("banyo") and O.S.bath < 3, "label": func(): return ("Kâğıdı çıkar" if O.bath.i == i else O.BANYOLAR[i]) if O.bath != null else O.BANYOLAR[i] + " tepsisine koy", "act": _tepsi.bind(i)})
	for y in O.SAFT: _ek({"at": V.call(1.54, y + 1.1, 1.2), "label": func(): return "Asansör", "act": func(): deny(Vector3(1.5, y + 1.1, 1.2), "Asansör bozuk. Ama kapısı içeriden titriyor.")})
	for q in [[0.0, 3, "Daire 3'ün kapısını çal"], [3.4, 5, "Daire 5'in kapısını çal"]]:
		_ek({"at": V.call(-1.5, q[0] + 1.05, 1.62), "on": func(): return q[1] == 3 or O.S.stage < 4, "label": func(): return q[2], "act": func():
			var p := Vector3(-1.5, q[0] + 1.2, 1.45); Ses.thud(p, 0.45); O.later(0.28, func(): Ses.thud(p, 0.4))
			O.later(1.5, func(): O.say("Cevap yok. Bu dairede kimse yaşamıyor." if O.S.stage < 3 else "Biraz sonra içeriden biri aynı şekilde iki kez vurdu."))})
	for i in O.PILLER.size():
		_ek({"at": func(): return O.PILLER[i], "on": func(): return not (i in O.S.picked), "reach": 2.15, "label": func(): return "Pil al", "act": func():
			O.S.picked.append(i); O.S.cells += 1; Ses.click(null, 0.4, 2800); W.apply_world(); O.say("Yedek pil. Toplam %d. R ile takılır." % O.S.cells, 2.6); O.kaydet(true)})
	for id in Notlar.LISTE:
		if Notlar.LISTE[id].has("at"): _ek({"at": func(): return Notlar.LISTE[id].at, "on": func(): return Notlar.acik(id), "label": func(): return "Oku: " + Notlar.LISTE[id].t, "reach": 2.15, "bonus": func(): return 0.0 if O.has(id) else 0.012, "act": func(): O.ui.read_note(id)})

func _ek(q: Dictionary) -> void: liste.append(q)
func deny(p, y: String) -> void: Ses.click(p, 0.6, 880); O.say(y)

func _kapi(d, kilitli = null, kl = null, ka = null) -> Dictionary:
	return {"at": d.kol, "skip": func(): return d.col, "reach": 1.9, "label": func(): return "Kapıyı kapat" if d.t > 0.0 else kl.call() if kilitli != null and kilitli.call() else "Kapıyı aç", "act": func():
		if d.t == 0.0 and kilitli != null and kilitli.call(): ka.call(); return
		var p: Vector3 = d.kol(); var ac: bool = d.t == 0.0; d.ayarla(1.0 if ac else 0.0); Ses.creak(p, 0.45, 1)
		if not ac: O.later(1.0 / d.speed, func(): Ses.thud(p, 0.6))}

func guncelle() -> void:
	odak = null; var en := 0.9; var y: Oyuncu = O.oyuncu
	if O.modal == null and O.frozen <= 0.0:
		for i in liste:
			var p: Vector3 = i.at.call(); var g := y.gaze(p)
			if g.dot <= 0.9 or g.d > i.get("reach", Cfg.ERISIM) or (i.has("on") and not i.on.call()): continue
			var puan: float = g.dot + (i.bonus.call() if i.has("bonus") else 0.0)
			if puan > en and not O.dunya.sight_blocked(y.head, p, i.skip.call() if i.has("skip") else null): en = puan; odak = i
	O.ui.ipucu_yaz(odak.label.call() if odak != null else "")

func kullan() -> void:
	guncelle()
	if odak != null: odak.act.call()

# ---- Aşama 1 ----
func _masa() -> void:
	if O.f("placed") and not O.f("stamp"): O.say("Üç fiş tamam ama mühür lazım. Mühür salondaki vitrinin çekmecesinde."); return
	if not O.f("placed"): Ses.paper(); O.set_flag("placed"); O.say("Evrakı bıraktın. Masada sana yazılmış bir kâğıt var, oku."); return
	Ses.thud(Vector3(-3.7, 0.8, -3.9), 0.5); O.S.notes.append("tutanak"); O.set_flag("signed"); O.say("Tutanağı mühürledin. Altında senin imzan zaten varmış.", 3); O.later(3.2, elektrik_kes)

func elektrik_kes() -> void:
	O.S.f.cut = 1; Ses.thud(Vector3(0, 1.5, -6), 0.7); Ses.click(null, 0.8, 1700); O.strobe = {"t": 0.0, "n": 2, "on": 0.09, "off": 0.28}; O.say("Işıklar kesildi. Biri daire kapısına vurdu.", 5)
	O.later(1.4, func():
		Ses.thud(O.YER.door, 0.9)
		O.later(0.45, func(): Ses.thud(O.YER.door, 0.9)))
	O.knock = 9.0; O.kaydet(true)

func _salter1(i: int) -> void:
	var p: Vector3 = O.dunya.n("brk_%d" % i).position
	if i in O.brk: return
	Ses.click(p, 0.7, 1300)
	if O.kod("breakers")[O.brk.size()] == i:
		O.brk.append(i); O.dunya.apply_world()
		if O.brk.size() == 4: O.S.f.power1 = 1; O.S.notes.append("fisE"); Ses.thud(p, 0.5); O.set_flag("fisE"); O.say("Şalterler açıldı, ışıklar geldi. Kutunun içinden elektrik fişini aldın.", 4.5)
	else:
		O.brk = []; O.dunya.apply_world(); Ses.thud(p, 0.6); O.say("Yanlış sıra, hepsi kapandı. Nottaki sırayı tersten dene." if O.has("sigorta") else "Yanlış sıra, hepsi kapandı. Doğru sıra mutfaktaki notta yazıyor.")

func _fis_geri(id: String, p: Vector3) -> void:
	var n: int = O.fis_geri_sayisi()
	if O.fis_sirasi()[n] != id: Ses.thud(p, 0.5); O.say("Sıra yanlış. En son aldığın fişi ilk bırakmalısın. Defterde en üstteki fiş, son aldığındır.", 4); return
	Ses.paper(); O.set_flag("r" + id[3]); O.say(["Birinci fiş yerinde. İki tane kaldı.", "İkinci fiş de yerinde. Bir tane kaldı.", "Üç fiş de yerinde. Şimdi bodruma in ve panonun kolunu kaldır."][n], 4)

# ---- Aşama 2 ----
func _posta(i: int) -> void:
	var p: Vector3 = O.dunya.n("boxes_%d" % i).position
	if not O.has("tebligat3"): O.say("Posta kutuları. Önce Daire 4'ün kapısının önündeki kâğıdı oku."); return
	if i + 1 == O.P.stopped: Ses.click(p, 0.6, 3000); O.set_flag("mailKey"); O.say("Sayaç odasının anahtarını buldun. Oda en alt katta.", 4); return
	Ses.thud(p, 0.6); O.isik.sondur(); O.dread = minf(0.9, O.dread + 0.18); O.say("Bu kutu boş. Işık da söndü. Hangi sayacın durduğuna yeniden bak.")

func _yuva(i: int) -> void:
	var s: Array = O.S.sock; var sec := [-1]
	for k in 4:
		if O.f("fu%d" % k) and (not (k in s) or s[i] == k): sec.append(k)
	if sec.size() < 2: O.say("Takacak sigortan yok. Önce sigortaları bul.", 2); return
	s[i] = sec[(sec.find(s[i]) + 1) % sec.size()]; Ses.click(O.dunya.n("sock_%d" % i).position, 0.6, 1700); O.dunya.apply_world(); O.kaydet(true)

func _kol() -> void:
	Ses.thud(Vector3(1.2, -2, -3.5), 0.8)
	if range(4).all(func(i): return O.S.sock[i] == O.P.amps[O.P.loads[i]]): O.set_flag("board1"); O.say("Sigortalar doğru, kol indi. Şimdi üstteki dört şalteri aç.", 4); return
	O.isik.sondur(); O.dread = minf(0.9, O.dread + 0.12); O.toz.emit(Vector3(0, -2.2, -3.4), Vector3(0, 0.3, 1), 30, 2); O.say("Kol tutmadı. Boş yuva var." if -1 in O.S.sock else "Kol tutmadı. En az bir sigorta yanlış yuvada.")

func _salter2(i: int) -> void:
	var p: Vector3 = O.dunya.n("sw_%d" % i).position
	if i in O.sw: return
	Ses.click(p, 0.8, 1200)
	if O.otomat.left > 0.0: O.sw = []; O.dunya.apply_world(); O.say("Merdiven ışığı yanarken şalter tutmuyor. Işığın sönmesini bekle."); return
	if O.salter_sirasi()[O.sw.size()] != i: O.sw = []; O.dunya.apply_world(); Ses.thud(p, 0.6); O.say("Yanlış sıra, hepsi kapandı. En büyük sayıdan başla."); return
	O.sw.append(i); O.dunya.apply_world()
	if O.sw.size() == 4: O.set_flag("board2"); Ses.thud(null, 0.6); O.say("Elektrik geldi. Yukarıda, Daire 4'te telefon çalıyor.", 5)

# ---- Aşama 3 ----
func _dinle(p: Vector3, i: int) -> void:
	if O.hold.knock > O.time: return
	var k: int = O.P.knocks[i]; O.hold.knock = O.time + k * 0.62 + 1.0; Ses.knocks(p, k, 0.5); O.say("Dinle ve vuruşları say...", k * 0.62 + 0.6)
	O.later(k * 0.62 + 0.8, func():
		O.say("%d kez vurdu. Yani %d. rakam: %d" % [k, i + 1, k], 4)
		O.set_flag("k%d" % i))

func _denge(i: int) -> void:
	if not O.f("handle"): deny(null, "Vananın kolu yok. Kol, Daire 6'daki alet dolabında."); return
	var ad := "bal_%d" % i; O.S.bal[i] = (O.S.bal[i] + 1) % 5; O.dunya.cevir(ad, 1.2); Ses.creak(O.dunya.n(ad).global_position, 0.5, 0.5); O.dunya.apply_world()
	if O.S.bal == O.P.bal: O.set_flag("balanced"); O.say("Basınç tamam. Şimdi binadaki dört kalorifer vanasını kapat. Sırası Daire 6'nın duvarında.", 5); return
	O.kaydet(true)

func _vana(i: int) -> void:
	if not O.f("balanced"): deny(null, "Vana dönmüyor. Önce çatıdaki üç göstergeyi ayarla." if O.f("handle") else "Vana kolun olmadan bunu çeviremezsin."); return
	if O.hold.valve > O.time: return
	var ad := "line_%d" % i; var p: Vector3 = O.dunya.n(ad).global_position; O.hold.valve = O.time + 0.55; var t: int = O.dunya.tur.get(ad, 0) + 1; O.dunya.tur[ad] = t; O.dunya.cevir(ad, 2.0); Ses.creak(p, 0.6, 0.6)
	if t < 3: O.say("%d / 3 tur" % t, 1.4); return
	O.dunya.tur[ad] = 0
	if O.P.line[i] != O.kod("valves")[O.S.vclosed]:
		if O.S.vclosed: O.pressure -= Cfg.BASINC.wrong
		Ses.steam(p, 0.5, 900); O.toz.emit(p, Vector3(0, 0.6, 0), 40, 2); O.say("Yanlış sıra, vana geri açıldı. Nottaki sırayı tersten uygula."); return
	O.S.turned.append(i); O.S.vclosed += 1; O.pressure = Cfg.BASINC.perValve if O.S.vclosed < 4 else 0.0; Ses.thud(p, 0.6)
	O.say("%d numaralı vana kapandı. Süre başladı, sıradakine git." % O.P.line[i] if O.S.vclosed < 4 else "Son vana da kapandı. Kalorifer sustu.", 4.5); O.dunya.apply_world(); O.progress(); O.kaydet()

func basinc(dt: float) -> void:
	var ac: bool = O.S.stage == 3 and O.S.vclosed > 0 and O.S.vclosed < 4; O.ui.basinc(ac)
	if not ac or O.modal != null: return
	if O.pressure <= 0.0 and not O.press_armed: O.pressure = Cfg.BASINC.perValve
	O.press_armed = true; O.pressure -= dt
	if O.pressure < Cfg.BASINC.warnAt:
		O.press_tick -= dt
		if O.press_tick <= 0.0: O.press_tick = lerpf(0.25, 1.1, clampf(O.pressure / 45.0, 0, 1)); Ses.tick(null, 0.2)
	if O.pressure <= 0.0:
		O.S.vclosed -= 1; O.S.turned.pop_back(); O.pressure = Cfg.BASINC.perValve if O.S.vclosed else 0.0; O.korku.liste[3].fire(false)
		O.later(2.6, func(): O.say("Süre doldu. Son kapattığın vana geri açıldı, onu yeniden kapat.", 5)); O.kaydet(true)

# ---- Aşama 4 ----
func _ters(i: int) -> void:
	O.S.ters[i] = 0 if O.S.ters[i] else 1; Ses.cal("cevir_cam" if i in [2, 5] else "cevir_esya", {"pos": O.dunya.n("tersyer_%d" % i).position, "gain": 0.5, "wet": 0.35})
	if not (0 in O.S.ters): O.set_flag("tersOk"); Ses.thud(O.dunya.kapi.dark.kol(), 0.8); Ses.click(null, 0.6, 1500); O.say("Altısı da ters. Işık yandı, karanlık odanın kapısı açıldı.", 5); return
	O.kaydet(true)

func _tepsi(i: int) -> void:
	if O.say_bayrak("ng", 3) < 3: O.say("Fotoğraf basmak için önce üç filmi bulman lazım."); return
	if O.bath != null:
		if O.bath.i != i: O.say("Kâğıt öbür tepside.", 2); return
		var t: float = O.time - O.bath.t0; var ger: int = O.P.bath[i]; O.bath = null; Ses.paper()
		if t < ger - Cfg.BANYO.early or t > ger + Cfg.BANYO.late: O.S.bath = 0; O.kaydet(true); O.say("Erken çıkardın, kâğıt boş kaldı. İlk tepsiden yeniden başla." if t < ger else "Geç çıkardın, kâğıt karardı. İlk tepsiden yeniden başla."); return
		O.S.bath += 1
		if O.S.bath < 3: O.kaydet(); O.say(["", "Birinci tepsi tamam. Kâğıtta bir oda belirmeye başladı.", "İkinci tepsi tamam. Bir tane kaldı."][O.S.bath]); return
		O.foto.son_foto(); return
	if i != 2 - O.S.bath: O.S.bath = 0; Ses.paper(); O.say("Yanlış tepsi, kâğıt karardı. Sıra: sabitleyici, durdurucu, geliştirici." if O.has("banyo") else "Yanlış tepsi, kâğıt karardı. Sırası tezgâhın üstündeki kâğıtta yazıyor."); return
	O.bath = {"i": i, "t0": O.time, "n": 0}; Ses.cal("tepsi", {"pos": Vector3(O.TEPSI[i], 4.3, 6.45), "gain": 0.35, "wet": 0.3}); O.say("Kâğıt suda. Tıkları say, süre dolunca E ile çıkar.", 2)

func banyo() -> void:
	if O.bath == null: return
	var n := int(O.time - O.bath.t0)
	if n > O.bath.n:
		O.bath.n = n; Ses.clock_tick(Vector3(O.TEPSI[O.bath.i], 4.4, 6.5))
		if Ayar.d.captions: O.say("tık %d" % n, 0.8)
	if O.time - O.bath.t0 > O.P.bath[O.bath.i] + 7 or O.zone != "karanlik": O.bath = null; O.S.bath = 0; O.say("Kâğıt tepside fazla kaldı ve karardı. İlk tepsiden yeniden başla.")

# ---- Aşama 5 ----
func _sokak() -> void:
	if O.olay.sahte != null: O.olay.cikis_kes(); return
	if O.f("clockStopped"):
		if O.finale < 5 or O.finale_busy > O.time: deny(O.YER.street, "Kilit henüz çalışmıyor. Sesler bitene kadar burada bekle."); return
		O.ui.keypad("Sokak kapısı. Tutanak numarasını tersten gir. Numara defterde.", O.kod("exit"), func():
			O.S.f.exit = 1; O.oyun.bitir()); return
	deny(O.YER.street, "Sokak kapısı kilitli. Dört rakamlı bir şifre istiyor." if O.S.stage < 5 else "Şifre henüz işe yaramıyor. Önce fişleri, kolu ve en üst kattaki saati hallet.")

# ---- Dahili hat ----
func telefon(no: int) -> void:
	if O.hold.phone > O.time: return
	var rec := 1 if no == 4 and O.f("board2") and not O.f("rec1") else 2 if no == 5 and O.f("banyo") and not O.f("rec2") else 0
	var at: Vector3 = O.YER.phone5 if no == 5 else O.YER.phone; O.hold.phone = O.time + 3.0
	if no == 5: O.dunya.ahize5 = 1.0
	else: O.dunya.ahize = 1.0
	var kapat := func(t: float): O.later(t, func():
		if no == 5: O.dunya.ahize5 = 0.0
		else: O.dunya.ahize = 0.0
		Ses.click(at, 0.5, 1100))
	if rec == 0:
		kapat.call(2.6)
		if no == 5: Ses.crackle(at, 2); O.say("Telefonda kimse konuşmuyor. Sadece bir saat sesi var.", 4); return
		if not O.home_power(): Ses.crackle(at, 1.6); O.say("Telefon çalışmıyor, elektrik yok.", 2.5); return
		Ses.murmur(2.2); O.say("Telefonda anlaşılmaz bir ses var. Konuşan sana benziyor.", 4); return
	var s = O.korku.liste[4]; var t := 0.6
	if s.ready(): s.fire(false); t = Cfg.ON_KISMA.time + s.cfg.silenceAfter + Cfg.SESSIZLIK[1] + 0.8
	if rec == 1:
		O.later(t, func():
			Ses.murmur(3.6)
			O.say("Kapıcı Rıza: \"Üst kata çıkan demir kapının şifresini tıklayarak veriyorum, say.\"", 3.6))
		var q := t + 4.2
		for i in 3:
			var n: int = O.P.rec1[i]
			O.later(q, func():
				Ses.pulses(n, 0.1)
				O.later(n * 0.34 + 0.2, func(): O.say("%d. sayı: %d" % [i + 1, n], 1.6)))
			q += n * 0.34 + 1.5
		O.later(q, func():
			Ses.murmur(2.6)
			O.say("Kapıcı Rıza: \"Bu üç sayıyı tersten gir. En son duyduğundan başla.\"", 3.6)
			O.S.notes.append("kayit1")
			O.set_flag("rec1"))
		kapat.call(q + 3.0); O.hold.phone = O.time + q + 3.0
	else:
		var P: Dictionary = O.P; O.hold.phone = O.time + t + 14.0
		O.later(t, func():
			Ses.murmur(3)
			O.say("\"Ben Daire 4'ten arıyorum. Arka odayı açtım. Kasanın şifresi fişlerin mühür numaraları.\"", 3.4))
		O.later(t + 3.8, func():
			Ses.murmur(4)
			O.say("\"Sırayla: %s, %s, %s. En sona duran sayacın daire numarasını ekle.\"" % [O.FIS[P.safe[0]], O.FIS[P.safe[1]], O.FIS[P.safe[2]]], 5))
		O.later(t + 9.0, func():
			Ses.murmur(3)
			O.say("Telefon kapandı. Konuşan senin kendi sesindi.", 4)
			O.S.notes.append("kayit2")
			O.set_flag("rec2")
			O.later(2, func(): Ses.lock(O.dunya.kapi.back.kol())))
		kapat.call(t + 12.4)
