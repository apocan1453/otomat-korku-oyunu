class_name Gorevler
extends RefCounted
## Görev akışı: beş aşama, sıralı adımlar. goal/subs/hint oyuncuya görünen yazılardır; force/apply hata ayıklama atlaması içindir.

const ASAMA := {
	1: ["Daire 4", "Evrakı bırak, üç fişi bul."], 2: ["Elektrik kesintisi", "Bodruma in, elektriği geri getir."], 3: ["Üst katlar", "Yukarı çık, kaloriferi kapat."],
	4: ["Ters daire", "Daire 5'te sana yol gösterecek biri var."], 5: ["Çıkış", "Yaptığın her şeyi geri al ve binadan çık."]}

static var _liste := []

static func liste() -> Array:
	if _liste.is_empty(): _liste = _kur()
	return _liste

static func _hepsi(on: String, n: int) -> bool: return O.say_bayrak(on, n) == n
static func _ilk_eksik(on: String, n: int) -> int:
	for i in n:
		if not O.f(on + str(i)): return i
	return -1

static func _kur() -> Array:
	var f := func(k): return func(): return O.f(k)
	var has := func(k): return func(): return O.has(k)
	return [
	{"id": "evrak", "st": 1, "goal": func(): return "Elindeki evrakı salondaki yuvarlak masaya bırak.",
		"subs": [["Evrakı masaya bırak", f.call("placed")], ["Masadaki kâğıdı oku", has.call("talimat")]],
		"done": func(): return O.f("placed") and O.has("talimat"),
		"hint": func(): return "Salon koridorun solundaki açık kapı. Yuvarlak masaya yaklaşıp E ile evrakı bırak, sonra masadaki kâğıdı oku.",
		"force": {"placed": 1}, "notes": ["talimat"]},
	{"id": "fisler", "st": 1, "goal": func(): return "Dairedeki üç fişi bul: elektrik, su, havagazı.",
		"subs": [
			[func(): return "Elektrik: koridordaki şalterleri nottaki sıranın tersiyle aç" if O.has("sigorta") else "Elektrik: koridorun ucundaki sigorta kutusu. Sırası için mutfağa bak", f.call("fisE")],
			[func(): return "Su: mutfak dolabına su saatinin son üç rakamını tersten gir" if O.has("dolap") else "Su: mutfaktaki kilitli dolap. Yanındaki notu oku", f.call("fisS")],
			[func(): return "Havagazı: anahtar salondaki deniz resminin arkasında, fiş balkonda" if O.has("balkon") else "Havagazı: balkonda. Anahtarın yeri vitrinin üstündeki notta", f.call("fisG")]],
		"done": func(): return O.f("fisE") and O.f("fisS") and O.f("fisG"),
		"hint": func():
			if not O.f("fisE"): return "Sigorta kutusundaki şalterleri şu sırayla kaldır: %s." % O.birlestir(O.kod("breakers").map(func(i): return O.ROMA[i]), ", ")
			if not O.f("fisS"): return "Mutfak dolabının şifresi %s." % O.kod("water")
			return "Balkon anahtarı, salondaki koltuğun üstünde asılı deniz resminin arkasında. Fiş balkondaki gaz saatinde.",
		"force": {"fisE": 1, "power1": 1, "fisS": 1, "fisG": 1, "balKey": 1, "balOpen": 1}, "notes": ["fisE", "fisS", "fisG", "sigorta", "dolap", "balkon"]},
	{"id": "muhur", "st": 1, "goal": func(): return "Üç fiş tamam. Mührü bul, salondaki masada tutanağı mühürle.",
		"subs": [[func(): return "Vitrinin çekmecesi: takvimdeki gün ve ayı tersten gir" if O.has("cekmece") else "Mühür vitrinin çekmecesinde. Üstündeki notu oku", f.call("stamp")], ["Masada tutanağı mühürle", f.call("signed")]],
		"done": f.call("signed"),
		"hint": func(): return "Salondaki yuvarlak masada E ile tutanağı mühürle." if O.f("stamp") else "Vitrinin alt çekmecesinin şifresi 2171 (17.12 tersten).",
		"force": {"stamp": 1, "signed": 1, "cut": 1}, "notes": ["cekmece", "tutanak"]},
	{"id": "kapi", "st": 1, "goal": func(): return "Biri kapıya vuruyor. Koridorun sonundaki daire kapısının deliğinden bak.",
		"subs": [["Koridordaki daire kapısına yaklaş", f.call("peeped")], ["Kapının deliğine birkaç saniye bak", f.call("peeped")]],
		"done": f.call("peeped"), "hint": func(): return "Koridorun sonundaki daire kapısının önünde dur, kapının ortasındaki küçük deliğe birkaç saniye bak.", "force": {"peeped": 1}},

	{"id": "anahtar", "st": 2, "goal": func(): return "Duran sayacın numarasını bul, o numaralı posta kutusundan anahtarı al." if O.has("tebligat3") else "Kapının altından atılan kâğıdı oku.",
		"subs": [["Kapının önünde yerdeki kâğıdı oku", has.call("tebligat3")], ["Kapının dışındaki altı sayaçtan duranı bul", f.call("mailKey")], ["Yarım kat yukarı çık, o numaralı posta kutusunu aç", f.call("mailKey")]],
		"done": f.call("mailKey"), "hint": func(): return "Duran sayaç Daire %d. Posta kutuları yarım kat yukarıda, sokak kapısının solunda." % O.P.stopped, "force": {"mailKey": 1}, "notes": ["tebligat3"]},
	{"id": "oda", "st": 2, "goal": func(): return "Bodruma in, anahtarla sayaç odasını aç.",
		"subs": [["Merdivenden en alta in", f.call("meterOpen")], ["Metal kapının kilidini aç", f.call("meterOpen")]],
		"done": f.call("meterOpen"), "hint": func(): return "En alt katta, mazgalın sağındaki metal kapı.", "force": {"meterOpen": 1}},
	{"id": "faz1", "st": 2, "goal": func(): return "Dört sigortayı bul, sayaç odasındaki panoya tak, kolu indir.",
		"subs": [[func(): return "Bulunan sigorta: %d / 4" % O.say_bayrak("fu", 4), func(): return _hepsi("fu", 4)],
			[func(): return "Listedeki renklere göre yuvalara tak" if O.has("bakim2") else "Hangisi nereye takılacak? Sayaç odasındaki kâğıdı oku", f.call("board1")], ["Panonun kolunu indir", f.call("board1")]],
		"done": f.call("board1"),
		"hint": func():
			var m := _ilk_eksik("fu", 4)
			if m >= 0: return ["Yeşil sigorta Daire 4 mutfağında, tezgâhın sağ ucunda.", "Kırmızı sigorta bodruma inerken merdiven arasındaki sandığın üstünde.", "Mavi sigorta sayaç odasında, kömür yığınının üstünde.", "Sarı sigorta bodrumdaki demir ızgaranın içinde. Kapağı E ile aç."][m]
			return "Soldan sağa: %s. Sonra kolu indir." % O.birlestir(O.P.loads.map(func(l): return O.SIGORTA[O.P.amps[l]].n), ", "),
		"force": {"fu0": 1, "fu1": 1, "fu2": 1, "fu3": 1, "board1": 1, "hatch": 1}, "notes": ["bakim1", "bakim2"], "apply": func(): O.S.sock = O.P.loads.map(func(l): return O.P.amps[l])},
	{"id": "faz2", "st": 2, "goal": func(): return "Merdiven ışığı sönükken panodaki dört şalteri sırayla aç.",
		"subs": [["Merdiven ışığının sönmesini bekle", func(): return O.f("board2") or O.otomat.left <= 0], [func(): return "Üstündeki sayıya göre aç: büyükten küçüğe" if O.has("bakim3") else "Sırası için panonun yanındaki kâğıdı oku", f.call("board2")]],
		"done": f.call("board2"), "hint": func(): return "Merdiven ışığı sönükken, soldan sayarak şalterleri şu sırayla aç: %s." % O.birlestir(O.salter_sirasi().map(func(i): return i + 1), ", "),
		"force": {"board2": 1}, "notes": ["bakim3"]},
	{"id": "hat1", "st": 2, "goal": func(): return "Elektrik geldi. Daire 4'te telefon çalıyor, git ve aç.", "subs": [["Salondaki telefonu aç", f.call("rec1")]],
		"done": f.call("rec1"), "hint": func(): return "Telefon Daire 4 salonunda, duvar saatinin altındaki sehpada.", "force": {"rec1": 1}, "notes": ["kayit1"]},
	{"id": "gate", "st": 2, "goal": func(): return "Üst kata çıkan demir kapıyı telefondaki şifreyle aç.", "subs": [["Yarım kat yukarı çık, demir kapıya git", f.call("gateOpen")], ["Duyduğun üç sayıyı tersten gir", f.call("gateOpen")]],
		"done": f.call("gateOpen"), "hint": func(): return "Demir kapının şifresi %s." % O.kod("gate"), "force": {"gateOpen": 1}},

	{"id": "cati", "st": 3, "goal": func(): return "Çatıya çık. Kapının şifresi Daire 5 ve Daire 6'nın kapısındaki kâğıtlarda.",
		"subs": [["Daire 5'in kapısındaki kâğıdı oku", has.call("tebligat5")], ["Daire 6'nın kapısındaki kâğıdı oku", has.call("tebligat6")], ["En üst kata çık, dört rakamı gir", f.call("roofOpen")]],
		"done": f.call("roofOpen"), "hint": func(): return "Çatı kilidi %s. Kapı en üst katta." % O.kod("roof"), "force": {"roofOpen": 1}, "notes": ["tebligat5", "tebligat6"]},
	{"id": "daire6", "st": 3, "goal": func(): return "Çatı odasından Daire 6'nın anahtarını al, bir kat inip içeri gir.", "subs": [["Su tankının odasında asılı anahtarı al", f.call("d6key")], ["Daire 6'nın kilidini aç", f.call("d6open")]],
		"done": f.call("d6open"), "hint": func(): return "Anahtar tank odasının sağ duvarında, kapının hemen içinde asılı. Daire 6 bir kat aşağıda.", "force": {"d6key": 1, "d6open": 1}},
	{"id": "kol", "st": 3, "goal": func(): return "Üç yerde boruları dinle, vuruşları say, alet dolabının şifresini bul." if O.has("petek") else "Vana kolu Daire 6'daki alet dolabında. Yanındaki kâğıdı oku.",
		"subs": [["1. rakam: Daire 4 salonundaki petek", f.call("k0")], ["2. rakam: Daire 6'daki petek", f.call("k1")], ["3. rakam: çatıda, tankın yanındaki boru", f.call("k2")], ["Alet dolabını aç", f.call("handle")]],
		"done": f.call("handle"), "hint": func(): return "Vuruşlar sırayla %s. Dolabın şifresi %s." % [O.birlestir(O.P.knocks, ", "), O.kod("knocks")], "force": {"k0": 1, "k1": 1, "k2": 1, "handle": 1}, "notes": ["petek"]},
	{"id": "denge", "st": 3, "goal": func(): return "Çatıdaki tank odasında üç göstergeyi kırmızı çizgiye getir.", "subs": [["A, B ve C vanalarını E ile çevir", f.call("balanced")]],
		"done": f.call("balanced"), "hint": func(): return "Yanlarında yazan sayı şöyle olmalı: A %d, B %d, C %d." % O.P.bal, "force": {"balanced": 1}, "notes": ["tank"], "apply": func(): O.S.bal = O.P.bal.duplicate()},
	{"id": "vanalar", "st": 3, "goal": func(): return "Dört kalorifer vanasını nottaki sıranın tersiyle, süre dolmadan kapat." if O.has("hat") else "Vanaların sırası Daire 6'nın arka duvarındaki kâğıtta.",
		"subs": [[func(): return "Kapanan vana: %d / 4" % O.S.vclosed, func(): return O.S.vclosed >= 4], ["Yerleri: çatı, Daire 6, ikisinin arasındaki merdiven, Daire 4 salonu", func(): return O.S.vclosed >= 4]],
		"done": func(): return O.S.vclosed >= 4,
		"hint": func():
			var n: int = O.kod("valves")[O.S.vclosed]
			return "Sıradaki vana %d numara: %s." % [n, ["çatıda, tankın sağındaki boruda", "Daire 6'da, pencerenin yanındaki boruda", "Daire 6 ile çatı arasındaki merdivende", "Daire 4 salonunda, pencerenin yanındaki boruda"][O.P.line.find(n)]],
		"notes": ["hat"], "apply": func(): O.S.vclosed = 4; O.S.turned = [0, 1, 2, 3]},

	{"id": "d5gir", "st": 4, "goal": func(): return "Kalorifer kapandı. Birinci katta Daire 5'in kapısı aralandı, içeri gir.", "subs": [["Daire 5'e gir", f.call("d5in")]],
		"done": f.call("d5in"), "hint": func(): return "Daire 5, Daire 6 ile aynı katta, yan duvardaki kapı. E ile it.", "force": {"d5in": 1}},
	{"id": "ters", "st": 4, "goal": func(): return "Odadaki altı eşyanın hepsini baş aşağı çevir." if O.has("ters") else "Burası senin salonunun aynadaki hali. Kapının yanındaki notu oku.",
		"subs": [["Kapının yanındaki notu oku", has.call("ters")], [func(): return "Baş aşağı duran eşya: %d / 6" % O.S.ters.count(1), f.call("tersOk")]],
		"done": f.call("tersOk"),
		"hint": func():
			var k: int = O.S.ters.find(0)
			return "Düz duranlardan biri: %s. %s" % [O.TERS[k], ["Kapının solundaki duvarda.", "Masanın yanında.", "Masanın üstünde.", "Pencerenin yanındaki duvarda.", "Telefonun üstünde.", "Pencere pervazında."][k]],
		"force": {"tersOk": 1}, "notes": ["ters"], "apply": func(): O.S.ters = [1, 1, 1, 1, 1, 1]},
	{"id": "negatif", "st": 4, "goal": func(): return "Karanlık odadaki üç fotoğrafın yerlerini bul, oralardan filmleri getir.",
		"subs": [["Duvardaki üç fotoğrafa bak", func(): return O.say_bayrak("ng", 3) > 0 or O.has("negatif")], [func(): return "Bulunan film: %d / 3" % O.say_bayrak("ng", 3), func(): return _hepsi("ng", 3)]],
		"done": func(): return _hepsi("ng", 3), "hint": func(): return "Sıradaki film yerde, şurada: %s." % O.YERLER[O.P.spots[_ilk_eksik("ng", 3)]][3], "force": {"ng0": 1, "ng1": 1, "ng2": 1}, "notes": ["negatif"]},
	{"id": "banyo", "st": 4, "goal": func(): return "Kâğıdı sırayla üç tepside beklet: sabitleyici, durdurucu, geliştirici." if O.has("banyo") else "Üç film tamam. Karanlık odada fotoğrafı bas, tarifi tezgâhın üstünde.",
		"subs": [["Tezgâhın üstündeki tarifi oku", has.call("banyo")], [func(): return "Biten tepsi: %d / 3" % O.S.bath, f.call("banyo")]],
		"done": f.call("banyo"),
		"hint": func():
			var i := 2 - mini(2, O.S.bath)
			return "Sıradaki tepsi %s, süresi %d tık." % [["geliştirici", "durdurucu", "sabitleyici"][i], O.P.bath[i]],
		"force": {"banyo": 1}, "notes": ["banyo", "foto"], "apply": func(): O.S.bath = 3},
	{"id": "hat2", "st": 4, "goal": func(): return "Daire 5'in salonunda telefon çalıyor, git ve aç.", "subs": [["Daire 5 salonundaki telefonu aç", f.call("rec2")]],
		"done": f.call("rec2"), "hint": func(): return "Telefon Daire 5'in salonunda, ters duran saatin altında.", "force": {"rec2": 1}, "notes": ["kayit2"]},

	{"id": "kasa", "st": 5, "goal": func(): return "Daire 4'ün arka odası açıldı. İçerideki kasayı telefondaki tarife göre aç.",
		"subs": [["Daire 4 koridorundaki arka odaya gir", func(): return O.f("safeOpen") or O.f("sawBack")], ["İlk üç rakam: fişlerin mühür numaraları (defterde yazıyor)", f.call("safeOpen")], ["Son rakam: duran sayacın daire numarası", f.call("safeOpen")]],
		"done": f.call("safeOpen"), "hint": func(): return "Kasanın şifresi %s." % O.kod("safe"), "force": {"safeOpen": 1, "sawBack": 1}, "notes": ["son"]},
	{"id": "iade", "st": 5, "goal": func(): return "Çıkmak için: üç fişi aldığın yerlere geri koy. En son aldığını ilk bırak.",
		"subs": O.FIS_GERI.map(func(q): return [q[1], f.call(q[0])]), "done": func(): return O.fis_geri_sayisi() == 3,
		"hint": func(): return "Sıradaki: %s." % {"fisE": "elektrik fişi, koridordaki sigorta kutusu", "fisS": "su fişi, mutfak dolabı", "fisG": "havagazı fişi, balkondaki gaz saati"}[O.fis_sirasi()[O.fis_geri_sayisi()]],
		"force": {"rG": 1, "rS": 1, "rE": 1}},
	{"id": "kolust", "st": 5, "goal": func(): return "Bodrumdaki sayaç odasına in, panonun sağındaki kolu yukarı kaldır.", "subs": [["Sayaç odasına dön", f.call("leverUp")], ["Kolu kaldır, elektriği kes", f.call("leverUp")]],
		"done": f.call("leverUp"), "hint": func(): return "Kol, sayaç odasındaki panonun sağ ucunda.", "force": {"leverUp": 1}},
	{"id": "saat", "st": 5, "goal": func(): return "En üst kata çık, duvardaki merdiven ışığı saatini durdur.", "subs": [["En üst kata çık", f.call("clockStopped")], ["Çatı kapısının sağındaki saat kutusunu durdur", f.call("clockStopped")]],
		"done": f.call("clockStopped"), "hint": func(): return "Kutu en üst katta, çatı kapısına bakınca sağdaki duvarda.", "force": {"clockStopped": 1}},
	{"id": "cikis", "st": 5, "goal": func(): return "Aşağı in, sokak kapısına tutanak numarasını tersten gir ve çık.", "subs": [["Sokak kapısına in", f.call("exit")], ["Tutanak numarasını (defterde) tersten gir", f.call("exit")]],
		"done": f.call("exit"), "hint": func(): return "Sokak kapısının şifresi %s." % O.kod("exit"), "force": {"exit": 1}},
	]
