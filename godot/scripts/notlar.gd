class_name Notlar
extends RefCounted
## Notlar ve kayıtlar. LISTE: başlık, kaynak, etkileşim yeri. metin: notun kendisi, kisa: alttaki "Kısaca" satırı.

const LISTE := {
	"talimat": {"t": "Yöneticinin talimatı", "k": "Yönetici Nermin, 17 Aralık 1978", "at": Vector3(-3.55, 0.785, -3.72)},
	"sigorta": {"t": "Sigorta kutusu notu", "k": "Eski kiracı, mutfak masası", "at": Vector3(1.62, 0.77, -4.6)},
	"dolap": {"t": "Dolabın şifresi", "k": "Eski kiracı, mutfak duvarı", "at": Vector3(2.28, 1.5, -4.212)},
	"balkon": {"t": "Balkon anahtarı", "k": "Eski kiracı, vitrinin üstü", "at": Vector3(-1.5, 0.858, -5.79)},
	"cekmece": {"t": "Mühür çekmecesi", "k": "Yönetici Nermin, vitrinin çekmecesi", "at": Vector3(-1.36, 0.6, -5.738)},
	"fisE": {"t": "Elektrik fişi", "k": "Daire 4"},
	"fisS": {"t": "Su fişi", "k": "Daire 4"},
	"fisG": {"t": "Havagazı fişi", "k": "Daire 4"},
	"tutanak": {"t": "Teslim tutanağı", "k": "Senin getirdiğin evrak"},
	"tebligat3": {"t": "Kapıcının notu", "k": "Kapıcı Rıza, 16 Aralık 1978", "at": Vector3(0.12, 0.014, -0.32)},
	"komsu3": {"t": "Daire 3'ün şikâyeti", "k": "Yönetici Nermin, 16 Aralık 1978", "at": Vector3(-1.548, 1.25, 1.3)},
	"bakim1": {"t": "Sigortaların yeri", "k": "Kapıcı Rıza, merdiven duvarı", "at": Vector3(0.35, -0.2, 6.785)},
	"bakim2": {"t": "Hangi sigorta nereye", "k": "Kapıcı Rıza, sayaç odası", "at": Vector3(-1.59, -1.9, -1.6)},
	"bakim3": {"t": "Şalterlerin sırası", "k": "Kapıcı Rıza, panonun yanı", "at": Vector3(-1.28, -1.95, -3.59)},
	"borc": {"t": "Kömür defteri", "k": "Kapıcı Rıza, sayaç odası rafı", "at": Vector3(1.42, -2.45, -1.85)},
	"kayit1": {"t": "Telefon 1: demir kapı", "k": "Arayan: kapıcı Rıza"},
	"tebligat5": {"t": "Çatı şifresi, ikinci yarı", "k": "Kapıcı Rıza, Daire 5'in kapısı", "at": Vector3(-1.588, 4.95, 0.6)},
	"tebligat6": {"t": "Çatı şifresi, ilk yarı", "k": "Kapıcı Rıza, Daire 6'nın kapısı", "at": Vector3(0.78, 4.9, 0.262)},
	"tank": {"t": "Kalorifer basıncı", "k": "Kapıcı Rıza, tank odası", "at": Vector3(-1.59, 8.2, -2.45)},
	"petek": {"t": "Alet dolabının şifresi", "k": "Kapıcı Rıza, Daire 6", "at": Vector3(1.588, 4.95, -2.75)},
	"hat": {"t": "Kalorifer vanalarının sırası", "k": "Kapıcı Rıza, Daire 6", "at": Vector3(0.2, 4.95, -5.19)},
	"bos": {"t": "Duvardaki yazı", "k": "Daire 6'nın kiracısı", "at": Vector3(-1.05, 4.65, -5.19)},
	"ters": {"t": "Fotoğrafçının notu", "k": "Daire 5, kapının yanı", "at": Vector3(-1.775, 4.9, 2.35)},
	"gunluk": {"t": "Fotoğrafçının günlüğü", "k": "Daire 5, masanın üstü", "at": Vector3(-4.95, 4.186, 2.5)},
	"negatif": {"t": "Kayıp filmler", "k": "Fotoğrafçı, karanlık oda", "at": Vector3(-2.13, 4.98, 4.766)},
	"banyo": {"t": "Fotoğraf nasıl basılır", "k": "Fotoğrafçı, karanlık oda", "at": Vector3(-3.15, 4.75, 6.783)},
	"foto": {"t": "Bastığın fotoğraf", "k": "Karanlık oda"},
	"arka": {"t": "Senden önceki memur", "k": "Arka oda, 13 Aralık 1978", "at": Vector3(2.3, 0.59, -3.35)},
	"kayit2": {"t": "Telefon 2: kasa", "k": "Arayan: Daire 4"},
	"son": {"t": "Buradan nasıl çıkılır", "k": "Kasadan çıktı"},
}

