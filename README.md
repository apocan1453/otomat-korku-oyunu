# Otomat

1978 kışında, boşaltılmış bir İstanbul apartmanında geçen birinci şahıs psikolojik korku oyunu. Daire 4'e bir teslim tutanağı bırakacaksın. Ama binada saatler, sayaçlar ve kilitler ters işliyor.

Ölüm yok. Korku mekandan, sesten, sessizlikten ve göz ucunda gördüğünü sandığın şeylerden geliyor. Bazı kapıların ardından çıkan bir şey kısa süre peşine takılır; istersen ayarlardan kapatabilirsin.

> Ani yüksek sesler ve kısa ışık çakmaları içerir. Ayarlardan "Flaş Azaltma" açılabilir.

## Oynamak

- **En kolayı (Windows):** [Son sürümün sayfasını aç](https://github.com/apocan1453/otomat-korku-oyunu/releases/latest), "Assets" altından `Otomat.exe` dosyasını indir ve çift tıkla. Dosya imzasız olduğu için Windows uyarı gösterebilir: "Ek bilgi" → "Yine de çalıştır".
- **Tarayıcıda:** `istanbul_apartmani_korku.html` dosyasını Chrome veya Edge ile aç.
- **Pencerede:** Python 3.9 veya üstüyle:

  ```
  py -m pip install "pywebview>=5"
  py baslat.py
  ```

İnternet bağlantısı gerekmez.

## Diğer oyun: Son Vardiya

Terk edilmiş ama şebekeye hâlâ bağlı bir elektrik santralinde geçen ayrı bir korku oyunu. Üç hattı dengeye getir, tahliye kilidini devreye al, sayaç sıfırlanmadan çık. Yaratık yok; korku ark patlamalarından, kendi kendine düşen şalterlerden ve hoparlörden gelir.

- **İndir (Windows):** [Son Vardiya v1.0 sayfasını aç](https://github.com/apocan1453/otomat-korku-oyunu/releases/tag/son-vardiya-v1.0), "Assets" altından `SonVardiya.exe` dosyasını indir ve çift tıkla.
- **Kaynak kodu ve ayrıntılar:** [`son-vardiya` dalındaki `santral` klasörü](https://github.com/apocan1453/otomat-korku-oyunu/tree/son-vardiya/santral)

> Bu oyun da ani yüksek sesler ve kısa ışık çakmaları içerir.

## Godot sürümü

`godot/` klasörü oyunun Godot 4.8 projesidir. Godot'da "İçe Aktar" ile `godot/project.godot` dosyasını seç, F5 ile çalıştır. `v2.0` ve sonrasındaki Otomat.exe bu projeden üretilir: Proje → Dışa Aktar → Windows (Godot dışa aktarma şablonları gerekir).

Dışa aktarılan 172 MB'lık exe'yi kayıpsız 49 MB'a indirmek için:

```
powershell -ExecutionPolicy Bypass -File godot\tools\paket\paketle.ps1 godot\build\Otomat.exe Otomat.exe
```

Küçük exe ilk açılışta oyunu `%LOCALAPPDATA%\Otomat` altına açar, sonraki açılışlarda oradan başlatır.

| Yer | İçerik |
|---|---|
| `scenes/bina.tscn` | Bina, eşyalar ve çarpışma kutuları (`Carpisma`). Editörde düzenlenir |
| `scenes/oyun.tscn` | Ana sahne: bina, ışıklar, kamera, arayüz |
| `scripts/cfg.gd` | Bütün sayısal ayarlar ve korku zamanlamaları |
| `scripts/notlar.gd`, `scripts/gorevler.gd` | Not metinleri ve görev adımları |
| `scripts/korku.gd`, `scripts/olaylar.gd` | Beş ana korku, ek olaylar, final inişi |
| `sounds/` | Her olayın hazır sesi. Aynı adla değiştirilen dosya oyunda çalar |

HTML sürümünün kaydı ilk açılışta kopyalanır, eski dosya yerinde kalır.

## Kontroller

| Tuş | İşlev |
|---|---|
| W A S D, fare | Yürü, bak |
| Shift | Koş (Godot sürümü) |
| E | Etkileşim |
| F / R | El feneri / pil değiştir |
| Tab / J | Görev ve ipucu defteri |
| Esc / O | Duraklat, ayarlar |
| F3 / H | Debug paneli |

## Tek exe üretmek (HTML sürümü)

```
py -m pip install pyinstaller
py -m PyInstaller --noconfirm --onefile --windowed --name Otomat-html --add-data "istanbul_apartmani_korku.html;." --distpath . baslat.py
```

## Kendi ses kayıtların (HTML sürümü)

Kayıtları `audio/` klasörüne koy, adlarını `audio_manifest.json` içine yaz. Boş bırakılan sesleri oyun kendisi üretir. Dosyalar `baslat.py`, exe veya bir yerel sunucuyla açıldığında okunur; HTML'ye çift tıklayınca okunmaz.

## Teknik

HTML sürümü: tek HTML dosyası: Three.js r160 (MIT, dosyanın içine gömülü), Web Audio API, prosedürel dokular ve fiziksel modellemeyle üretilen sesler. Dışarıdan model, doku veya ses dosyası kullanılmaz.
