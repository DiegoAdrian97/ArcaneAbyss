"""Toolbox de sintesis: filtros, resonadores modales, voces, granos, reverb y E/S."""
import os
import struct
import subprocess
import zlib

import numpy as np
from numba import njit
from scipy import signal
from scipy.ndimage import minimum_filter1d, uniform_filter1d

SR = 44100
TAU = 2 * np.pi
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
_rng = np.random.default_rng(0)


def seed(name: str) -> None:
    """Semilla por nombre de archivo: regenerar da siempre los mismos bytes."""
    global _rng
    _rng = np.random.default_rng(zlib.crc32(name.encode()))


def rnd(lo: float = 0.0, hi: float = 1.0) -> float:
    return float(_rng.uniform(lo, hi))


def rng():
    return _rng


def ns(sec: float) -> int:
    return max(1, int(round(sec * SR)))


def t_(sec: float) -> np.ndarray:
    return np.arange(ns(sec)) / SR


def noise(sec: float) -> np.ndarray:
    return _rng.standard_normal(ns(sec)) * 0.3


def pink(sec: float) -> np.ndarray:
    n = ns(sec)
    spec = np.fft.rfft(_rng.standard_normal(n))
    f = np.fft.rfftfreq(n, 1 / SR)
    spec /= np.sqrt(np.maximum(f, 20.0))
    return norm(np.fft.irfft(spec, n), 0.8)


def brown(sec: float) -> np.ndarray:
    return norm(hp(signal.lfilter([1], [1, -0.995], noise(sec)), 25), 0.8)


def norm(x: np.ndarray, peak: float = 1.0) -> np.ndarray:
    m = np.max(np.abs(x))
    return x * (peak / m) if m > 1e-12 else x


def curve(sec: float, *pts) -> np.ndarray:
    """Envolvente por puntos (tiempo_relativo 0..1, valor)."""
    n = ns(sec)
    xs, ys = zip(*pts)
    return np.interp(np.linspace(0, 1, n), xs, ys)


def env(sec: float, a: float = 0.003, d: float = 0.2, hold: float = 0.0) -> np.ndarray:
    """Ataque lineal, meseta y caida exponencial (d = tiempo hasta -60 dB)."""
    t = t_(sec)
    e = np.minimum(1.0, t / max(a, 1e-4)) * np.exp(-6.9 * np.maximum(0.0, t - a - hold) / max(d, 1e-4))
    return fade(e, 0.0005, 0.008)


def fade(x: np.ndarray, a: float = 0.002, r: float = 0.01) -> np.ndarray:
    x = np.array(x, dtype=float)
    na, nr = min(ns(a), len(x)), min(ns(r), len(x))
    x[:na] *= np.linspace(0, 1, na)
    x[-nr:] *= np.linspace(1, 0, nr)
    return x


def _sos(kind, f, order):
    nyq = SR / 2
    wn = np.clip(np.asarray(f, dtype=float) / nyq, 1e-4, 0.995)
    return signal.butter(order, wn, kind, output="sos")


def lp(x, f, order=2):
    return signal.sosfilt(_sos("lowpass", f, order), x, axis=0)


def hp(x, f, order=2):
    return signal.sosfilt(_sos("highpass", f, order), x, axis=0)


def bp(x, lo, hi, order=2):
    return signal.sosfilt(_sos("bandpass", [lo, hi], order), x, axis=0)


@njit(cache=True)
def _svf(x, fc, q, mode):
    y = np.empty_like(x)
    ic1 = 0.0
    ic2 = 0.0
    for i in range(len(x)):
        g = np.tan(np.pi * min(max(fc[i], 20.0), 18000.0) / 44100.0)
        k = 1.0 / q[i]
        a1 = 1.0 / (1.0 + g * (g + k))
        a2 = g * a1
        v3 = x[i] - ic2
        v1 = a1 * ic1 + a2 * v3
        v2 = ic2 + a2 * ic1 + g * a2 * v3
        ic1 = 2.0 * v1 - ic1
        ic2 = 2.0 * v2 - ic2
        if mode == 0:
            y[i] = v2
        elif mode == 1:
            y[i] = v1 * k
        else:
            y[i] = x[i] - k * v1 - v2
    return y


def svf(x, fc, q=2.0, mode="bp"):
    """Filtro de estado variable con corte variable por muestra."""
    n = len(x)
    fc = np.broadcast_to(np.asarray(fc, dtype=float), (n,)).copy()
    q = np.broadcast_to(np.asarray(q, dtype=float), (n,)).copy()
    return _svf(np.asarray(x, dtype=float), fc, q, {"lp": 0, "bp": 1, "hp": 2}[mode])