static func acik(id: String) -> bool: ## not dünyada görünüyor mu
	match id:
		"talimat": return O.f("placed")
		"tebligat3": return O.S.stage >= 2
		"komsu3": return O.S.stage >= 2
		"bakim1": return O.S.stage >= 2
		"ters": return O.S.stage >= 4
		"gunluk": return O.S.stage >= 4
		"negatif": return O.S.stage >= 4
		"banyo": return O.S.stage >= 4
		"arka": return O.f("rec2")
	return true

static func metin(id: String) -> String:
	var P: Dictionary = O.P
	match id:
		"talimat": return "Merhaba,\n\nGetirdiğiniz teslim tutanağının geçerli olması için bu dairenin üç fişi gerekiyor: elektrik, su ve havagazı. Üçü de dairenin içinde. Bulun, sonra tutanağı bu masada mühürleyin.\n\nBir uyarı: Bu binada zaman geriye akıyor. Saatler, sayaçlar ve kilitler ters çalışıyor. Bir şifre ya da sıra bulursanız, tersten deneyin.\n\nNermin"
		"sigorta": return "Her gece sigorta kutusundaki dört şalteri şu sırayla kapatıyordum:\n\n" + O.birlestir(P.brk.map(func(i): return O.ROMA[i]), "  →  ") + "\n\nAçarken aynı sırayı denedim, hepsi attı. Sondan başa doğru açınca çalıştı."
		"dolap": return "Su fişini bu dolaba koydum.\n\nŞifresi, tezgâhın üstündeki su saatinin son üç rakamı. Ama saat geriye saydığı için rakamları tersten gir."
		"balkon": return "Balkon kapısını kilitledim, panjurlar gece kendi kendine çarpıyor.\n\nAnahtarı salondaki deniz resminin arkasına sakladım.\n\nHavagazı fişi balkondaki gaz saatinin üstünde."
		"cekmece": return "Mühür bu çekmecede.\n\nŞifresi bugünün tarihi: önce gün, sonra ay, dört rakam. Tarihi koridordaki takvimde görebilirsiniz.\n\nBinadaki her şey gibi bunu da tersten girin."
		"fisE": return "Mühür numarası: " + str(P.fis[0]) + "\n\nMemurun notu: Sayaç geçen aydan daha DÜŞÜK gösteriyor. Bozuk değil, üç kere baktım. Geriye doğru sayıyor."
		"fisS": return "Mühür numarası: " + str(P.fis[1]) + "\n\nMemurun notu: Kullanılan su eksi 4 metreküp. Yani bu daire su harcamamış, geri vermiş."
		"fisG": return "Mühür numarası: " + str(P.fis[2]) + "\n\nMemurun notu: Vana kapalı ama saat çalışıyor. Bu binaya bir daha gece gelmem."
		"tutanak": return "Tutanak numarası: " + O.birlestir(P.tutanak, " ") + "\n\nDaire 4 teslim alınmıştır.\n\nTeslim alan kişinin imzası atılmış, mürekkebi de çoktan kurumuş.\n\nİmza senin imzan. Ama sen bu kâğıdı daha yeni mühürledin."
		"tebligat3": return "Elektriğiniz bodrumdaki sayaç odasından kesildi. Oradaki panoyu çalıştırmanız gerekiyor.\n\nOdanın anahtarını bir posta kutusuna bıraktım. Hangisi olduğunu şöyle bulursunuz: Kapınızın önündeki duvarda altı elektrik sayacı var. Beşi dönüyor, biri duruyor. Duran sayaç kaç numaralı daireninse, anahtar o dairenin posta kutusunda.\n\nKapıcı Rıza"
		"komsu3": return "Sayın Daire 3,\n\nDaire 4'ten ayak sesi geldiğini yazmışsınız. O daire altı aydır boş.\n\nSesleri biz de duyduk. Yarın gece oraya bir memur gelecek. Galiba duyduğunuz ayak sesleri onun.\n\nNermin"
		"bakim1": return "Panonun dört sigortasını kimse çalmasın diye ayrı yerlere koydum:\n\n1. Yeşil: Daire 4, mutfak tezgâhı\n2. Kırmızı: Buradaki sandığın üstü\n3. Mavi: Sayaç odası, kömür yığını\n4. Sarı: Bodrumdaki demir ızgaranın içi"
		"bakim2": return "Panoda dört yuva var, altlarında adları yazıyor. Her birine şu sigorta takılacak:\n\n" + O.birlestir(["Merdiven", "Kalorifer", "Su motoru", "Kapı otomatiği"].map(func(l): return "%s: %s (%d amper)" % [l, O.SIGORTA[P.amps[l]].n, O.SIGORTA[P.amps[l]].a]), "\n") + "\n\nDördü de tamamsa sağdaki kolu indir."
		"bakim3": return "Kol indikten sonra dört şalteri de aç. Her şalterin üstünde bir sayı var. En BÜYÜK sayıdan başla, en küçüğe doğru git.\n\nDikkat: Merdiven ışığı yanarken şalterler tutmaz. Önce ışığın sönmesini bekle. El feneri sorun olmaz.\n\nKaranlıkta fazla kalma. Fazla kalan kendini kapısının önünde buluyor."
		"borc": return "Daire 1: 40 kilo kömür aldı\nDaire 2: 25 kilo kömür aldı\nDaire 4: 60 kilo kömür GERİ GETİRDİ\n\nDaire 4'te kimse yaşamıyor ki. Getirilen kömür de yanmış, sonra yeniden kömür olmuş gibi sıcak."
		"kayit1": return "\"Üst kata çıkan demir kapının şifresini tıklayarak veriyorum, say:\"\n\n" + O.birlestir(P.rec1.map(func(n): return "%d tık" % n), ", ") + "\n\n\"Bu üç sayıyı tersten gir. Yani en son duyduğundan başla.\""
		"tebligat5": return "Çatı kapısının şifresi dört rakam. Güvenlik için ikiye böldüm.\n\nSon iki rakam: " + str(P.roof[2]) + " " + str(P.roof[3]) + "\n\nİlk iki rakam Daire 6'nın kapısındaki kâğıtta."
		"tebligat6": return "Çatı şifresinin ilk iki rakamı: " + str(P.roof[0]) + " " + str(P.roof[1]) + "\n\nSon iki rakam Daire 5'in kapısındaki kâğıtta. İkisini yan yana, düz girin.\n\nDaire 6'nın anahtarı da çatıdaki su tankı odasında asılı."
		"tank": return "Kaloriferi kapatmadan önce basıncı ayarlamak gerekiyor. Üç vana, üç gösterge var:\n\nA vanası 1. ve 3. göstergeyi oynatır\nB vanası 1. ve 2. göstergeyi oynatır\nC vanası 2. ve 3. göstergeyi oynatır\n\nÜç ibre de kırmızı çizgiye gelince tamamdır. Vanayı çok çevirirsen başa döner.\n\nVanaların kolu Daire 6'daki alet dolabında."
		"petek": return "Dolabın şifresi üç rakam. Unutmamak için kalorifer borularına vurdurdum. Her boru bir rakamı vuruyor:\n\n1. rakam: Daire 4 salonundaki petek\n2. rakam: Bu odadaki petek\n3. rakam: Çatıda, tankın yanındaki boru\n\nYanına gidip dinle, vuruşları say. Bu şifre tersten değil, düz giriliyor."
		"hat": return "Binada dört kalorifer vanası var, üstlerinde numaraları yazıyor.\n\nBen şu sırayla AÇMIŞTIM:\n\n" + O.birlestir(P.order, "  →  ") + "\n\nKapatırken tersten git: en son açtığımı ilk kapat.\n\nYerleri: çatı, Daire 6, merdivende bir kat arası ve Daire 4'ün salonu.\n\nBirini kapatınca süre başlar. Yetişemezsen son kapattığın vana geri açılır."
		"bos": return "Bu binada her gün bir önceki güne uyanıyoruz. Dayanamadık, taşındık.\n\nEşyaları bıraktık. Nasılsa daha almamıştık."
		"ters": return "Bu daire senin dairenin aynadaki hali. O yüzden burada eşyaların ters durması gerekiyor.\n\nAltı eşya var: çerçeve, sandalye, bardak, takvim, saat ve vazo. Bazıları hâlâ düz duruyor.\n\nAltısını da baş aşağı çevir. O zaman ışık yanar ve karanlık odanın kapısı açılır.\n\nDaire 5, fotoğrafçı"
		"gunluk": return "Bu binada neler olduğunu fotoğraf çekerek anladım.\n\nZaman burada geriye akıyor. Bir kat çıkınca bir gün geriye gidiyorsun.\n\nDün çektiğim bir karede Daire 4'ün masasında bir evrak vardı. O evrakı getirecek memur ise üç gün sonra gelecekti.\n\nO memur sensin. Bunu okuyorsan sen de içeride kaldın."
		"negatif": return "Sana çıkış yolunu gösterecek bir fotoğraf basabilirim. Ama üç film şeridim kayıp.\n\nHer birini, fotoğrafı çektiğim yerde yere düşürdüm. Duvardaki üç fotoğraf o yerleri gösteriyor.\n\nFotoğraflara bak, neresi olduklarını bul, git ve filmleri getir."
		"banyo": return "Kâğıdı üç tepside sırayla beklet. Burada sıra tersten işliyor:\n\n1. Sabitleyici: " + str(P.bath[2]) + " saniye\n2. Durdurucu: " + str(P.bath[1]) + " saniye\n3. Geliştirici: " + str(P.bath[0]) + " saniye\n\nHer saniye saat gibi bir tık duyacaksın. Say, sayı dolunca kâğıdı çıkar.\n\nErken ya da geç çıkarırsan baştan başlarsın."
		"foto": return "Fotoğraf bu odayı gösteriyor. Hem de şu anı: kırmızı lamba, üç tepsi, tezgâhın önü.\n\nTam senin durduğun yer görünüyor. Ama fotoğrafta sen yoksun.\n\nArkasında bir not: \"Zaman burada geriye aktığı için sen henüz gelmedin. Çıkmak istiyorsan telefonu aç.\""
		"arka": return "Ben de buraya bir evrak bırakmaya gelmiştim.\n\nTutanağı mühürlediğim an dairenin yeni sahibi ben oldum. Bina sahibini bırakmıyor.\n\nÇıkış yolu şu kasada yazılı. Ben şifreyi bulamadım. Sen bulursan bekleme, çık."
		"kayit2": return "\"Daire 4'ün arka odasını açtım. İçerideki kasanın şifresi dört rakam:\"\n\n1. " + O.FIS[P.safe[0]] + " fişinin mühür numarası\n2. " + O.FIS[P.safe[1]] + " fişinin mühür numarası\n3. " + O.FIS[P.safe[2]] + " fişinin mühür numarası\n4. Duran sayacın daire numarası\n\nTelefondaki ses senin kendi sesindi."
		"son": return "Tutanağı mühürleyince Daire 4'ün sahibi oldun. Çıkmak için bunu geri alman gerekiyor. Yani geldiğinden beri yaptıklarını tersten yap:\n\n1. Üç fişi aldığın yerlere geri koy. En son aldığını ilk bırak.\n2. Bodrumdaki panonun kolunu yukarı kaldır.\n3. Bu anahtarla en üst kattaki merdiven ışığı saatini durdur.\n4. Aşağı in. Sokak kapısının şifresi, tutanak numarasının tersi.\n\nİnerken sesler duyacaksın. Korkma, hiçbiri sana dokunamaz."
	return ""

