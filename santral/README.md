# Son Vardiya

Terk edilmiş ama şebekeye hâlâ bağlı bir elektrik santralinde geçen, birinci şahıs psikolojik korku oyunu. Üç hattı dengede kilitle, tahliye dizisini başlat, sayaç `00:00` olmadan çık. Yaratık, hayalet veya insan figürü yok.

> Ani yüksek sesler ve kısa ışık çakmaları içerir. Ayarlar, Erişilebilirlik bölümünden Flaş Azaltma ve Jumpscare Zoom değiştirilebilir.

## Oynamak

`SonVardiya.exe` dosyasını çift tıkla. Exe imzasız olduğu için Windows uyarabilir. Tarayıcıda oynamak için `santral.html` yeterli. İkisi de internetsiz çalışır.

| Tuş | İşlev |
|---|---|
| W A S D, fare | Yürü (Shift: hızlı), bak |
| E | Şalter, bara, vana, panel, not |
| F | El feneri |
| Tab / J | Yük tablosu ve görev |
| Esc / O | Duraklat, ayarlar |
| F3 / H | Debug paneli |

## Yük dengeleme

| Hat | Şalterler (MW) | Hedef (vardiyaya göre) | Bara nerede |
|---|---|---|---|
| Türbin A | 12, 18, 26 | 26, 30, 38 veya 44 | Koridor, doğu duvarı |
| Trafo B | 8, 22, 34 | 22, 30, 34 veya 42 | Kafesin içi (kapı yalnızca B boşken açılır) |
| Soğutma C | 10, 16, 24 | 24, 26, 34, 40 veya 50 | Platform; ayrıca basınç hedefi var |

- Üç hedefin toplamı her vardiyada 90-99 MW arasındadır.
- Kilitlenmemiş baralarda artık yük birikir (15 saniyede 1 MW, en çok 7). Sıfırlanan bara 45 saniye temiz kalır.
- Her hat için sıra: şalterleri indir, barayı sıfırla, hedefe getir, senkron kilidine bas.

| Durum | Sonuç |
|---|---|
| 1-100 MW | Kararlı |
| 100 MW üstü | 7 saniyede arıza, aşım 30 MW ve üstündeyse 2 saniyede |
| 0 MW | 14 saniyede arıza |
| Ana şalter düşük | 60 saniyede arıza |
| Yanlış MW'ta senkron | Hemen arıza |

Arıza oyunu bitirmez: ark, 0,8-1,5 saniye sessizlik, sonra son kontrol noktası. Sayaçtan 20 saniye gider ama kontrol noktasının en az süresinin altına inmez.

## Kayıt: `santral_save_v1`

`localStorage` anahtarı. Exe aynı metni `%LOCALAPPDATA%\SonVardiya\santral_save_v1.json` dosyasına da yazar.

```
{ version, touched, settings, seed,
  phase: 'hat' | 'salter' | 'tahliye' | 'acik',
  time, run, read, main, gate,
  br:    { A: [0|1, 0|1, 0|1], B: [...], C: [...] },
  res:   { A, B, C },     // artık yük (MW)
  clean: { A, B, C },     // baranın temiz kalacağı süre (sn)
  lock:  { A, B, C },
  valve: [0-3, 0-3], notes: [id], faults, sc: { korku: adet },
  pos: { x, y, z, yaw } }
```

## Kendi seslerin

Kayıtları `audio/` klasörüne koy, adlarını `audio_manifest.json` içine yaz. Exe'de bu ikisi exe'nin yanına da konabilir. Eksik veya bozuk dosyada oyun kendi ürettiği sesi çalar. `santral.html` dosyasına çift tıklayınca ses dosyaları okunmaz; `baslat.py`, exe veya yerel sunucu gerekir.

## Exe paketlemek

`santral` klasörünün içinde:

```
py -m pip install "pywebview>=5" pyinstaller
py -m PyInstaller --noconfirm --onefile --windowed --name SonVardiya --add-data "santral.html;." --add-data "audio_manifest.json;." --add-data "audio;audio" --distpath . baslat.py
```

Bütün süre, eşik ve ses ayarları `santral.html` içindeki `CONFIG` bölümünde.
