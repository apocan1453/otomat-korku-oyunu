class_name Cfg
extends RefCounted
## Oyunun bütün sayısal ayarları burada.

const VARSAYILAN := {
	"master": 1.0, "ambience": 1.0, "scarePeak": 1.0, "soundMode": "kulaklik", "silence": true,
	"quality": "orta", "resolution": 1.0, "shadows": "auto", "bloom": true, "sharpness": "auto", "fpsLimit": 0,
	"sensitivity": 1.0, "invertY": false, "fov": 75.0, "scareZoom": true, "shake": 1.0, "torchSway": 0.5,
	"flashReduce": 0.0, "captions": false, "claustro": 0.5, "fullscreen": false, "canavar": true,
}
const SINIR := {
	"master": [0.0, 1.0], "ambience": [0.0, 1.0], "scarePeak": [0.1, 1.0], "resolution": [0.5, 1.0], "sensitivity": [0.2, 3.0], "fov": [65.0, 90.0],
	"shake": [0.0, 1.0], "torchSway": [0.0, 1.0], "flashReduce": [0.0, 1.0], "claustro": [0.0, 1.0],
}
const SECENEK := {
	"soundMode": ["kulaklik", "hoparlor"], "quality": ["dusuk", "orta", "yuksek", "ultra"], "shadows": ["auto", "dusuk", "orta", "yuksek", "ultra"],
	"sharpness": ["auto", "dusuk", "orta", "yuksek", "ultra"], "fpsLimit": [0, 30, 60, 120],
}
## olcek: çözünürlük, golge: gölge atlası, yumusak: gölge süzgeci, sapma: doku keskinliği (mipmap), aniso: 0-4 (1x-16x)
const KADEME := {
	"dusuk": {"ad": "Düşük", "olcek": 0.75, "golge": 1024, "yumusak": 0, "msaa": 0, "aniso": 0, "sapma": 0.75, "parcacik": 60, "bloom": false},
	"orta": {"ad": "Orta", "olcek": 1.0, "golge": 4096, "yumusak": 2, "msaa": 1, "aniso": 2, "sapma": 0.0, "parcacik": 130, "bloom": true},
	"yuksek": {"ad": "Yüksek", "olcek": 1.0, "golge": 4096, "yumusak": 3, "msaa": 2, "aniso": 3, "sapma": -0.25, "parcacik": 180, "bloom": true},
	"ultra": {"ad": "Ultra", "olcek": 1.0, "golge": 8192, "yumusak": 4, "msaa": 3, "aniso": 4, "sapma": -0.5, "parcacik": 220, "bloom": true},
}

const HIZ := 2.15
const KOSMA := 1.4 ## Shift basılıyken hız çarpanı
const IVME := 9.0
const YARICAP := 0.26
const GOZ := 1.62
const BOY := 1.72
const BASAMAK := 0.5
const FARE := 0.0021
const FARE_TAVAN := 180.0
const SALLANMA := 0.022
const ADIM := 0.74
const KOSU_ADIM := 0.98
const ERISIM := 1.75

const FENER := 38.0
const FENER_YAKIN := {"full": 2.3, "min": 0.26, "pow": 1.2} ## yakın yüzeyde fener kısılır
const DOLGU := 0.3 ## fenersizken çevrede kalan soluk ışık
const DOLGU_FENER := 0.35
const OTOMAT_ISIK := 9.0
const SALON_ISIK := 9.0
const SOKAK := 1100.0
const SOKAK_MERDIVEN := 420.0
const DELIK := 420.0
const OTOMAT_UYARI := 3.5

const KORKU_ARASI := 28.0
const KORKU_BASLANGIC := 25.0
const SESSIZLIK := [0.8, 1.5]
const GERILIM_ARTISI := 1.0 / 110.0
const ON_KISMA := {"level": 0.55, "time": 0.2}
const FLAS_AZALTMA := 0.88

const EK_ARA := 40.0
const EK_BASLANGIC := 30.0
const KLOSTRO := {"perStage": [0.0, 0.0, 0.08, 0.16, 0.24, 0.34], "perStep": 0.03, "fov": 9.0}
const OLAY := {
	"kayma": {"label": "Koridor kayması", "min": 2, "max": 4, "cooldown": 95.0, "shift": [0.4, 0.75]},
	"dar": {"label": "Daralan sahanlık", "min": 3, "max": 5, "cooldown": 160.0, "shift": [0.4, 0.55]},
	"duvar": {"label": "Kapının ardı duvar", "min": 2, "max": 4, "cooldown": 600.0, "once": true},
	"sureklilik": {"label": "Süreklilik kopukluğu", "min": 1, "max": 5, "cooldown": 34.0},
	"yanki": {"label": "Yanıltıcı ayak sesi", "min": 2, "max": 5, "cooldown": 150.0, "loud": true},
	"kirpma": {"label": "Göz kırpma", "min": 2, "max": 5, "cooldown": 190.0, "loud": true, "windows": 4, "visible": [0.10, 0.16], "gap": [0.42, 0.62]},
	"asansor": {"label": "Asansör şaftı", "min": 2, "max": 4, "cooldown": 280.0, "loud": true, "radius": 2.3},
	"mektup": {"label": "Kapı altı zarfı", "min": 2, "max": 4, "cooldown": 300.0, "loud": true},
	"sayac": {"label": "Çıldıran sayaç", "min": 2, "max": 4, "cooldown": 340.0, "loud": true, "radius": 2.6, "spin": 4.0},
	"sahteCikis": {"label": "Sahte çıkış", "min": 5, "max": 5, "cooldown": 0.0, "once": true, "patience": 26.0},
}

