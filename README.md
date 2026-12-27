# Otomat

1978 kışında, boşaltılmış bir İstanbul apartmanında geçen birinci şahıs psikolojik korku oyunu. Daire 4'e bir teslim tutanağı bırakacaksın. Ama binada saatler, sayaçlar ve kilitler ters işliyor.

Canavar yok, hayalet yok. Korku mekandan, sesten ve sessizlikten geliyor.

> Ani yüksek sesler ve kısa ışık çakmaları içerir. Ayarlardan "Flaş Azaltma" açılabilir.

## Oynamak

- **En kolayı (Windows):** [Otomat.exe dosyasını indir](https://github.com/apocan1453/otomat-korku-oyunu/releases/latest/download/Otomat.exe) ve çift tıkla. Dosya imzasız olduğu için Windows uyarı gösterebilir: "Ek bilgi" → "Yine de çalıştır".
- **Tarayıcıda:** `istanbul_apartmani_korku.html` dosyasını Chrome veya Edge ile aç.
- **Pencerede:** Python 3.9 veya üstüyle:

  ```
  py -m pip install "pywebview>=5"
  py baslat.py
  ```

İnternet bağlantısı gerekmez.

## Kontroller

| Tuş | İşlev |
|---|---|
| W A S D, fare | Yürü, bak |
| E | Etkileşim |
| F / R | El feneri / pil değiştir |
| Tab / J | Görev ve ipucu defteri |
| Esc / O | Duraklat, ayarlar |
| F3 / H | Debug paneli |

## Tek exe üretmek

```
py -m pip install pyinstaller
py -m PyInstaller --noconfirm --onefile --windowed --name Otomat --add-data "istanbul_apartmani_korku.html;." --distpath . baslat.py
```

## Kendi ses kayıtların

Kayıtları `audio/` klasörüne koy, adlarını `audio_manifest.json` içine yaz. Boş bırakılan sesleri oyun kendisi üretir. Dosyalar `baslat.py`, exe veya bir yerel sunucuyla açıldığında okunur; HTML'ye çift tıklayınca okunmaz.

## Teknik

Tek HTML dosyası: Three.js r160 (MIT, dosyanın içine gömülü), Web Audio API, prosedürel dokular ve fiziksel modellemeyle üretilen sesler. Dışarıdan model, doku veya ses dosyası kullanılmaz.
