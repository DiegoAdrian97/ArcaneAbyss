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
        result = subprocess.run([game, "--log-file", str(log), "--", "--medir=" + raw.as_posix()], cwd=game.parent, env=env)
        diagnostic = log.read_text(encoding="utf-8", errors="replace") if log.exists() else ""
    data = raw.read_text(encoding="utf-8") if raw.exists() else ""
    if result.returncode or not data.rstrip().endswith("\nFIN") or "fps" not in data:
        raise RuntimeError(f"Prueba incompleta. Código {result.returncode}. Revisá {reports}")
    overview = summary(data)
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
