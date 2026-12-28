"""Gerici ortam seslerini üretir. Yalnızca Python standart kütüphanesi gerekir.

Çalıştır: python godot/tools/sfx/gerilim.py            (hepsi)
          python godot/tools/sfx/gerilim.py fisilti    (tek ses)
Dosyalar sounds/ içine ad_0.wav, ad_1.wav... olarak yazılır, kazanc.json güncellenir.
"""
import array, json, math, random, sys, wave
from pathlib import Path

SR = 44100
TAU = 2 * math.pi
HEDEF = Path(__file__).resolve().parents[2] / "sounds"
sin, exp, tanh = math.sin, math.exp, math.tanh


def bant(x, f, q):
    """Bant geçiren süzgeç. f sabit ya da t -> Hz işlevi olabilir."""
    a = b = 0.0; y = [0.0] * len(x); k = 1 / q; g = 0.0; islev = callable(f)
    if not islev: g = math.tan(math.pi * f / SR)
    for i, v in enumerate(x):
        if islev and i % 64 == 0: g = math.tan(math.pi * min(f(i / SR), SR * 0.45) / SR)
        h = 1 / (1 + g * (g + k)); v1 = h * (a + g * (v - b)); v2 = b + g * v1; a = 2 * v1 - a; b = 2 * v2 - b; y[i] = v1 * k
    return y


def alcak(x, f):
    k = 1 - exp(-TAU * f / SR); a = b = 0.0; y = [0.0] * len(x)
    for i, v in enumerate(x): a += (v - a) * k; b += (a - b) * k; y[i] = b
    return y


def gurultu(sn, r): return [r.uniform(-1, 1) for _ in range(int(sn * SR))]


def gezgin(r, hiz, lo, hi):
    n = [r.uniform(lo, hi) for _ in range(400)]
    def f(t):
        u = t * hiz; i = int(u) % 399; p = u - int(u); p = p * p * (3 - 2 * p); return n[i] + (n[i + 1] - n[i]) * p
    return f


def topla(*k):
    n = max(len(x) for x, _ in k); y = [0.0] * n
    for x, g in k:
        for i, v in enumerate(x): y[i] += v * g
    return y


def zarf(x, f): return [v * f(i / SR) for i, v in enumerate(x)]


def bitir(x, tepe=0.79, dongu=False, son=0.04):
    m = sum(x) / len(x); x = [v - m for v in x]
    if not dongu:
        a, b = int(0.004 * SR), int(son * SR); n = len(x)
        for i in range(a): x[i] *= i / a
        for i in range(b): x[n - 1 - i] *= 0.5 - 0.5 * math.cos(math.pi * i / b)
    m = max(abs(v) for v in x) or 1; return [v / m * tepe for v in x]


def darbeler(sn, anlar): # [(an, genlik)] -> dürtü dizisi
    x = [0.0] * int(sn * SR)
    for t, a in anlar:
        i = int(t * SR)
        if 0 <= i < len(x) - 1: x[i] += a; x[i + 1] -= a * 0.6
    return x


def d_gerilim(r, _):
    """12 sn'lik dikişsiz uğultu: birbirine çok yakın, uyumsuz perdeler vuru yapar. Her frekans döngüye tam sığar."""
    T = 12; n = T * SR; y = [0.0] * n
    for hz, a in [(36.5, .7), (38.1, .6), (54.6, .5), (57.7, .5), (73.0, .45), (77.4, .4), (109.3, .26), (115.6, .24), (155.5, .13), (164.8, .13), (233.2, .05), (247.0, .05)]:
        w = TAU * round(hz * T) / n; p = r.uniform(0, TAU); m = TAU * r.randint(1, 5) / n; q = r.uniform(0, TAU)
        for i in range(n): y[i] += a * sin(w * i + p) * (0.6 + 0.4 * sin(m * i + q))
    h = alcak(gurultu(T + 1, r), 160); f = SR
    for i in range(n): y[i] += 5 * (h[i] * math.sqrt(i / f) + h[n + i] * math.sqrt(1 - i / f) if i < f else h[i])
    return bitir(y, 0.7, True)


def kalp(r, _):
    y = [0.0] * int(0.75 * SR)
    for t0, a, f0 in [(0.01, 1, 62), (0.27, 0.62, 74)]:
        p = 0.0
        for i in range(int(0.3 * SR)):
            t = i / SR; p += TAU * (36 + (f0 - 36) * exp(-t * 26)) / SR; k = int(t0 * SR) + i
            if k < len(y): y[k] += a * sin(p) * min(1, t / 0.006) * exp(-t * 15)
    return bitir([tanh(v * 2.2) for v in y], 0.8)


