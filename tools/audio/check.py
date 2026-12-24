"""Verificacion numerica y laminas de espectrogramas: python3 tools/audio/check.py [dir_laminas]"""
import collections
import glob
import os
import re
import subprocess
import sys
import warnings

import numpy as np
from scipy.io import wavfile

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from synth import SR, block_loudness, lufs  # noqa: E402

AUDIO = os.path.join(HERE, "..", "..", "assets", "audio")
ELEMS = "fuego hielo electricidad oscuridad arcano gravedad".split()
FOES = "acechador guardian hechicero invocador espectro esbirro custodio madre_ecos coloso inquisidor arcanista".split()
STATES = "idle alerta ataque dolor muerte".split()


def expected():
    doc = open(os.path.join(HERE, "..", "..", "docs", "arq", "03_audio.md"), encoding="utf-8").read()
    ui = re.search(r"`(ui_mover .*?)`", doc).group(1)
    names = []
    for tok in ("paso_{tierra,piedra,madera,nieve,agua}_1..4 salto aterrizaje esquiva espada_swing_1..3 "
                "espada_impacto_1..3 impacto_piedra_1..2 impacto_metal_1..2 bloqueo_1..2 parada_perfecta arco_tensar "
                "arco_disparo_1..2 flecha_impacto rotura_arma escudo_on escudo_golpe escudo_rompe sin_mana "
                "enfriamiento_listo congelar romper_hielo trueno_1..3 meteorito_caida meteorito_impacto "
                "transformacion dragon_rugido dragon_aleteo tormenta_bucle aviso_fuerte aviso_area aviso_proyectil "
                + ui).split():
        bases = [tok]
        m = re.search(r"\{(.*)\}", tok)
        if m:
            bases = [tok[:m.start()] + o + tok[m.end():] for o in m.group(1).split(",")]
        for b in bases:
            r = re.match(r"(.*)_1\.\.(\d)$", b)
            names += [f"{r.group(1)}_{i}" for i in range(1, int(r.group(2)) + 1)] if r else [b]
    for e in ELEMS:
        names += [f"lanzar_{e}", f"impacto_{e}_1", f"impacto_{e}_2", f"bucle_{e}"]
    names += [f"{f}_{s}" for f in FOES for s in STATES]
    amb = re.search(r"Ambientes \(.*?\): `(.*?)`", doc).group(1).split()
    mus = re.search(r"Música \(.*?: `(.*?)`", doc).group(1)
    music = []
    for tok in (mus + " victoria derrota descubrimiento").split():
        m = re.match(r"(.*)_\{(.*)\}", tok)
        music += [f"{m.group(1)}_{o}" for o in m.group(2).split(",")] if m else [tok]
    return {"sfx": names, "amb": amb, "musica": music}


def load(path):
    if path.endswith(".wav"):
        with warnings.catch_warnings():
            warnings.simplefilter("ignore")  # chunk smpl
            _, d = wavfile.read(path)
        return d.astype(float) / 32768
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, "<f4").reshape(-1, 2).astype(float)


def db(v):
    return 20 * np.log10(v + 1e-12)


def metrics(x):
    mono = x if x.ndim == 1 else x.mean(axis=1)
    spec = np.abs(np.fft.rfft(mono)) ** 2
    f = np.fft.rfftfreq(len(mono), 1 / SR)
    loud = np.nonzero(np.abs(mono) > 10 ** (-60 / 20))[0]
    return {
        "dur": len(x) / SR,
        "peak": db(np.abs(x).max()),
        "rms": db(np.sqrt(np.mean(x ** 2))),
        "lufs": lufs(x),
        "max100": float(np.max(block_loudness(x, 0.1))),
        "dc": float(np.abs(np.mean(x, axis=0)).max()),
        "clip": int(np.sum(np.abs(x) >= 0.999)),
        "cent": float(np.sum(f * spec) / np.sum(spec)),
        "lead": loud[0] / SR if len(loud) else 99,
        "tail": (len(mono) - 1 - loud[-1]) / SR if len(loud) else 99,
    }


def seam(x):
    """Salto en el punto de loop relativo al percentil 99.9 de los saltos internos (<1 = inaudible)."""
    y = x if x.ndim == 2 else x[:, None]
    d = np.abs(np.diff(y, axis=0))
    d2 = np.abs(np.diff(y, 2, axis=0))
    wrap = np.concatenate([y[-2:], y[:2]])
    j = np.abs(np.diff(wrap, axis=0))[1]
    j2 = np.abs(np.diff(wrap, 2, axis=0)).max(axis=0)
    return float(max(np.max(j / (np.percentile(d, 99.9, axis=0) + 1e-9)),
                     np.max(j2 / (np.percentile(d2, 99.9, axis=0) + 1e-9))))


