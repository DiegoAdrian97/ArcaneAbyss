"""El juego se juega solo: recorre el flujo, saca fotos y tiras, y deja un informe en build/recorrido/.

Uso: recorrer.py [--sin-ventana] [escenario…]   (parte del nombre alcanza: "valle", "guerrero")
Los pasos son los de tests/flujo_pasos.gd. Las partidas reales no se tocan: APPDATA va aparte.
"""
from collections import Counter
from datetime import datetime
import os
from pathlib import Path
import re
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[2]
BASE = ROOT / "build" / "recorrido"
sys.path.insert(0, str(ROOT / "tools" / "entregas"))
import aplicar  # noqa: E402
TOTAL = 15 * 60


def clase(rol):
    return (f"real clase={rol} juego foto=inicio tutorial mision=limpiar subir=99 armas movimientos "
            "basico=basico tecnicas definitiva ui=grimorio foto=grimorio cerrar ui=inventario foto=inventario cerrar "
            "ui=personaje foto=personaje cerrar ui=talentos foto=talentos cerrar")


def region(juego, x, z):
    pasos = f"real clase=Guerrero {juego} mision=limpiar subir=99 foto=inicio "
    for nombre, hora in (("dia", 10), ("tarde", 18.5), ("noche", 23)):
        pasos += f"hora={hora} lugares=10,{nombre} "
    pasos += "hora=12 clima=lluvia lugares=10,lluvia clima=despejado hora=11 casas=4 "
    if juego == "juego":  # las cuatro estaciones, en el Valle
        pasos += "".join(f"estacion={n} lugares=2,estacion_{n} " for n in range(4))
    for yaw in (0, 90, 180, 270):
        pasos += f"volar={x},{z},90,{yaw},-12 foto=vuelo_{yaw} "
    return pasos


def pantallas():
    pasos = "real clase=Guerrero juego subir=30 "
    for escala in ("1.0", "1.3"):
        e = escala.replace(".", "")
        pasos += f"escala={escala} "
        for pantalla in ("misiones", "mapa", "artesania", "talentos"):
            pasos += f"ui={pantalla} foto={pantalla}_{e} cerrar "
        pasos += f"tienda=bram foto=comercio_{e} cerrar morir foto=muerte_{e} revivir "
    return pasos


BOT = "bot"  # no son pasos: corre tests/partida_bot.gd, una foto por paso de misión
# (nombre, título, segundos como mucho, pasos). Para agregar un escenario: una línea más.
ESCENARIOS = [
    ("01_menu", "Menú, clases y opciones", 90,
     "menu foto=menu apretar=menu_nueva esperar=40 foto=clases apretar=clase_Guerrero foto=datos "
     "apretar=elegir_aspecto foto=aspecto ui=opciones foto=opciones cerrar"),
    ("02_guerrero", "Guerrero", 240, clase("Guerrero")),
    ("03_asesino", "Asesino", 240, clase("Asesino")),
    ("04_ninja", "Ninja", 240, clase("Ninja")),
    ("05_arcano", "Arcano", 240, clase("Arcano")),
    ("06_mentalista", "Mentalista", 240, clase("Mentalista")),
    ("07_druida", "Druida", 240, clase("Druida")),
    ("08_valle", "Valle de Ceniza", 240, region("juego", 0, 0)),
    ("09_agujas", "Ciudad de las Agujas", 240, region("juego=ciudad", 0, 928)),
    ("10_mazmorras", "Cripta y estrato", 180, "real clase=Guerrero juego mision=limpiar subir=99 cripta salas=6 estrato=0 salas=6"),
    ("11_enemigos", "Enemigos", 180, "real clase=Guerrero juego mision=limpiar subir=99 hora=11 enemigos"),
    ("12_jefes", "Jefes", 300, "real clase=Guerrero juego mision=limpiar subir=99 hora=11 jefes"),
    ("13_encargos", "Encargos", 210, "real clase=Guerrero juego mision=limpiar subir=100 hora=11 encargos"),
    ("14_monturas", "Monturas", 180, "real clase=Guerrero juego mision=limpiar subir=40 hora=11 monturas"),
    ("15_pantallas", "Pantallas a 1.0 y 1.3", 150, pantallas()),
    ("16_historia", "Bot de historia", 300, BOT),
]

MALAS = re.compile(r"SCRIPT ERROR|SHADER ERROR|\bERROR:|^\s*FALLA ")
GRAVES = re.compile(r"SCRIPT ERROR|SHADER ERROR|^\s*FALLA ")


def motor():
    elegido = os.environ.get("ARCANE_GODOT")
    ruta = Path(elegido) if elegido else ROOT / "build/AA060/engine/Godot_v4.8-stable_win64_console.exe"
    if not ruta.is_file():
        raise FileNotFoundError(f"No está Godot en {ruta}. Definí ARCANE_GODOT.")
    return str(ruta)