## Pusu: korkunun oyuncu dalmışken ve beklemezken gelmesi. Süreler saniye; [en az, en çok] aralıkları her seferinde yeniden çekilir.
const PUSU := {"pencere": 8.0, "bakis": 7.0, "dagilma": 4.0, "esik": [0.45, 1.05], "ilk": [40.0, 90.0], "bekleme": [35.0, 110.0], "ara": 16.0, "enAz": 90.0, "ortalama": 150.0, "artci": 0.25}
## Silüetler: ilk görünme ve iki görünme arası (sn).
const SILUET := {"ilk": [55.0, 110.0], "bekleme": [50.0, 140.0]}
## Takip eden yaratık: aşama başından ilk olası an (sn), takip süresi (sn), hız (oyuncu yürürken 2.15, koşarken 3.0 m/sn).
const TAKIP := {"ilk": [50.0, 170.0], "sure": [8.0, 13.0], "hiz": 2.3}
## Ana korkuların beklemesi ve süresi her seferinde bu aralıkla çarpılır, ezberlenemez.
const OYNAMA := [0.55, 1.5]

const IPUCU := 3
const OTOMAT_SURE := [0.0, 25.0, 24.0, 20.0, 18.0, 16.0]
const BANYO := {"early": 0.9, "late": 1.7}
const PIL := {"drain": 480.0, "trickle": 1.0 / 900.0, "trickleMax": 0.18, "perCell": 0.6}
const KARANLIK := {"dark": 1.0 / 75.0, "torch": 1.0 / 260.0, "light": 1.0 / 9.0, "warn": 0.55}
const BASINC := {"perValve": 170.0, "wrong": 40.0, "warnAt": 45.0}

## Beş ana korku. Aşama kuralları s1..s5: delay (aşama başından bekleme), cooldown, once, gain, variant, silent (yalnızca sessizlik gelir).
const KORKU := {
	"komurluk": {"key": 1, "label": "Kömürlük mazgalı", "gain": 1.0, "shake": 0.15, "shakeTime": 0.38, "silenceAfter": 1.35,
		"s1": {"on": false}, "s2": {"on": true, "delay": 15, "cooldown": 260, "gain": 1.0, "variant": "tek"}, "s3": {"on": true, "delay": 200, "cooldown": 420, "gain": 0.8, "variant": "cift"},
		"s4": {"on": true, "delay": 120, "cooldown": 420, "once": true, "gain": 0.85, "variant": "cift"}, "s5": {"on": true, "delay": 20, "cooldown": 999, "once": true, "silent": true}},
	"gozetleme": {"key": 2, "label": "Gözetleme deliği", "gain": 0.95, "radius": 1.75, "gazeDot": 0.972, "gazeTime": 0.5, "flashMs": 180, "silenceAfter": 0.52,
		"s1": {"on": true, "delay": 0, "cooldown": 30, "once": true, "gain": 0.95, "variant": "flas"}, "s2": {"on": true, "delay": 240, "cooldown": 300, "once": true, "gain": 0.9, "variant": "flas"},
		"s3": {"on": true, "delay": 90, "cooldown": 300, "once": true, "gain": 1.0, "variant": "fener"}, "s4": {"on": true, "delay": 0, "cooldown": 0, "once": true, "gain": 1.0, "variant": "flas"}, "s5": {"on": true, "delay": 10, "cooldown": 999, "once": true, "silent": true}},
	"panjur": {"key": 3, "label": "Panjur tokadı", "gain": 1.0, "zoneZ": -5.0, "secondSlam": 0.34, "silenceAfter": 1.05, "silence": 1.0,
		"s1": {"on": true, "delay": 120, "cooldown": 300, "once": true, "gain": 0.85, "variant": "iki"}, "s2": {"on": true, "delay": 300, "cooldown": 300, "once": true, "gain": 0.95, "variant": "iki"},
		"s3": {"on": true, "delay": 60, "cooldown": 240, "gain": 1.0, "variant": "uc"}, "s4": {"on": true, "delay": 90, "cooldown": 300, "once": true, "gain": 1.0, "variant": "uc"}, "s5": {"on": true, "delay": 15, "cooldown": 999, "once": true, "silent": true}},
	"petek": {"key": 4, "label": "Petek koçbaşı", "gain": 0.95, "stillTime": 3.2, "buildTime": 5.2, "strobes": 3, "strobeOn": 0.13, "strobeOff": 0.24, "silenceAfter": 1.5,
		"s1": {"on": true, "delay": 240, "cooldown": 400, "once": true, "gain": 0.85, "variant": "yavas", "build": 1.0}, "s2": {"on": true, "delay": 420, "cooldown": 400, "once": true, "gain": 0.9, "variant": "yavas", "build": 0.85},
		"s3": {"on": true, "delay": 45, "cooldown": 210, "gain": 1.0, "variant": "hizli", "build": 0.6}, "s4": {"on": false}, "s5": {"on": true, "delay": 15, "cooldown": 999, "once": true, "silent": true, "build": 0.8}},
	"telefon": {"key": 5, "label": "Dahili hat patlaması", "gain": 1.0, "radius": 1.5, "lingerTime": 4.5, "fov": 58.0, "fovSpeed": 16.0, "fovHold": 0.55, "clockBackMin": 34.0, "silenceAfter": 0.62,
		"s1": {"on": true, "delay": 180, "cooldown": 400, "once": true, "gain": 0.85, "variant": "zil"}, "s2": {"on": true, "delay": 0, "cooldown": 60, "once": true, "gain": 1.0, "variant": "zil"},
		"s3": {"on": true, "delay": 0, "cooldown": 60, "once": true, "gain": 1.0, "variant": "cift"}, "s4": {"on": true, "delay": 0, "cooldown": 60, "once": true, "gain": 1.0, "variant": "cift"}, "s5": {"on": true, "delay": 15, "cooldown": 999, "once": true, "silent": true}},
}