def sat(x, drive=2.0):
    return np.tanh(x * drive) / np.tanh(drive)


def mix(*layers):
    """mix((senal, ganancia, retardo_s), ...) sobre un buffer del largo necesario."""
    items = []
    for layer in layers:
        x, g, at = layer + (0.0,) * (3 - len(layer)) if isinstance(layer, tuple) else (layer, 1.0, 0.0)
        items.append((x, g, int(round(at * SR))))
    out = np.zeros(max(len(x) + at for x, _, at in items))
    for x, g, at in items:
        out[at:at + len(x)] += x * g
    return out


def sine(sec, f, phase=None):
    f = np.broadcast_to(np.asarray(f, dtype=float), (ns(sec),))
    return np.sin(TAU * np.cumsum(f) / SR + (rnd(0, TAU) if phase is None else phase))


def saw(sec, f):
    """Diente de sierra con polyBLEP (sin aliasing audible)."""
    f = np.broadcast_to(np.asarray(f, dtype=float), (ns(sec),))
    dt = f / SR
    ph = (np.cumsum(dt) + rnd()) % 1.0
    y = 2 * ph - 1
    m = ph < dt
    u = ph[m] / dt[m]
    y[m] -= u + u - u * u - 1
    m = ph > 1 - dt
    u = (ph[m] - 1) / dt[m]
    y[m] -= u * u + u + u + 1
    return y


def drop(sec, f0, f1, tau=0.06, d=None):
    """Golpe grave con altura que cae."""
    t = t_(sec)
    f = f1 + (f0 - f1) * np.exp(-t / tau)
    return sine(sec, f, 0.0) * env(sec, 0.001, d or sec)


def click(sec=0.004, lo=1500, hi=9000):
    x = noise(sec + 0.01) * env(sec + 0.01, 0.0002, sec)
    return norm(bp(x, lo, hi))


def burst(sec, lo, hi, a=0.002, d=None, order=2):
    return norm(bp(noise(sec), lo, hi, order) * env(sec, a, d or sec))


# ---------------------------------------------------------------- resonadores modales

MATERIALS = {
    # (razones de modos, t60 del modo base, caida de t60 por modo, caida de amplitud)
    "metal": ([1, 1.52, 2.0, 2.67, 3.04, 4.16, 5.43, 6.8, 8.21], 0.9, 0.86, 0.86),
    "piedra": ([1, 1.37, 1.91, 2.43, 3.12, 4.05, 5.2], 0.07, 0.85, 0.8),
    "madera": ([1, 1.59, 2.57, 3.43, 4.2, 6.1], 0.14, 0.72, 0.65),
    "hielo": ([1, 2.32, 3.11, 4.25, 5.41, 6.63, 8.9], 0.35, 0.82, 0.82),
    "hueso": ([1, 2.09, 2.91, 3.62, 5.3], 0.09, 0.75, 0.7),
    "campana": ([0.5, 1, 1.19, 1.56, 2.0, 2.51, 2.66, 3.01, 4.1], 2.8, 0.82, 0.85),
    "tierra": ([1, 1.5, 2.2, 3.1], 0.05, 0.6, 0.6),
}


def modal(freqs, t60s, amps, exc=None, sec=None):
    """Banco de resonadores de 2 polos excitado por un golpe de ruido."""
    sec = sec or max(t60s) * 1.1 + 0.02
    n = ns(sec)
    if exc is None:
        exc = np.zeros(n)
        k = ns(0.0012)
        exc[:k] = _rng.standard_normal(k) * np.hanning(k)
    else:
        exc = np.pad(exc[:n], (0, max(0, n - len(exc))))
    out = np.zeros(n)
    for f, t60, a in zip(freqs, t60s, amps):
        if f >= SR * 0.45:
            continue
        r = np.exp(-6.9 / (t60 * SR))
        w = TAU * f / SR
        y = signal.lfilter([np.sin(w)], [1, -2 * r * np.cos(w), r * r], exc)
        out += norm(y) * a
    return fade(norm(out), 0.0003, min(0.05, sec / 4))