def correr(comando, log, env, limite):
    """Devuelve el código de salida, o None si hubo que cortarlo."""
    with log.open("wb") as salida:
        hijo = subprocess.Popen(comando, cwd=ROOT, env=env, stdout=salida, stderr=subprocess.STDOUT)
        try:
            return hijo.wait(timeout=limite)
        except (subprocess.TimeoutExpired, KeyboardInterrupt) as corte:
            if sys.platform == "win32":  # el _console.exe lanza otro proceso: cae el árbol entero
                subprocess.run(["taskkill", "/T", "/F", "/PID", str(hijo.pid)], capture_output=True)
            hijo.kill()
            hijo.wait()
            if isinstance(corte, KeyboardInterrupt):
                raise
            return None


def leer(log):
    texto = re.sub(r"\x1b\[[0-9;]*m", "", log.read_text(encoding="utf-8", errors="replace"))
    lineas = texto.splitlines()
    errores = Counter()
    for i, linea in enumerate(lineas):
        if not MALAS.search(linea):
            continue
        donde = lineas[i + 1].strip() if i + 1 < len(lineas) and lineas[i + 1].lstrip().startswith("at:") else ""
        errores[f"{linea.strip()}  {donde}".strip()] += 1
    return lineas, errores


def main(argv):
    sin_ventana = "--sin-ventana" in argv
    pedidos = [a.lower() for a in argv if not a.startswith("--")]
    elegidos = [e for e in ESCENARIOS if not pedidos or any(p in e[0] or p in e[1].lower() for p in pedidos)]
    if not elegidos:
        raise ValueError("Ningún escenario coincide. Hay: " + ", ".join(e[0] for e in ESCENARIOS))
    aplicar.todas()
    godot = motor()
    informe = BASE / datetime.now().strftime("%Y%m%d-%H%M%S")
    datos = BASE / "datos"  # persistente: la caché de impostores sirve entre corridas
    informe.mkdir(parents=True)
    datos.mkdir(exist_ok=True)
    (BASE / ".gdignore").touch()  # que Godot no importe las fotos
    env = dict(os.environ, APPDATA=str(datos), LOCALAPPDATA=str(datos), XDG_DATA_HOME=str(datos))
    version = re.search(r'^config/version="([^"]+)"', (ROOT / "project.godot").read_text(encoding="utf-8"), re.M)
    version = version[1] if version else "?"
    fin = time.monotonic() + TOTAL
    placa = "sin dato"
    filas, errores = [], Counter()

    def escribir(cierre=""):
        texto = [f"Versión {version} · {datetime.now():%d/%m/%Y %H:%M}", f"Placa: {placa}", ""]
        texto += filas + ["", "Errores (veces):"]
        texto += [f"{n:5d}  [{esc}] {linea}" for (esc, linea), n in errores.most_common()] or ["  ninguno"]
        (informe / "resumen.txt").write_text("\n".join(texto + [cierre]) + "\n", encoding="utf-8")

    print(f"Informe: {informe}\nPreparando el proyecto…", flush=True)
    log = informe / "importar.log"
    codigo = correr([godot, "--headless", "--path", str(ROOT), "--import"], log, env, 600)
    errores.update({("importar", k): n for k, n in leer(log)[1].items()})
    if codigo != 0:
        filas.append(f"importar: {'CORTADO' if codigo is None else f'código {codigo}'}")
    fin = time.monotonic() + TOTAL
    for i, (nombre, titulo, limite, pasos) in enumerate(elegidos, 1):
        limite = min(limite, fin - time.monotonic())
        if limite < 20:
            filas.append(f"{nombre:16} SIN TIEMPO (tope de {TOTAL // 60} min)")
            escribir()
            continue
        print(f"{i}/{len(elegidos)} {titulo}", flush=True)
        carpeta = informe / nombre
        carpeta.mkdir()
        comando = [godot, "--path", str(ROOT), "--windowed", "--resolution", "1280x720", "--fixed-fps", "60",
                   "--disable-vsync", "--audio-driver", "Dummy"] + (["--headless"] if sin_ventana else [])
        if pasos == BOT:
            comando += ["-s", "res://tests/partida_bot.gd", "--", carpeta.as_posix()]
        else:
            comando += ["-s", "res://tests/flujo.gd", "--", carpeta.as_posix()] + pasos.split()
        log = informe / (nombre + ".log")
        antes = time.monotonic()
        codigo = correr(comando, log, env, limite)
        segundos = time.monotonic() - antes
        lineas, propios = leer(log)
        errores.update({(nombre, k): n for k, n in propios.items()})
        if placa == "sin dato":
            placa = next((l.strip() for l in lineas if "Using Device" in l), placa)
        cierre = "BOT " if pasos == BOT else f"paso {pasos.split()[-1]} "
        completo = any(l.startswith(cierre) for l in lineas)
        if codigo is None:
            estado = "CORTADO"
        elif codigo or not completo or any(GRAVES.search(k) for k in propios):
            estado = "FALLÓ"
        else:
            estado = "OK"
        filas.append(f"{nombre:16} {estado:8} {segundos:5.0f} s  {len(list(carpeta.glob('*.jpg'))):3d} fotos")
        if estado != "OK":
            print(f"    {estado} (ver {log.name})", flush=True)
        escribir()
    escribir("FIN")
    print(f"Listo. Resumen en {informe / 'resumen.txt'}")


if __name__ == "__main__":
    try:
        main(sys.argv[1:])
    except Exception as error:
        sys.exit(f"ERROR: {error}")