static func kisa(id: String) -> String:
	var P: Dictionary = O.P
	match id:
		"talimat": return "Üç fişi bul: elektrik (koridordaki sigorta kutusu), su (mutfak), havagazı (balkon). Şifreler genelde tersten giriliyor."
		"sigorta": return "Koridorun ucundaki şalterleri bu sıranın tersiyle aç. Elektrik fişi kutunun içinde."
		"dolap": return "Su saatinin son üç rakamına bak, dolaba tersten yaz."
		"balkon": return "Salondaki koltuğun üstünde asılı resmin arkasına bak, anahtarla balkonu aç."
		"cekmece": return "Takvimdeki gün ve ayı yan yana yaz (GGAA), sonra tersten gir."
		"fisE": return "Mühür numarası " + str(P.fis[0]) + ". İleride lazım olacak."
		"fisS": return "Mühür numarası " + str(P.fis[1]) + ". İleride lazım olacak."
		"fisG": return "Mühür numarası " + str(P.fis[2]) + ". İleride lazım olacak."
		"tutanak": return "Tutanak numarası " + O.birlestir(P.tutanak) + ". Oyunun sonunda çıkış kapısı için lazım."
		"tebligat3": return "Kapının önündeki altı sayaçtan hangisi durmuş, bak. Yarım kat yukarıda, sokak kapısının yanında o numaralı posta kutusunu aç."
		"komsu3": return "Komşular senin ayak seslerini sen gelmeden bir gün önce duymuş. Zaman gerçekten geriye akıyor."
		"bakim1": return "Dört sigortayı topla: mutfak, bu sandık, sayaç odası, bodrumdaki ızgara."
		"bakim2": return "Yuvaya bakıp E'ye basınca sigorta değişir. Renkleri listeye göre tak, sağdaki kolu indir."
		"bakim3": return "Merdiven ışığı sönünce, şalterleri üstündeki sayıya göre büyükten küçüğe aç."
		"borc": return "Bir görev değil. Binada olayların tersine işlediğini gösteriyor."
		"kayit1": return "Sokak kapısının karşısındaki demir kapıya bu üç sayıyı tersten gir."
		"tebligat5": return "Çatı şifresinin sonu " + str(P.roof[2]) + str(P.roof[3]) + ". Başı Daire 6'nın kapısında. Bu şifre düz giriliyor."
		"tebligat6": return "Çatı şifresinin başı " + str(P.roof[0]) + str(P.roof[1]) + ". Çatıya çık, Daire 6'nın anahtarını al."
		"tank": return "Önce Daire 6'dan vana kolunu al. Sonra burada üç ibreyi kırmızı çizgiye getir."
		"petek": return "Üç yerde boruyu dinle, vuruşları say. Çıkan üç rakamı sırayla dolaba gir."
		"hat": return "Vanaları şu sırayla kapat: " + O.birlestir(O.tersi(P.order), ", ") + ". Süreye dikkat et."
		"bos": return "Bir görev değil. Kiracılar zaman geriye aktığı için kaçmış."
		"ters": return "Odadaki altı eşyaya bak, düz duranların hepsini E ile baş aşağı çevir."
		"gunluk": return "Bir görev değil. Binaya kapanıp kaldığını ve zamanın geriye aktığını anlatıyor."
		"negatif": return "Duvardaki üç fotoğraf binanın üç yerini gösteriyor. O yerlere git, yerdeki filmleri topla."
		"banyo": return "Sabitleyici " + str(P.bath[2]) + ", durdurucu " + str(P.bath[1]) + ", geliştirici " + str(P.bath[0]) + " tık. Bu sırayla."
		"foto": return "Sen bu binaya henüz gelmemişsin. Daire 5'in salonunda çalan telefonu aç."
		"arka": return "Tutanağı mühürlediğin için bina seni bırakmıyor. Çıkış yolu bu odadaki kasada."
		"kayit2": return "Fişler bu defterde, numaralarına bak. Duran sayaç, anahtarı aldığın posta kutusunun numarası. Bu şifre düz giriliyor."
		"son": return "Sıra: fişleri geri koy, bodrumdaki kolu kaldır, en üst kattaki saati durdur, sokak kapısından çık."
	return ""