def strike(material, f0, size=1.0, bright=1.0, jitter=0.03, exc=None, sec=None):
    ratios, t60, dk, ak = MATERIALS[material]
    fr = [f0 * r * rnd(1 - jitter, 1 + jitter) for r in ratios]
    ts = [t60 * size * dk ** i * rnd(0.8, 1.2) for i in range(len(ratios))]
    am = [(ak * bright) ** i * rnd(0.6, 1.0) for i in range(len(ratios))]
    return modal(fr, ts, am, exc, sec)


def pluck(f, sec, damp=0.996, bright=0.5):
    """Karplus-Strong."""
    p = int(SR / f - 0.5)
    exc = np.zeros(ns(sec))
    exc[:p] = lp(_rng.uniform(-1, 1, p), 800 + 9000 * bright)
    return fade(norm(_ks(exc, p, damp, SR / f - p - 0.5)), 0.0005, 0.03)


@njit(cache=True)
def _ks(exc, p, damp, frac):
    y = exc.copy()
    c = (1.0 - frac) / (1.0 + frac)
    z = 0.0
    prev = 0.0
    for i in range(p + 1, len(y)):
        avg = 0.5 * (y[i - p] + y[i - p - 1]) * damp
        out = c * avg + prev - c * z
        prev = avg
        z = out
        y[i] += out
    return y


# ---------------------------------------------------------------- granos, silbidos, voces

def grains(sec, rate, fn, density=None):
    """Nube de Poisson: fn(u) devuelve un grano; u = posicion 0..1. density(u) modula."""
    n = ns(sec)
    out = np.zeros(n)
    t = _rng.exponential(1 / rate)
    while t < sec:
        u = t / sec
        if density is None or rnd() < density(u):
            g = fn(u)
            i = int(t * SR)
            m = min(len(g), n - i)
            out[i:i + m] += g[:m] * rnd(0.3, 1.0)
        t += _rng.exponential(1 / rate)
    return out


def whoosh(sec, f0, f1, f2, q=2.5, peak=0.55, air=0.3):
    """Ruido barrido en banda con curva de doppler y envolvente de paso."""
    fc = curve(sec, (0, f0), (peak, f1), (1, f2))
    amp = curve(sec, (0, 0), (peak * 0.6, 0.35), (peak, 1), (peak + (1 - peak) * 0.4, 0.3), (1, 0)) ** 1.3
    x = noise(sec)
    body = svf(x, fc, q)
    return norm((body + air * hp(x, 3500) * amp) * amp)


VOWELS = {  # formantes F1, F2, F3 (Hz)
    "a": (730, 1090, 2440), "e": (530, 1840, 2480), "i": (300, 2290, 3010),
    "o": (500, 880, 2540), "u": (320, 800, 2240), "gr": (420, 1100, 2100),
}


def formants(src, vowels, tract=1.0, q=(7, 9, 11)):
    """Tracto vocal: 3 resonancias que se mueven por la lista de vocales."""
    sec = len(src) / SR
    out = np.zeros(len(src))
    if isinstance(vowels, str) and vowels in VOWELS:
        vowels = [vowels]
    for k, g in enumerate((1.0, 0.6, 0.3)):
        fs = [VOWELS[v][k] * tract for v in vowels]
        if len(fs) == 1:
            fs *= 2
        fc = np.interp(np.linspace(0, 1, len(src)), np.linspace(0, 1, len(fs)), fs)
        out += g * svf(src, fc, q[k])
    return out


def jitter(sec, rate, depth):
    """Ruido lento alrededor de 1 para que la altura no sea de maquina."""
    n = ns(sec)
    k = int(sec * rate) + 3
    return 1 + depth * np.interp(np.linspace(0, k - 1, n), np.arange(k), _rng.standard_normal(k))


def voice(sec, f0, vowels, tract=1.0, breath=0.15, growl=0.0, rough=0.03, sub=0.0, drive=1.5):
    """Criatura: fuente glotal con jitter/shimmer, gruñido (AM irregular), aliento y sub."""
    n = ns(sec)
    f = np.broadcast_to(np.asarray(f0, dtype=float), (n,)) * jitter(sec, 35, rough)
    src = saw(sec, f) * 0.7 + saw(sec, f * 1.006) * 0.3
    src = lp(src, 3500, 1)
    src *= jitter(sec, 60, 0.12)
    if growl:
        am = 0.5 + 0.5 * np.sin(TAU * np.cumsum(f * 0.5 * jitter(sec, 25, 0.25)) / SR)
        src *= 1 - growl + growl * 2 * am ** 2
    asp = noise(sec) * (0.5 + 0.5 * np.maximum(0, np.sin(TAU * np.cumsum(f) / SR)))
    y = formants(src + asp * breath * 3, vowels, tract)
    y = norm(y)
    if sub:
        y += sub * sine(sec, f * 0.5) * jitter(sec, 12, 0.2)
    return norm(sat(y, drive))