def fisilti(r, v):
    """Ne dediği seçilemeyen fısıltı: biçimlendirilmiş nefes, hece hece."""
    T = 2.4 + v * 0.5; x = gurultu(T, r); hece = gezgin(r, 6.3, -0.5, 1); ses = topla((bant(x, gezgin(r, 5, 480, 950), 5), 1), (bant(x, gezgin(r, 5, 1150, 2500), 7), 1.1), (bant(x, gezgin(r, 4, 2900, 4300), 6), 0.6))
    islik = bant(gurultu(T, r), 6200, 2.5); s = gezgin(r, 4.1, -1.6, 1)
    return bitir([(a * max(0, hece(i / SR)) + 0.55 * b * max(0, s(i / SR))) * min(1, i / SR / 0.3) * min(1, (T - i / SR) / 0.5) for i, (a, b) in enumerate(zip(ses, islik))])


def tirnak(r, v):
    """Sıvanın içinden gelen tırnak: kısa, düzensiz, tutunup bırakan çizikler."""
    T = 2.3; an = []; t = 0.05
    for _ in range(3 + v):
        sure = r.uniform(0.14, 0.38); u = t
        while u < t + sure:
            k = (u - t) / sure; an.append((u, sin(math.pi * k) * r.uniform(0.3, 1))); u += r.uniform(0.6, 1.4) / (170 + 260 * k)
        t += sure + r.uniform(0.09, 0.3)
        if t > T - 0.4: break
    x = darbeler(T, an); return bitir(topla((bant(x, 780, 6), 1), (bant(x, 1650, 9), 0.9), (bant(x, 2900, 8), 0.5), (bant(x, 230, 3), 0.8)))


def surukleme(r, v):
    """Üst katta ağır bir şey sürükleniyor, duruyor, yine sürükleniyor."""
    T = 4.0; x = gurultu(T, r); tut = gezgin(r, 19, 0, 1); dur = [(0.1, 1.3), (1.75, 2.5), (2.85, 3.4)]
    def e(t):
        for a, b in dur:
            if a < t < b: return min(1, (t - a) / 0.12, (b - t) / 0.07) * (0.25 + tut(t) ** 2)
        return 0.0
    y = topla((bant(x, gezgin(r, 3, 120, 230), 2.5), 1.4), (bant(x, gezgin(r, 5, 380, 620), 4), 0.45)); y = zarf(y, e)
    g = darbeler(T, [(3.46, 40)]); return bitir(alcak(topla((y, 1), (bant(g, 72, 5), 9)), 900))


def kosma(r, v):
    """Tavanın üstünde koşan küçük, çıplak ayaklar."""
    T = 2.0; an = []; t = 0.05
    for i in range(9): an.append((t, 30 * (1 - i * 0.07) * r.uniform(0.75, 1) * (1 if i % 2 else 0.8))); t += r.uniform(0.145, 0.19)
    x = darbeler(T, an); return bitir(alcak(topla((bant(x, 88, 4), 1.5), (bant(x, 164, 4), 1), (bant(x, 310, 3), 0.4)), 420))


def inilti(r, v):
    """Binanın gövdesinden gelen uzun metal iniltisi."""
    T = 4.6; p = gezgin(r, 1.1, 0.94, 1.07); an = []; t = 0.0; f0 = [58, 47, 66][v]
    while t < T: an.append((t, 1)); t += r.uniform(0.985, 1.015) / (f0 * (1.14 - 0.2 * t / T) * p(t))
    x = darbeler(T, an); y = topla(*[(bant(x, f * (1 + v * 0.06), q), a) for f, q, a in [(141, 14, 1), (233, 18, .9), (379, 22, .6), (612, 24, .3)]])
    return bitir(zarf(y, lambda t: sin(math.pi * min(1, t / T)) ** 1.6), son=0.2)


def yayli(r, v):
    """Yarım ses arayla sıkışmış yaylılar: yavaşça yükselir, tam açılmadan söner."""
    T = 5.5; n = int(T * SR); y = [0.0] * n; taban = [311, 277][v]
    for k in range(6):
        f = taban * 2 ** (k * 0.93 / 12); p = r.random(); w = gezgin(r, 5.5, 0.995, 1.005)
        for i in range(n):
            t = i / SR
            if i % 32 == 0: a = f * w(t) * (1 + 0.05 * (t / T) ** 2) / SR; tr = 0.65 + 0.35 * sin(TAU * (9 + k * 0.4) * t + k)
            p = (p + a) % 1; y[i] += (2 * p - 1) * tr
    return bitir(zarf(topla((bant(y, 1100, 0.8), 1), (alcak(y, 500), 0.5)), lambda t: (min(1, t / 4.4)) ** 2.2 * min(1, max(0, (T - t) / 1.0))), son=0.3)


