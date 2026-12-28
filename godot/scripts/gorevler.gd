class_name Gorevler
extends RefCounted
## Görev akışı: beş aşama, sıralı adımlar. goal/subs/hint oyuncuya görünen yazılardır; hint yalnızca yön gösterir, şifre veya sıra söylemez; force/apply hata ayıklama atlaması içindir.

const ASAMA := {
	1: ["Daire 4", "Evrakı bırak, üç fişi bul."], 2: ["Elektrik kesintisi", "Bodruma in, elektriği geri getir."], 3: ["Üst katlar", "Yukarı çık, kaloriferi kapat."],
	4: ["Ters daire", "Daire 5'te sana yol gösterecek biri var."], 5: ["Çıkış", "Yaptığın her şeyi geri al ve binadan çık."]}

static var _liste := []

static func liste() -> Array:
	if _liste.is_empty(): _liste = _kur()
	return _liste

static func _hepsi(on: String, n: int) -> bool: return O.say_bayrak(on, n) == n

static func _kur() -> Array:
	var f := func(k): return func(): return O.f(k)
	var has := func(k): return func(): return O.has(k)
	return [
	{"id": "evrak", "st": 1, "goal": func(): return "Elindeki evrakı salondaki yuvarlak masaya bırak.",
		"subs": [["Evrakı masaya bırak", f.call("placed")], ["Masadaki kâğıdı oku", has.call("talimat")]],
		"done": func(): return O.f("placed") and O.has("talimat"),
		"hint": func():
			if O.f("placed"): return "Masaya bıraktığın evrakın yanında sana yazılmış bir şey var."
			return "Bir evrak nereye bırakılır? Koridorun solundaki açık kapıdan gir.",
		"force": {"placed": 1}, "notes": ["talimat"]},
	{"id": "fisler", "st": 1, "goal": func(): return "Dairedeki üç fişi bul: elektrik, su, havagazı.",
		"subs": [
			["Elektrik fişi: koridordaki sigorta kutusu", f.call("fisE")],
			["Su fişi: mutfaktaki kilitli dolap", f.call("fisS")],
			["Havagazı fişi: balkon", f.call("fisG")]],
		"done": func(): return O.f("fisE") and O.f("fisS") and O.f("fisG"),
		"hint": func():
			if not O.f("fisE") and not O.has("sigorta"): return "Koridorun ucundaki kutu bir sıra istiyor. Eski kiracı bunu yemek yediği yerde not etmiş."
			if not O.f("fisE"): return "Kiracı kapatırken ne yaptığını yazmış, sen ise açıyorsun. Notun son cümlesini yeniden oku."
			if not O.f("fisS") and not O.has("dolap"): return "Mutfaktaki kilitli dolabın yanına bir kâğıt asılmış."
			if not O.f("fisS"): return "Dolabın şifresi mutfakta, gözünün önünde akıp duruyor. Saatin hangi yöne saydığını unutma."
			if not O.has("balkon"): return "Balkon kilitli. Salondaki vitrinin üstüne bakmadın."
			if not O.f("balKey"): return "Kiracı anahtarı denizi görebileceği bir yere saklamış."
			return "Artık balkona çıkabilirsin. Gaz nereden ölçülür?",
		"force": {"fisE": 1, "power1": 1, "fisS": 1, "fisG": 1, "balKey": 1, "balOpen": 1}, "notes": ["fisE", "fisS", "fisG", "sigorta", "dolap", "balkon"]},
	{"id": "muhur", "st": 1, "goal": func(): return "Üç fiş tamam. Mührü bul, salondaki masada tutanağı mühürle.",
		"subs": [["Vitrinin kilitli çekmecesini aç", f.call("stamp")], ["Masada tutanağı mühürle", f.call("signed")]],
		"done": f.call("signed"),
		"hint": func():
			if O.f("stamp"): return "Mühür sende. Evrakı nereye bırakmıştın?"
			if not O.has("cekmece"): return "Mühür kilitli bir çekmecede. Çekmecenin önündeki kâğıda bak."
			return "Bugün ayın kaçı? Koridorda yazıyor. Bu binada tarihler de geriye akıyor.",
		"force": {"stamp": 1, "signed": 1, "cut": 1}, "notes": ["cekmece", "tutanak"]},
	{"id": "kapi", "st": 1, "goal": func(): return "Biri daire kapısına vuruyor. Kim olduğuna bak.",
		"subs": [["Kapının deliğinden bak", f.call("peeped")]],
		"done": f.call("peeped"), "hint": func(): return "Vuran her kimse kapının hemen ardında. Kapıyı açmadan da dışarıyı görebilirsin, yeter ki gözünü kaçırma.", "force": {"peeped": 1}},

	{"id": "anahtar", "st": 2, "goal": func(): return "Sayaç odasının anahtarını bul." if O.has("tebligat3") else "Kapının altından atılan kâğıdı oku.",
		"subs": [["Kapının önünde yerdeki kâğıdı oku", has.call("tebligat3")], ["Doğru posta kutusunu aç", f.call("mailKey")]],
		"done": f.call("mailKey"), "hint": func():
			if not O.has("tebligat3"): return "Kapının altından bir şey attılar, yerde duruyor."
			return "Sayaçlardaki disklere sabırla bak. Biri ötekilere uymuyor, altında da bir numara var.",
		"force": {"mailKey": 1}, "notes": ["tebligat3"]},
	{"id": "oda", "st": 2, "goal": func(): return "Bodruma in, anahtarla sayaç odasını aç.",
		"subs": [["Merdivenden en alta in", f.call("meterOpen")], ["Metal kapının kilidini aç", f.call("meterOpen")]],
		"done": f.call("meterOpen"), "hint": func(): return "Merdiven aşağıya da iniyor. Elindeki anahtar metal bir kapının.", "force": {"meterOpen": 1}},
	{"id": "faz1", "st": 2, "goal": func(): return "Dört sigortayı bul, sayaç odasındaki panoya tak, kolu indir.",
		"subs": [[func(): return "Bulunan sigorta: %d / 4" % O.say_bayrak("fu", 4), func(): return _hepsi("fu", 4)],
			["Her sigortayı kendi yuvasına tak", f.call("board1")], ["Panonun kolunu indir", f.call("board1")]],
		"done": f.call("board1"),
		"hint": func():
			if O.say_bayrak("fu", 4) < 4 and not O.has("bakim1"): return "Kapıcı sigortaları nereye koyduğunu bodruma inerken bir duvara yazmış."
			if O.say_bayrak("fu", 4) < 4: return "Bir sigorta hâlâ eksik. Kapıcının listesindeki yerlerden hangisine uğramadın?"
			if not O.has("bakim2"): return "Her sigortanın yeri belli. Sayaç odasının duvarında bir liste asılı."
			return "Yuvaların altındaki adları listeyle tek tek karşılaştır. Bir yuvaya yeniden E ile basınca takılı sigorta değişir.",
		"force": {"fu0": 1, "fu1": 1, "fu2": 1, "fu3": 1, "board1": 1, "hatch": 1}, "notes": ["bakim1", "bakim2"], "apply": func(): O.S.sock = O.P.loads.map(func(l): return O.P.amps[l])},
	{"id": "faz2", "st": 2, "goal": func(): return "Panodaki dört şalteri aç.",
		"subs": [["Şalterlerin sırasını öğren", has.call("bakim3")], ["Dördünü de aç", f.call("board2")]],
		"done": f.call("board2"), "hint": func():
			if not O.has("bakim3"): return "Şalterlerin bir sırası var. Panonun yanında yazıyor."
			if O.otomat.left > 0: return "Şalterler ışıktan hoşlanmıyor. Biraz karanlıkta beklemen gerek."
			return "Şalterlerin üstündeki sayılara bak. Kapıcının notunda hangisinden başlayacağın yazıyor.",
		"force": {"board2": 1}, "notes": ["bakim3"]},
	{"id": "hat1", "st": 2, "goal": func(): return "Elektrik geldi. Daire 4'te telefon çalıyor, git ve aç.", "subs": [["Salondaki telefonu aç", f.call("rec1")]],
		"done": f.call("rec1"), "hint": func(): return "Çalan telefonun sesini izle. Seni kendi dairene götürür.", "force": {"rec1": 1}, "notes": ["kayit1"]},
	{"id": "gate", "st": 2, "goal": func(): return "Üst kata çıkan demir kapıyı aç.", "subs": [["Üç rakamlı şifreyi gir", f.call("gateOpen")]],
		"done": f.call("gateOpen"), "hint": func(): return "Telefonda duyduğun sayılar defterinde yazılı. Rıza hangisinden başlamanı istemişti?", "force": {"gateOpen": 1}},

	{"id": "cati", "st": 3, "goal": func(): return "Çatıya çık.",
		"subs": [["Şifrenin ilk parçasını bul", func(): return O.has("tebligat5") or O.has("tebligat6")], ["Şifrenin ikinci parçasını bul", func(): return O.has("tebligat5") and O.has("tebligat6")], ["Çatı kapısını aç", f.call("roofOpen")]],
		"done": f.call("roofOpen"), "hint": func():
			if not (O.has("tebligat5") and O.has("tebligat6")): return "Kapıcı şifreyi ikiye bölmüş. Bu kattaki iki kapıya da bak."
			return "İki kâğıttaki parçaları birleştir. Hangisinin başta geldiğini kâğıtlar söylüyor. Kapıcı bu kez ters çevirmemiş.",
		"force": {"roofOpen": 1}, "notes": ["tebligat5", "tebligat6"]},
	{"id": "daire6", "st": 3, "goal": func(): return "Daire 6'ya gir.", "subs": [["Daire 6'nın anahtarını bul", f.call("d6key")], ["Daire 6'nın kilidini aç", f.call("d6open")]],
		"done": f.call("d6open"), "hint": func():
			if O.f("d6key"): return "Anahtar sende. Üstündeki numarayla aynı kapıyı bul."
			return "Anahtar çatı kapısının ardında, duvarda asılı. İçeri girince çevrene bak.",
		"force": {"d6key": 1, "d6open": 1}},
	{"id": "kol", "st": 3, "goal": func(): return "Daire 6'daki alet dolabını aç, vana kolunu al.",
		"subs": [["1. rakamı bul", f.call("k0")], ["2. rakamı bul", f.call("k1")], ["3. rakamı bul", f.call("k2")], ["Alet dolabını aç", f.call("handle")]],
		"done": f.call("handle"), "hint": func():
			if not O.has("petek"): return "Alet dolabının yanındaki kâğıdı okumadan şifreyi bulamazsın."
			if O.say_bayrak("k", 3) < 3: return "Dinlemediğin bir boru kaldı. Notta üç yer sayılıyor, defterinde hangilerinin bittiği işaretli."
			return "Üç borunun vuruşlarını saydın. Nottaki sırayla gir.",
		"force": {"k0": 1, "k1": 1, "k2": 1, "handle": 1}, "notes": ["petek"]},
	{"id": "denge", "st": 3, "goal": func(): return "Çatıdaki tank odasında kalorifer basıncını ayarla.", "subs": [["Üç göstergeyi ayarla", f.call("balanced")]],
		"done": f.call("balanced"), "hint": func():
			if not O.has("tank"): return "Hangi vananın neyi oynattığı tank odasında yazıyor."
			return "Her gösterge iki vananın toplamını sayar. Bir vanayı çevirip hangi ibrelerin kaç adım oynadığını izle, sonra eksikleri paylaştır.",
		"force": {"balanced": 1}, "notes": ["tank"], "apply": func(): O.S.bal = O.P.bal.duplicate()},
	{"id": "vanalar", "st": 3, "goal": func(): return "Dört kalorifer vanasını doğru sırayla kapat.",
		"subs": [[func(): return "Kapanan vana: %d / 4" % O.S.vclosed, func(): return O.S.vclosed >= 4]],
		"done": func(): return O.S.vclosed >= 4,
		"hint": func():
			if not O.has("hat"): return "Vanaların bir sırası var. Daire 6'nın arka duvarında yazılı."
			return "Rıza vanaları açarken izlediği sırayı yazmış, sen ise kapatıyorsun. Vanaların numarası yanlarında. Süre başlamadan yerlerini öğrenmek işini kolaylaştırır.",
		"notes": ["hat"], "apply": func(): O.S.vclosed = 4; O.S.turned = [0, 1, 2, 3]},

	{"id": "d5gir", "st": 4, "goal": func(): return "Kalorifer kapandı. Birinci katta Daire 5'in kapısı aralandı, içeri gir.", "subs": [["Daire 5'e gir", f.call("d5in")]],
		"done": f.call("d5in"), "hint": func(): return "Birinci katta bir kapı artık tam kapalı değil.", "force": {"d5in": 1}},
	{"id": "ters", "st": 4, "goal": func(): return "Burası senin salonunun aynadaki hali. Karanlık odanın kapısını aç.",
		"subs": [["Fotoğrafçının notunu oku", has.call("ters")], [func(): return "Doğru duran eşya: %d / 6" % O.S.ters.count(1) if O.has("ters") else "Odadaki tuhaflığı çöz", f.call("tersOk")]],
		"done": f.call("tersOk"),
		"hint": func():
			if not O.has("ters"): return "Kapının yanındaki kâğıt bu odanın neden tuhaf olduğunu anlatıyor."
			return "Notta altı eşya sayılıyor. Hâlâ olması gerektiği gibi duran bir şey var ve burada bu yanlış.",
		"force": {"tersOk": 1}, "notes": ["ters"], "apply": func(): O.S.ters = [1, 1, 1, 1, 1, 1]},
	{"id": "negatif", "st": 4, "goal": func(): return "Fotoğrafçının kayıp üç filmini bul.",
		"subs": [["Duvardaki üç fotoğrafa bak", func(): return O.say_bayrak("ng", 3) > 0 or O.has("negatif")], [func(): return "Bulunan film: %d / 3" % O.say_bayrak("ng", 3), func(): return _hepsi("ng", 3)]],
		"done": func(): return _hepsi("ng", 3), "hint": func():
			if O.dunya.n("negs_0").visible or O.dunya.n("negs_1").visible or O.dunya.n("negs_2").visible: return "Duvardaki fotoğraflara yeniden bak. Zemine, duvara ve eşyalara dikkat et: hepsinden daha önce geçtin. Film yerde duruyor."
			return "Fotoğraflar karanlık odanın duvarında asılı.",
		"force": {"ng0": 1, "ng1": 1, "ng2": 1}, "notes": ["negatif"]},
	{"id": "banyo", "st": 4, "goal": func(): return "Karanlık odada fotoğrafı bas.",
		"subs": [["Tarifi oku", has.call("banyo")], [func(): return "Biten tepsi: %d / 3" % O.S.bath, f.call("banyo")]],
		"done": f.call("banyo"),
		"hint": func():
			if not O.has("banyo"): return "Tezgâhın üstünde bir tarif asılı."
			return "Tarifteki sırayı ve süreleri aklında tut. Saate değil, kulağına güven.",
		"force": {"banyo": 1}, "notes": ["banyo", "foto"], "apply": func(): O.S.bath = 3},
	{"id": "hat2", "st": 4, "goal": func(): return "Daire 5'in salonunda telefon çalıyor, git ve aç.", "subs": [["Daire 5 salonundaki telefonu aç", f.call("rec2")]],
		"done": f.call("rec2"), "hint": func(): return "Bu kez telefon yakında çalıyor. Karanlık odadan çık ve sesi izle.", "force": {"rec2": 1}, "notes": ["kayit2"]},

	{"id": "kasa", "st": 5, "goal": func(): return "Daire 4'ün arka odasındaki kasayı aç.",
		"subs": [["Arka odaya gir", func(): return O.f("safeOpen") or O.f("sawBack")], ["Kasanın şifresini gir", f.call("safeOpen")]],
		"done": f.call("safeOpen"), "hint": func():
			if not O.f("sawBack"): return "Telefondan sonra kendi dairende bir kilit açıldı. Koridordaki kapıları dene."
			return "Aradığın numaralar defterindeki fişlerde. Son rakamı ise sana posta kutusunun anahtarını buldurmuştu. Bu şifreyi ters çevirme.",
		"force": {"safeOpen": 1, "sawBack": 1}, "notes": ["son"]},
	{"id": "iade", "st": 5, "goal": func(): return "Çıkmak için üç fişi aldığın yerlere geri koy.",
		"subs": O.FIS_GERI.map(func(q): return [q[1], f.call(q[0])]), "done": func(): return O.fis_geri_sayisi() == 3,
		"hint": func(): return "Defterin, fişleri hangi sırayla aldığını hatırlıyor. Her fiş geldiği yere döner, en son gelen ilk gider.",
		"force": {"rG": 1, "rS": 1, "rE": 1}},
	{"id": "kolust", "st": 5, "goal": func(): return "Binanın elektriğini kes.", "subs": [["Sayaç odasına dön", func(): return O.f("leverUp") or O.zone == "sayac"], ["Panoyu kapat", f.call("leverUp")]],
		"done": f.call("leverUp"), "hint": func(): return "Elektriği getirmek için bir şeyi indirmiştin. Şimdi tersini yap.", "force": {"leverUp": 1}},
	{"id": "saat", "st": 5, "goal": func(): return "Merdiven ışığının saatini durdur.", "subs": [["Saat kutusunu bul ve durdur", f.call("clockStopped")]],
		"done": f.call("clockStopped"), "hint": func(): return "Merdiven ışığını sayan kutu binanın en tepesinde.", "force": {"clockStopped": 1}},
	{"id": "cikis", "st": 5, "goal": func(): return "Sokak kapısından çık.", "subs": [["Sokak kapısının şifresini gir", f.call("exit")]],
		"done": f.call("exit"), "hint": func(): return "Çıkış şifresi mühürlediğin evrakta yazıyor. Bu binadaki son kapı da ötekiler gibi düşünüyor.", "force": {"exit": 1}},
	]