def whisper(sec, vowels, tract=1.0):
    return norm(formants(hp(noise(sec), 300), vowels, tract, (9, 12, 14)))


# ---------------------------------------------------------------- espacio

_IR = {"room": (0.35, 6000, 0.004, 14), "crypt": (1.8, 4200, 0.012, 22), "forest": (0.7, 3500, 0.025, 9),
       "cave": (2.8, 3000, 0.022, 30), "hall": (2.6, 6000, 0.02, 20), "open": (1.2, 3000, 0.06, 5)}
_ir_cache = {}


def ir(name, ch=0):
    """Respuesta impulsional sintetica: primeras reflexiones + cola que se oscurece."""
    key = (name, ch)
    if key not in _ir_cache:
        t60, damp, pre, early = _IR[name]
        g = np.random.default_rng(zlib.crc32(f"{name}{ch}".encode()))
        t = np.arange(ns(t60)) / SR
        nz = g.standard_normal(len(t))
        bright = lp(nz, damp) * np.exp(-6.9 * t / (t60 * 0.6))
        dark = lp(nz, damp * 0.25) * np.exp(-6.9 * t / t60)
        tail = (bright + dark) * np.minimum(1, t / (pre * 2))
        tail = np.concatenate([np.zeros(ns(pre)), tail])
        for _ in range(early):
            i = int(g.uniform(0.3, 4.0) * pre * SR)
            tail[i] += g.choice([-1, 1]) * g.uniform(1, 4) * np.exp(-i / (pre * 4 * SR))
        _ir_cache[key] = tail / np.sqrt(np.sum(tail ** 2))
    return _ir_cache[key]


def reverb(x, space="room", wet=0.2, ch=0):
    y = signal.fftconvolve(x, ir(space, ch))
    y[:len(x)] += x * (1 - wet * 0.4)
    y[len(x):] *= wet
    y[:len(x)] -= signal.fftconvolve(x, ir(space, ch))[:len(x)] * (1 - wet)
    return y


def trim(x, db=-55.0):
    """Recorta la cola inaudible."""
    th = np.max(np.abs(x)) * 10 ** (db / 20)
    idx = np.nonzero(np.abs(x) > th)[0]
    end = min(len(x), idx[-1] + ns(0.02)) if len(idx) else len(x)
    return fade(x[:end], 0.0005, min(0.04, end / SR / 3))


def rev(x):
    return x[::-1]


def seamless(x, xf=0.5):
    """Loop sin costura: la cola sobrante se funde (potencia constante) sobre el inicio."""
    k = ns(xf)
    y = x[:-k].copy()
    w = np.linspace(0, np.pi / 2, k)
    y[:k] = y[:k] * np.sin(w) + x[-k:] * np.cos(w)
    return y


# ---------------------------------------------------------------- E/S

def write_wav(path, x, loop=False):
    """WAV mono 16 bit; con loop=True agrega el chunk smpl que Godot detecta solo."""
    d = x + (rng().random(len(x)) - rng().random(len(x))) / 32767.0  # dither TPDF
    pcm = np.clip(np.round(d * 32767), -32768, 32767).astype("<i2").tobytes()
    chunks = b"fmt " + struct.pack("<IHHIIHH", 16, 1, 1, SR, SR * 2, 2, 16)
    chunks += b"data" + struct.pack("<I", len(pcm)) + pcm
    if loop:
        smpl = struct.pack("<9I", 0, 0, int(1e9 / SR), 60, 0, 0, 0, 1, 0)
        smpl += struct.pack("<6I", 0, 0, 0, len(x) - 1, 0, 0)
        chunks += b"smpl" + struct.pack("<I", len(smpl)) + smpl
    with open(path, "wb") as fh:
        fh.write(b"RIFF" + struct.pack("<I", len(chunks) + 4) + b"WAVE" + chunks)


# ---------------------------------------------------------------- loudness