def similarity(a, b):
    """Maxima correlacion cruzada normalizada entre variantes."""
    n = len(a) + len(b)
    c = np.fft.irfft(np.fft.rfft(a, n) * np.conj(np.fft.rfft(b, n)), n)
    return float(np.max(np.abs(c)) / (np.linalg.norm(a) * np.linalg.norm(b) + 1e-12))


def sheet(files, path, cols=6):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    rows = (len(files) + cols - 1) // cols
    fig, axes = plt.subplots(rows, cols, figsize=(cols * 3, rows * 1.8), squeeze=False)
    for ax in axes.flat:
        ax.axis("off")
    for ax, p in zip(axes.flat, files):
        x = load(p)
        mono = x if x.ndim == 1 else x.mean(axis=1)
        nfft = 1024 if len(mono) < SR * 8 else 4096
        ax.axis("on")
        ax.specgram(mono + 1e-9, NFFT=nfft, Fs=SR, noverlap=nfft // 2, vmin=-120, vmax=-30, cmap="magma")
        ax.set_yscale("symlog", linthresh=300)
        ax.set_ylim(20, 20000)
        ax.set_title(os.path.basename(p).rsplit(".", 1)[0], fontsize=8)
        ax.tick_params(labelsize=6)
    fig.tight_layout()
    fig.savefig(path, dpi=80)
    plt.close(fig)


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else None
    total, problems = 0, []
    exp = expected()
    for kind, ext in (("sfx", "wav"), ("amb", "ogg"), ("musica", "ogg")):
        files = sorted(glob.glob(os.path.join(AUDIO, kind, "*." + ext)))
        have = {os.path.basename(p)[:-4] for p in files}
        if not files:
            continue
        problems += [f"{kind}: falta {n}" for n in exp[kind] if n not in have]
        problems += [f"{kind}: sobra {n}" for n in have - set(exp[kind])]
        size = sum(os.path.getsize(p) for p in files)
        total += size
        rows, data = {}, {}
        for p in files:
            name = os.path.basename(p)[:-4]
            x = data[name] = load(p)
            m = rows[name] = metrics(x)
            loop = kind != "sfx" or "bucle" in name
            if kind == "musica" and name in ("victoria", "derrota", "descubrimiento"):
                loop = False
            if loop:
                m["seam"] = seam(x)
                if m["seam"] > 1.0:
                    problems.append(f"{name}: costura {m['seam']:.2f}")
            elif kind == "sfx" and m["lead"] > 0.12 and not re.match("lanzar|impacto|trueno|botin_mitico|runa_nueva", name):  # crecen al reves
                problems.append(f"{name}: silencio inicial {m['lead']:.2f}s")
            if m["peak"] > -2.0:
                problems.append(f"{name}: pico {m['peak']:.1f}")
            if m["peak"] < -20:
                problems.append(f"{name}: casi mudo {m['peak']:.1f}")
            if m["dc"] > 0.003:
                problems.append(f"{name}: DC {m['dc']:.4f}")
            if m["clip"]:
                problems.append(f"{name}: clipping {m['clip']}")
        groups = collections.defaultdict(list)
        for n in data:
            r = re.match(r"(.*)_\d$", n)
            if r:
                groups[r.group(1)].append(n)
        sims = {g: max(similarity(data[a], data[b]) for i, a in enumerate(v) for b in v[i + 1:])
                for g, v in groups.items() if len(v) > 1}
        problems += [f"{g}: variantes casi iguales {s:.2f}" for g, s in sims.items() if s > 0.9]
        print(f"\n== {kind}: {len(files)} archivos, {size / 1e6:.1f} MB")
        for k in ("dur", "peak", "rms", "lufs", "max100", "cent", "seam"):
            v = [m[k] for m in rows.values() if k in m]
            if v:
                print(f"  {k:7s} min {min(v):9.2f}  med {np.median(v):9.2f}  max {max(v):9.2f}")
        if sims:
            print(f"  similitud variantes: max {max(sims.values()):.2f}")
        if kind != "sfx":
            for n, m in rows.items():
                print(f"  {n:18s} {m['dur']:7.3f}s pico {m['peak']:5.1f} lufs {m['lufs']:6.1f} cent {m['cent']:6.0f}"
                      + (f" costura {m['seam']:.2f}" if "seam" in m else ""))
        if out:
            os.makedirs(out, exist_ok=True)
            for old in glob.glob(os.path.join(out, kind + "_*.png")):
                os.remove(old)
            per = 30 if kind == "sfx" else 16
            order = sorted(files, key=lambda p: exp[kind].index(os.path.basename(p)[:-4])
                           if os.path.basename(p)[:-4] in exp[kind] else 999)
            for i in range(0, len(order), per):
                sheet(order[i:i + per], os.path.join(out, f"{kind}_{i // per + 1}.png"), 6 if kind == "sfx" else 4)
    print(f"\nTOTAL {total / 1e6:.1f} MB | problemas: {len(problems)}")
    for p in problems:
        print("  -", p)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
