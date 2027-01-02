"""Compilar desde la carpeta abierta, incluidos los cambios sin commit."""
import argparse
import msvcrt
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import traceback

ROOT = Path(__file__).resolve().parents[2]
BUILD = ROOT / "build"
LOG = BUILD / "compilacion.log"
ENGINE = BUILD / "AA060/engine/Godot_v4.8-stable_win64.exe"


def run_engine(command, log, env):
    """Godot puede devolver código cero aunque un script tenga un error."""
    print(" ".join(map(str, command)), file=log, flush=True)
    last = None
    errors = []
    with subprocess.Popen(command, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                          text=True, encoding="utf-8", errors="replace") as child:
        for line in child.stdout:
            # Godot incluye códigos de color aun con la salida redirigida.
            line = re.sub(r"\x1b\[[0-9;]*m", "", line)
            log.write(line)
            match = re.match(r"\[\s*(\d+)%\s*\]\s*(\w+)", line)
            if match:
                progress = (match[2], int(match[1]) // 10)
                if progress != last:
                    print(f"  {match[2]} {match[1]}%", flush=True)
                    last = progress
            if re.match(r"^\s*(?:(?:SCRIPT |SHADER )?ERROR:|FALLA )", line):
                # Godot 4 puede informar recursos/ObjectDB retenidos al cerrar un
                # proceso headless inmediatamente después de cargar la escena
                # principal. Se conserva el mensaje en el registro, pero no se
                # considera un fallo de exportación. Los errores de scripts,
                # shaders y pruebas siguen bloqueando la compilación.
                shutdown_notice = (
                    "resources still in use at exit" in line
                    or "ObjectDB instances were leaked at exit" in line
                )
                if not shutdown_notice:
                    errors.append(line.strip())
        code = child.wait()
    log.flush()
    if code or errors:
        raise RuntimeError("\n".join(errors[:4]) or f"Godot terminó con código {code}.")


sys.path.insert(0, str(ROOT / "tools" / "entregas"))
import aplicar  # noqa: E402


def bump():
    """Sube el último número si el juego cambió desde el instalador de esta versión."""
    path, presets = ROOT / "project.godot", ROOT / "export_presets.cfg"
    project = path.read_bytes()
    match = re.search(rb'^config/version="(\d+)\.(\d+)\.(\d+)"', project, re.M)
    if not match:
        return
    old = b".".join(match.groups()).decode()
    setup = BUILD / f"ArcaneAbyss_{old}_Setup.exe"
    if not setup.is_file():
        return
    built = setup.stat().st_mtime
    changed = any(f.stat().st_mtime > built for folder in ("src", "data", "assets", "scenes")
                  for f in (ROOT / folder).rglob("*")
                  if f.is_file() and f.suffix not in (".import", ".uid"))
    if not changed:
        return
    new = f"{int(match[1])}.{int(match[2])}.{int(match[3]) + 1}"
    path.write_bytes(project.replace(match[0], f'config/version="{new}"'.encode(), 1))
    presets.write_bytes(presets.read_bytes().replace(f'"{old}.0"'.encode(), f'"{new}.0"'.encode()))
    print(f"Hay cambios desde la {old}: esta es la {new}.", flush=True)


def build(play, log):
    engine = Path(os.environ.get("ARCANE_GODOT", ENGINE)).resolve()
    if not engine.is_file():
        raise FileNotFoundError(f"Falta Godot 4.8 en {engine}. Conservá la carpeta build\\AA060\\engine.")
    if not play:
        bump()
    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    match = re.search(r'^config/version="(\d+\.\d+\.\d+)"', project, re.M)
    if not match:
        raise RuntimeError("Revisá config/version en project.godot. Formato esperado: 0.6.0.")
    version = match[1]
    if not play:
        from windows_package import package
        presets = (ROOT / "export_presets.cfg").read_text(encoding="utf-8")
        for field in ("file", "product"):
            if f'application/{field}_version="{version}.0"' not in presets:
                raise RuntimeError("La versión de export_presets.cfg no coincide con project.godot.")
    print(f"Arcane Abyss {version}  |  {ROOT}", flush=True)
    with tempfile.TemporaryDirectory(dir=BUILD, prefix="compilacion-",
                                     ignore_cleanup_errors=True) as temp:
        work = Path(temp)
        env = os.environ.copy()
        for key in ("APPDATA", "LOCALAPPDATA"):
            isolated = work / key
            isolated.mkdir()
            env[key] = str(isolated)
        godot = [engine, "--headless", "--path", ROOT, "--log-file", work / "godot.log"]
        print("Importando cambios en el proyecto…", flush=True)
        run_engine([*godot, "--import"], log, env)
        if play:
            print("Abriendo el proyecto en Godot…", flush=True)
            subprocess.Popen([engine, "--path", ROOT], cwd=ROOT, creationflags=subprocess.CREATE_NO_WINDOW)
            return

        print("Comprobando scripts y escenas…", flush=True)
        run_engine([*godot, "-s", "res://tests/check.gd"], log, env)
        win = work / "win"
        win.mkdir()
        game = win / "ArcaneAbyss.exe"
        print("Exportando Windows x64…", flush=True)
        run_engine([*godot, "--export-release", "Windows", game], log, env)
        if not game.is_file() or not game.with_suffix(".pck").is_file():
            raise RuntimeError("Godot no generó el ejecutable y su archivo PCK.")
        print("Verificando las 273 texturas desde el PCK con perfil limpio…", flush=True)
        clean = env.copy()
        for key in ("APPDATA", "LOCALAPPDATA"):
            profile = work / "perfil-limpio" / key
            profile.mkdir(parents=True)
            clean[key] = str(profile)
        check_log = work / "mapas.log"
        run_engine([game, "--headless", "--quit-after", "120", "--log-file", check_log,
                    "--", "--verify-map-package"], log, clean)
        if "MAP_PACKAGE_OK 273/273" not in check_log.read_text(encoding="utf-8", errors="replace"):
            raise RuntimeError("La verificación de cartografía del PCK no terminó.")
        print("Comprobando el arranque sin ventana…", flush=True)
        run_engine([game, "--headless", "--quit-after", "120", "--log-file", work / "startup.log"], log, env)

        print("Comprimiendo el juego. Este paso puede tardar varios minutos.", flush=True)
        # FCICreate y el compilador de .NET trabajan con rutas relativas al área temporal.
        os.chdir(work)
        try:
            installer = package(ROOT, version)
        finally:
            os.chdir(ROOT)
        target = BUILD / f"ArcaneAbyss_{version}_Setup.exe"
        # Publicar en el mismo volumen solo después de verificar el instalador completo.
        os.replace(installer, target)
        print(f"\nInstalador listo:\n{target}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jugar", action="store_true")
    args = parser.parse_args()
    os.chdir(ROOT)
    BUILD.mkdir(exist_ok=True)
    (BUILD / ".gdignore").touch(exist_ok=True)
    with (BUILD / "compilacion.lock").open("a+b") as lock:
        try:
            msvcrt.locking(lock.fileno(), msvcrt.LK_NBLCK, 1)
        except OSError:
            sys.exit("Ya hay otra compilación en curso.")
        with LOG.open("w", encoding="utf-8") as log:
            try:
                aplicar.todas()
                build(args.jugar, log)
            except Exception as error:
                traceback.print_exc(file=log)
                sys.exit(f"\nERROR: {error}\nRevisá el registro: {LOG}")


if __name__ == "__main__":
    main()