def kweight(x):
    """Filtros K de BS.1770 recalculados para 44.1 kHz."""
    def shelf(f, g, q):
        k = np.tan(np.pi * f / SR)
        vh = 10 ** (g / 20)
        vb = vh ** 0.499666774155
        a0 = 1 + k / q + k * k
        return ([(vh + vb * k / q + k * k) / a0, 2 * (k * k - vh) / a0, (vh - vb * k / q + k * k) / a0],
                [1, 2 * (k * k - 1) / a0, (1 - k / q + k * k) / a0])

    b, a = shelf(1681.974450955533, 3.999843853973347, 0.7071752369554196)
    y = signal.lfilter(b, a, x, axis=0)
    k = np.tan(np.pi * 38.13547087602444 / SR)
    q = 0.5003270373238773
    a0 = 1 + k / q + k * k
    return signal.lfilter([1, -2, 1], [1, 2 * (k * k - 1) / a0, (1 - k / q + k * k) / a0], y, axis=0)


def block_loudness(x, win=0.4):
    y = kweight(x if x.ndim == 2 else x[:, None])
    k = ns(win)
    if len(y) < k:
        y = np.pad(y, ((0, k - len(y)), (0, 0)))
    c = np.concatenate([[0], np.cumsum(np.sum(y ** 2, axis=1))])
    step = ns(0.05)
    starts = np.arange(0, len(y) - k + 1, step)
    return -0.691 + 10 * np.log10((c[starts + k] - c[starts]) / k + 1e-12)


def lufs(x):
    """Loudness integrada con compuerta (mono o estereo)."""
    l = block_loudness(x)
    l = l[l > -70]
    if not len(l):
        return -70.0
    p = 10 ** (l / 10)
    rel = 10 * np.log10(p.mean()) - 10
    return float(10 * np.log10(p[l > rel].mean()))


def write_ogg(path, x, loop=True):
    """OGG Vorbis q5 estereo + .import con el loop (si no existe: Godot le agrega el uid)."""
    pcm = np.clip(x, -1, 1).astype("<f4").tobytes()
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "-",
                    "-c:a", "libvorbis", "-q:a", "5", "-map_metadata", "-1", "-fflags", "+bitexact",
                    "-flags:a", "+bitexact", path], input=pcm, check=True)
    imp = path + ".import"
    flag = "true" if loop else "false"
    if os.path.exists(imp):
        with open(imp) as fh:
            if f"\nloop={flag}\n" in fh.read():
                return
    res = "res://" + os.path.relpath(path, ROOT).replace(os.sep, "/")
    with open(imp, "w") as fh:
        fh.write(f'[remap]\n\nimporter="oggvorbisstr"\ntype="AudioStreamOggVorbis"\n\n[deps]\n\nsource_file="{res}"\n\n'
                 f'[params]\n\nloop={flag}\nloop_offset=0\nbpm=0\nbeat_count=0\nbar_beats=4\n')


def master(x, target, loop=True, ceiling=-3.0, comp=True):
    """EQ suave, compresion lenta, loudness objetivo y limitador. Circular si es loop."""
    pad = min(len(x), ns(3.0))
    y = np.concatenate([x[-pad:], x, x[:pad]]) if loop else np.concatenate([np.zeros((pad, 2)), x, np.zeros((pad, 2))])
    y = hp(y, 28)
    y += 0.18 * hp(y, 6500, 1) - 0.12 * bp(y, 220, 420, 1)  # aire arriba, menos barro
    if comp:
        k = ns(0.05)
        power = np.convolve(np.mean(y ** 2, axis=1), np.ones(k) / k, "same")
        lvl = np.sqrt(signal.sosfiltfilt(_sos("lowpass", 3, 1), power).clip(1e-10))
        th = np.percentile(lvl, 75)
        y *= (np.maximum(lvl / th, 1.0) ** (1 / 2.2 - 1))[:, None]
    y *= 10 ** ((target - lufs(y[pad:pad + len(x)])) / 20)
    ceil = 10 ** ((ceiling - 0.6) / 20)  # margen para el sobrepico de Vorbis
    over = np.maximum(np.abs(y).max(axis=1) / ceil, 1.0)
    if over.max() > 1:  # limitador con anticipacion: la ganancia baja antes del pico
        k = ns(0.004)
        g = minimum_filter1d(1 / over, 2 * k + 1)
        g = uniform_filter1d(g, k)
        y *= g[:, None]
    y = np.clip(y[pad:pad + len(x)], -ceil, ceil)
    if not loop:
        y[:ns(0.004)] *= np.linspace(0, 1, ns(0.004))[:, None]
        y[-ns(0.05):] *= np.linspace(1, 0, ns(0.05))[:, None]
    return y
