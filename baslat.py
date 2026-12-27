"""Otomat başlatıcısı: oyunu pywebview penceresinde açar, kaydı yerel JSON dosyasında tutar.

Kurulum:   py -m pip install "pywebview>=5"
Çalıştır:  py baslat.py
Tam ekran: py baslat.py --tam-ekran
"""
import argparse
import base64
import json
import os
import sys
import threading
from pathlib import Path

OYUN = "istanbul_apartmani_korku.html"
KAYIT = "istanbul_apartmani_save_v1.json"
EN_BUYUK_KAYIT = 1_000_000  # karakter; normal kayıt birkaç KB
EN_BUYUK_SES = 30_000_000  # bayt
SES_UZANTILARI = {".ogg", ".mp3", ".wav", ".m4a", ".flac", ".opus"}


def oyun_yolu() -> Path:
    # PyInstaller ile paketlenirse dosyalar _MEIPASS altına açılır
    return Path(getattr(sys, "_MEIPASS", Path(__file__).resolve().parent)) / OYUN


def ses_kokleri() -> list[Path]:
    """audio_manifest.json ve audio/ için bakılacak yerler: önce exe'nin yanı, sonra paketin içi."""
    yanim = Path(sys.executable if getattr(sys, "frozen", False) else __file__).resolve().parent
    return list(dict.fromkeys([yanim, oyun_yolu().parent]))


def veri_klasoru() -> Path:
    if sys.platform == "win32":
        kok = Path(os.environ.get("LOCALAPPDATA") or Path.home() / "AppData" / "Local")
    elif sys.platform == "darwin":
        kok = Path.home() / "Library" / "Application Support"
    else:
        kok = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local" / "share")
    return kok / "Otomat"


def hata_goster(mesaj: str) -> None:
    """Konsolsuz exe'de stderr yoktur, mesaj kutusu aç."""
    if sys.stderr is not None:
        print(mesaj, file=sys.stderr)
    elif sys.platform == "win32":
        import ctypes

        ctypes.windll.user32.MessageBoxW(None, mesaj, "Otomat", 0x10)


def coz(metin):
    """Geçerli bir kayıt nesnesi döndürür, değilse None."""
    try:
        veri = json.loads(metin)
    except (TypeError, ValueError, RecursionError):
        return None
    return veri if isinstance(veri, dict) else None


def damga(veri) -> float:
    deger = (veri or {}).get("touched", 0)
    return deger if isinstance(deger, (int, float)) else 0


class Api:
    """Oyunun çağırdığı köprü: window.pywebview.api.save_state / load_state"""

    # Alt çizgili adlar JavaScript tarafına açılmaz.
    def __init__(self, dosya: Path):
        self._dosya = dosya
        self._kilit = threading.Lock()  # pywebview her çağrıyı ayrı iş parçacığında çalıştırır

    def _oku(self):
        try:
            return self._dosya.read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            return None

    def load_state(self):
        with self._kilit:
            metin = self._oku()
            return metin if coz(metin) is not None else None

    def audio_manifest(self):
        for kok in ses_kokleri():
            try:
                return (kok / "audio_manifest.json").read_text(encoding="utf-8-sig")
            except (OSError, UnicodeDecodeError):
                continue
        return None

    def read_audio(self, ad):
        """audio/ içindeki tek bir ses dosyasını base64 döndürür; klasörün dışına çıkılamaz."""
        if not isinstance(ad, str):
            return None
        for kok in ses_kokleri():
            klasor = (kok / "audio").resolve()
            try:
                dosya = (klasor / ad).resolve()
                if not dosya.is_relative_to(klasor) or dosya.suffix.lower() not in SES_UZANTILARI:
                    return None
                if dosya.is_file() and dosya.stat().st_size <= EN_BUYUK_SES:
                    return base64.b64encode(dosya.read_bytes()).decode("ascii")
            except (OSError, ValueError):
                continue
        return None

    def save_state(self, metin):
        if not isinstance(metin, str) or len(metin) > EN_BUYUK_KAYIT:
            return False
        yeni = coz(metin)
        if yeni is None:
            return False
        with self._kilit:
            # Geç kalan eski bir çağrı yeni kaydın üzerine yazmasın
            if damga(yeni) < damga(coz(self._oku())):
                return True
            gecici = self._dosya.with_suffix(".tmp")
            try:
                # Önce geçici dosyaya: yazarken kapanırsa eski kayıt sağlam kalır
                gecici.write_text(metin, encoding="utf-8")
                os.replace(gecici, self._dosya)
            except OSError as hata:
                if sys.stderr is not None:
                    print(f"Kayıt yazılamadı: {hata}", file=sys.stderr)
                return False
        return True


def main() -> int:
    secenek = argparse.ArgumentParser(description="Otomat")
    secenek.add_argument("--tam-ekran", action="store_true", help="tam ekran aç (kapatmak için Alt+F4)")
    secenek.add_argument("--debug", action="store_true", help="geliştirici araçlarını aç")
    arg = secenek.parse_args()

    oyun = oyun_yolu()
    if not oyun.is_file():
        hata_goster(f"Oyun dosyası bulunamadı: {oyun}")
        return 1
    try:
        import webview
    except ImportError:
        hata_goster('pywebview kurulu değil. Kurmak için: py -m pip install "pywebview>=5"')
        return 1

    klasor = veri_klasoru()
    klasor.mkdir(parents=True, exist_ok=True)
    webview.create_window(
        "Otomat",
        url=oyun.as_uri(),
        js_api=Api(klasor / KAYIT),
        width=1280,
        height=720,
        min_size=(900, 600),
        fullscreen=arg.tam_ekran,
        background_color="#000000",
    )
    # private_mode=False: localStorage da kalıcı olur, JSON dosyasıyla birbirini yedekler
    webview.start(private_mode=False, storage_path=str(klasor / "webview"), debug=arg.debug)
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as hata:
        hata_goster(f"Oyun açılamadı: {hata}\n\nMicrosoft Edge WebView2 Runtime kurulu mu?")
        sys.exit(1)
