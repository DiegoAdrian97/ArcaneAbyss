from PIL import Image, ImageEnhance
# brazos sin color propio, para teñirlos según los guantes puestos
im = Image.open("assets/models/fp/brazos_fp_brazo_albedo.png").convert("L").resize((1024, 1024), Image.LANCZOS)
im.point(lambda v: min(255, int(v * 2.1))).save("assets/models/fp/brazos_gris.png", optimize=True)