def kutu(r, v):
    """Kurması biten müzik kutusu: gittikçe yavaşlar, son notayı çalmaz."""
    T = 9.0; y = [0.0] * int(T * SR); t = 0.05
    for i, s in enumerate([0, 3, 2, -1, 0, -4, -5, -2, -6]):
        f = 1046 * 2 ** ((s - v * 2 - i * 0.07) / 12)
        for m, a, d in [(1, 1, 1.5), (2.01, .35, .8), (3.03, .22, .4), (5.42, .16, .14)]:
            w = TAU * f * m / SR
            for q in range(int(d * 2.2 * SR)):
                k = int(t * SR) + q
                if k >= len(y): break
                y[k] += a * sin(w * q) * exp(-q / SR * 3.6 / d) * min(1, q / 60)
        t += 0.42 + i * 0.085
    return bitir(y, son=0.3)


def hirilti(r, v):
    """Boğazdan gelen ıslak, alçak hırıltı."""
    T = 2.1 + v * 0.3; w = gezgin(r, 3, 0.85, 1.2); an = []; t = 0.02
    while t < T: an.append((t, r.uniform(0.4, 1))); t += r.uniform(0.82, 1.18) / ((31 + v * 5) * w(t))
    x = darbeler(T, an); n = gurultu(T, r); y = topla(*[(bant(x, f, q), a) for f, q, a in [(118, 4, 1), (gezgin(r, 4, 260, 420), 5, .9), (gezgin(r, 4, 700, 1050), 6, .5)]], (bant(n, gezgin(r, 6, 500, 1100), 2), 0.05))
    return bitir([tanh(q * 3) for q in bitir(zarf(y, lambda t: min(1, t / 0.25) * min(1, (T - t) / 0.7) * (0.6 + 0.4 * sin(t * 17 + v))))], son=0.1)


def surunme(r, v):
    """Yerde çekilen beden: önce el vurur, sonra ağır sürtünme, tırnak zemine takılır."""
    T = 0.95; x = gurultu(T, r); tut = gezgin(r, 26, 0.2, 1); el = darbeler(T, [(0.02, 30), (0.035, 16), (0.05, 9)]); an = []; t = 0.2
    while t < 0.72: an.append((t, r.uniform(0.2, 1))); t += r.uniform(0.6, 1.5) / 150
    s = zarf(topla((bant(x, gezgin(r, 6, 170, 330), 1.8), 1), (bant(x, gezgin(r, 7, 700, 1300), 2.5), 0.3)), lambda t: tut(t) * (min(1, (t - 0.1) / 0.12) * min(1, (0.88 - t) / 0.3) if 0.1 < t < 0.88 else 0))
    tr = darbeler(T, an); return bitir(topla((s, 1), (bant(el, 95, 4), 1.6), (bant(el, 420, 4), 0.5), (bant(tr, 1900, 8), 0.12), (bant(tr, 3100, 8), 0.07)), son=0.08)


SESLER = {"surunme": (surunme, 4), "hirilti": (hirilti, 3), "d_gerilim": (d_gerilim, 1), "kalp": (kalp, 1), "fisilti": (fisilti, 3), "tirnak": (tirnak, 3), "surukleme": (surukleme, 2), "kosma": (kosma, 2), "inilti": (inilti, 3), "yayli": (yayli, 2), "kutu": (kutu, 2)}

if __name__ == "__main__":
    dosya = HEDEF / "kazanc.json"; kazanc = json.loads(dosya.read_text(encoding="utf-8"))
    for ad in sys.argv[1:] or SESLER:
        islev, adet = SESLER[ad]
        for v in range(adet):
            x = islev(random.Random(f"{ad}{v}"), v)
            with wave.open(str(HEDEF / f"{ad}_{v}.wav"), "wb") as w:
                w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(array.array("h", (int(q * 32767) for q in x)).tobytes())
        kazanc[ad] = [1.0] * adet; dosya.write_text(json.dumps(kazanc), encoding="utf-8")
        print(ad, adet)
