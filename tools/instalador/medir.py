"""Mide la versión instalada. No importa el proyecto ni ejecuta el instalador."""
from datetime import datetime
import hashlib
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[2]


def summary(data):
    sections = {}
    mode = ""
    for line in data.splitlines():
        if line.startswith("== "):
            mode = line[3:].split(" (")[0]
            continue
        match = re.match(r"^(.+?)\s+([\d.]+) fps.*?peor 1%\s+([\d.]+)", line)
        if match and mode and not mode.startswith("desglose"):
            scene, fps, low = match.groups()
            sections.setdefault(mode, []).append((float(fps), float(low), scene))
    lines = ["Escena con menor promedio por prueba"]
    for mode, samples in sections.items():
        fps, low, scene = min(samples)
        lines.append(f"{mode} / {scene}: {fps:.1f} FPS, peor 1% {low:.1f} FPS")
    return "\n".join(lines) if sections else ""


def samples(data):
    mode = ""
    rows = {}
    for line in data.splitlines():
        if line.startswith("== "):
            mode = line[3:].strip()
        match = re.match(r"^(.+?)\s+([\d.]+) fps.*?peor 1%\s+([\d.]+)", line)
        if mode and match:
            rows[(mode, match[1].strip())] = (float(match[2]), float(match[3]))
    return rows


def comparison(data, reports, signature):
    current = samples(data)
    for old in sorted(reports.glob("*_v*.txt"), reverse=True):
        text = old.read_text(encoding="utf-8", errors="replace")
        if "SHA-256 PCK: " + signature in text or not text.rstrip().endswith("FIN"):
            continue
        previous = samples(text)
        common = sorted(current.keys() & previous.keys())
        if common:
            lines = ["Cambios frente a " + old.name + " (FPS promedio / 1% low)"]
            for key in common:
                a, b = current[key]
                x, y = previous[key]
                lines.append(f"{key[0]} / {key[1]}  {a-x:+.1f} / {b-y:+.1f}")
            return "\n".join(lines)
    return "Sin medición comparable de otra compilación."


def peak_ram(pid):
    """Pico de memoria residente del juego, incluido el arranque."""
    if sys.platform != "win32":
        return 0
    import ctypes as ct
    from ctypes import wintypes as wt

    class Counters(ct.Structure):
        _fields_ = [("cb", wt.DWORD), ("faults", wt.DWORD),
                    ("peak", ct.c_size_t), ("rest", ct.c_size_t * 7)]

    kernel = ct.WinDLL("kernel32")
    kernel.OpenProcess.restype = wt.HANDLE
    kernel.OpenProcess.argtypes = (wt.DWORD, wt.BOOL, wt.DWORD)
    kernel.CloseHandle.argtypes = (wt.HANDLE,)
    read = ct.WinDLL("psapi").GetProcessMemoryInfo
    read.argtypes = (wt.HANDLE, ct.POINTER(Counters), wt.DWORD)
    handle = kernel.OpenProcess(0x1000, False, pid)
    if not handle:
        return 0
    try:
        counters = Counters()
        counters.cb = ct.sizeof(counters)
        return counters.peak if read(handle, ct.byref(counters), counters.cb) else 0
    finally:
        kernel.CloseHandle(handle)


def measure(game, reports, version):
    content = game.with_suffix(".pck")
    if not game.is_file() or not content.is_file():
        raise FileNotFoundError(f"Instalá la versión {version} antes de medir. No se encontró {game}")
    reports.mkdir(parents=True, exist_ok=True)
    stamp = datetime.now().strftime("%Y%m%d-%H%M%S-%f")
    print("Identificando el contenido instalado…")
    with content.open("rb") as stream:
        signature = hashlib.file_digest(stream, "sha256").hexdigest()
    report = reports / f"{stamp}_v{version}_{signature[:12]}.txt"
    raw = report.with_suffix(".parcial")
    print(f"Juego: {game}\nInforme: {report}")
    print("Dejá el juego en primer plano varios minutos. Se cierra solo al terminar.")
    with tempfile.TemporaryDirectory(dir=reports, prefix="sesion-") as temp:
        env = dict(os.environ, APPDATA=temp, LOCALAPPDATA=temp)
        log = Path(temp) / "motor.log"
        peak = 0
        with subprocess.Popen([game, "--log-file", str(log), "--", "--medir=" + raw.as_posix()], cwd=game.parent, env=env) as result:
            while result.poll() is None:
                peak = max(peak, peak_ram(result.pid))
                try:
                    result.wait(timeout=1)
                except subprocess.TimeoutExpired:
                    pass
        diagnostic = log.read_text(encoding="utf-8", errors="replace") if log.exists() else ""
    data = raw.read_text(encoding="utf-8") if raw.exists() else ""
    if result.returncode or not data.rstrip().endswith("\nFIN") or "fps" not in data:
        raise RuntimeError(f"Prueba incompleta. Código {result.returncode}. Revisá {reports}")
    overview = summary(data) + "\n" + comparison(data, reports, signature)
    overview += f"\nPico de RAM residente del juego: {peak / 1048576:.1f} MB" if peak else "\nPico de RAM no disponible"
    if diagnostic:
        shader_errors = sum("Too many instances using shader" in line or "global_shader_uniforms.instance_buffer_pos.has" in line for line in diagnostic.splitlines())
        overview += f"\nErrores de reserva de shaders: {shader_errors}"
        if shader_errors or "SCRIPT ERROR:" in diagnostic:
            report.with_suffix(".log").write_text(diagnostic, encoding="utf-8")
            overview += "\nAdvertencia: hay errores del motor. Revisá el .log antes de comparar los FPS."
    else:
        overview += "\nNo se pudo verificar el registro del motor."
    report.write_text(f"Juego: {game}\nSHA-256 PCK: {signature}\n{overview}\n\n{data}", encoding="utf-8")
    raw.unlink()
    print(overview)
    print(f"Prueba completa. Informe guardado en {report}")


if __name__ == "__main__":
    try:
        project = (ROOT / "project.godot").read_text(encoding="utf-8")
        version = re.search(r'^config/version="(\d+\.\d+\.\d+)"', project, re.M)[1]
        game = Path(os.environ["LOCALAPPDATA"]) / "Programs" / ("Arcane Abyss " + version) / "ArcaneAbyss.exe"
        measure(game, ROOT / "build/rendimiento", version)
    except Exception as error:
        sys.exit(f"ERROR: {error}")
