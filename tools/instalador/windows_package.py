"""Crea el MSI por usuario y su instalador gráfico. Requiere Python 3.12 x64."""
import ctypes
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import uuid
import warnings

with warnings.catch_warnings():
    warnings.simplefilter("ignore", DeprecationWarning)
    import msilib as m
    from msilib import schema, sequence

# Mantener la identidad del MSI de 0.6.0 ya distribuido.
UPGRADE = "{A379B738-306F-4162-9113-F0F0C14E8130}"
TEMPLATE = Path(__file__).with_name("Setup.cs.in")


def guid(key):
    return "{" + str(uuid.uuid5(uuid.UUID(UPGRADE), key)).upper() + "}"


def digest(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest().upper()


def write_msi(version, files):
    product = "Arcane Abyss " + version
    label = ("ABYSS060" if version == "0.6.0" else "AA" + guid(version)[1:7]) + "|" + product
    db = m.init_database("game.msi", schema, product, guid(version), version, "Diego Adrian")

    def add(table, *rows):
        m.add_data(db, table, list(rows))

    info = db.GetSummaryInformation(8)
    info.SetProperty(m.PID_WORDCOUNT, 10)  # comprimido, por usuario
    info.SetProperty(m.PID_PAGECOUNT, 500)
    info.SetProperty(m.PID_APPNAME, "Arcane Abyss")
    info.Persist()
    add("Property", ("UpgradeCode", UPGRADE), ("ARPNOMODIFY", "1"),
        ("ARPPRODUCTICON", "Game.ico"), ("LIMITUI", "1"), ("INSTALLLEVEL", "1"))
    add("Directory",
        ("TARGETDIR", None, "SourceDir"),
        ("LocalAppDataFolder", "TARGETDIR", "."),
        ("Apps", "LocalAppDataFolder", "Programs"),
        ("InstallDir", "Apps", label),
        ("DesktopFolder", "TARGETDIR", "."),
        ("ProgramMenuFolder", "TARGETDIR", "."),
        ("GameMenu", "ProgramMenuFolder", label))
    add("Feature", ("Core", None, "Arcane Abyss", None, 1, 1, None, 0))
    add("LaunchCondition", ("VersionNT64 OR Installed", "Arcane Abyss requiere Windows de 64 bits."))
    # Detectar productos por UpgradeCode. Misma versión se reinstala desde el lanzador.
    add("Property", ("SecureCustomProperties", "AA_OLDER;AA_NEWER"))
    add("Upgrade", (UPGRADE, None, version, None, 0, None, "AA_OLDER"),
        (UPGRADE, version, None, None, 2, None, "AA_NEWER"))
    add("LaunchCondition", ("NOT AA_NEWER OR REMOVE", "Ya hay una versión más reciente de Arcane Abyss."))
    # Quitar el producto anterior dentro de la transacción para admitir rollback.
    def upgrade_sequence(rows):
        for action, condition, order in rows:
            if action == "RemoveExistingProducts":
                yield action, "AA_OLDER", 1520
            elif action == "LaunchConditions":
                yield action, condition, 250
            else:
                yield action, condition, order

    add("InstallExecuteSequence", *upgrade_sequence(sequence.InstallExecuteSequence))
    add("InstallUISequence", *[row for row in upgrade_sequence(sequence.InstallUISequence) if row[2] > 0])
    add("Icon", ("Game.ico", m.Binary("icono.ico")))

    for i, (key, filename, path) in enumerate(files, 1):
        # El código de componente no debe compartirse entre carpetas de versiones distintas.
        suffix = "" if version == "0.6.0" else "/" + version
        add("Component", (key, guid("file/" + key + suffix), "InstallDir", 260, None, "Reg" + key))
        add("Registry", ("Reg" + key, 1, "Software\\ArcaneAbyss\\" + version, key, "[#" + key + "]", key))
        add("FeatureComponents", ("Core", key))
        file_version = version + ".0" if key == "Game" else None
        add("File", (key, key, filename, path.stat().st_size, file_version, None, 512, i))

    for name, directory, title, args in [
        ("Play", "GameMenu", label, None),
        ("Desktop", "DesktopFolder", label, None),
        ("Bench", "GameMenu", "MEDIR|Medir rendimiento", "-- --medir"),
    ]:
        add("Shortcut", (name, directory, title, "Game", "[#Game]", args, None, None,
                         "Game.ico", 0, 1, "InstallDir"))
    add("RemoveFile", ("RemoveMenu", "Game", None, "GameMenu", 2),
        ("RemoveApp", "Game", None, "InstallDir", 2))

    m.FCICreate("game.cab", [(str(path), key) for key, _, path in files])
    add("Media", (1, len(files), None, "#game.cab", None, None))
    m.add_stream(db, "game.cab", "game.cab")
    db.Commit()


def package(root, version):
    """Se ejecuta en un directorio de trabajo nuevo, en el mismo disco que el destino."""
    if not m.AMD64:
        raise RuntimeError("Se necesita Python 3.12 de 64 bits.")
    shutil.copyfile(root / "assets/ui/icono.ico", "icono.ico")
    shutil.copyfile(root / "tools/instalador/lateral.bmp", "lateral.bmp")
    shutil.copyfile(root / "tools/instalador/LEEME.txt", "LEEME.txt")
    shutil.copyfile(root / "docs/CREDITOS.md", "CREDITOS.md")
    files = [
        ("Game", "ARCANE~1.EXE|ArcaneAbyss.exe", Path("win/ArcaneAbyss.exe")),
        ("Content", "ARCANE~1.PCK|ArcaneAbyss.pck", Path("win/ArcaneAbyss.pck")),
        ("Guide", "LEEME.txt", Path("LEEME.txt")),
        ("Credits", "CREDITOS.MD", Path("CREDITOS.md")),
    ]
    for i, dll in enumerate(sorted(Path("win").glob("*.dll"))):
        files.append((f"DLL{i}", f"LIB{i}.DLL|{dll.name}", dll))
    for _, _, path in files:
        if path.stat().st_size == 0:
            raise RuntimeError(f"Archivo vacío: {path}")
    write_msi(version, files)

    msi = Path("game.msi")
    if ctypes.windll.msi.MsiVerifyPackageW(str(msi.resolve())) != 0:
        raise RuntimeError("Windows no pudo validar el paquete MSI.")
    print("Verificando archivos comprimidos y creando el instalador…", flush=True)
    windir = Path(os.environ["WINDIR"])
    Path("check").mkdir()
    subprocess.run([windir / "System32/expand.exe", "game.cab", "-F:*", "check"],
                   stdout=subprocess.DEVNULL, check=True)
    hashes = {}
    for key, _, path in files:
        hashes[key] = digest(path)
        if digest(Path("check") / key) != hashes[key]:
            raise RuntimeError(f"Falló la verificación de {path}.")

    source = (TEMPLATE.read_text(encoding="utf-8").replace("@VERSION@", version)
              .replace("@PRODUCT_CODE@", guid(version)).replace("@SHA@", digest(msi))
              .replace("@EXE_HASH@", hashes["Game"]).replace("@PCK_HASH@", hashes["Content"])
              .replace("@SIZE@", str(msi.stat().st_size)))
    Path("Setup.cs").write_text(source, encoding="utf-8-sig")
    subprocess.run([windir / "Microsoft.NET/Framework64/v4.0.30319/csc.exe",
                    "/nologo", "/target:winexe", "/platform:x64", "/optimize+",
                    "/resource:lateral.bmp,cover.bmp", "/win32icon:icono.ico",
                    "/out:Setup.exe", "Setup.cs"], check=True)
    exe = Path("Setup.exe").resolve()
    with msi.open("rb") as src, exe.open("ab") as dst:
        shutil.copyfileobj(src, dst, 1024 * 1024)
    subprocess.run([exe, "--verify"], check=True, timeout=180)
    return exe
