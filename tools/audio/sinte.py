"""Secuenciador minimo sobre libfluidsynth (ctypes): el soundfont se carga una sola vez."""
import ctypes as C
import ctypes.util

import numpy as np

from synth import SR

SOUNDFONT = "/usr/share/sounds/sf3/MuseScore_General.sf3"  # MIT, paquete musescore-general-soundfont


class Sinte:
    def __init__(self):
        lib = C.CDLL(ctypes.util.find_library("fluidsynth"))
        for fn, res, args in [
            ("new_fluid_settings", C.c_void_p, []), ("fluid_settings_setnum", C.c_int, [C.c_void_p, C.c_char_p, C.c_double]),
            ("fluid_settings_setint", C.c_int, [C.c_void_p, C.c_char_p, C.c_int]), ("new_fluid_synth", C.c_void_p, [C.c_void_p]),
            ("fluid_synth_sfload", C.c_int, [C.c_void_p, C.c_char_p, C.c_int]),
            ("fluid_synth_program_select", C.c_int, [C.c_void_p, C.c_int, C.c_int, C.c_int, C.c_int]),
            ("fluid_synth_noteon", C.c_int, [C.c_void_p, C.c_int, C.c_int, C.c_int]),
            ("fluid_synth_noteoff", C.c_int, [C.c_void_p, C.c_int, C.c_int]),
            ("fluid_synth_cc", C.c_int, [C.c_void_p, C.c_int, C.c_int, C.c_int]),
            ("fluid_synth_system_reset", C.c_int, [C.c_void_p]),
            ("fluid_synth_write_float", C.c_int, [C.c_void_p, C.c_int, C.c_void_p, C.c_int, C.c_int, C.c_void_p, C.c_int, C.c_int]),
        ]:
            f = getattr(lib, fn)
            f.restype, f.argtypes = res, args
        self.lib = lib
        st = lib.new_fluid_settings()
        lib.fluid_settings_setnum(st, b"synth.sample-rate", SR)
        lib.fluid_settings_setnum(st, b"synth.gain", 0.4)
        for key, val in [(b"synth.reverb.active", 0), (b"synth.chorus.active", 0), (b"synth.polyphony", 512),
                         (b"synth.dynamic-sample-loading", 1)]:
            lib.fluid_settings_setint(st, key, val)
        self.syn = lib.new_fluid_synth(st)
        self.sf = lib.fluid_synth_sfload(self.syn, SOUNDFONT.encode(), 1)
        if self.sf < 0:
            raise RuntimeError("falta " + SOUNDFONT)

    def render(self, program, events, length):
        """events: (muestra, orden, tipo, a, b) con tipo 'on'|'off'|'cc'. Devuelve estereo float."""
        lib, syn = self.lib, self.syn
        lib.fluid_synth_system_reset(syn)
        lib.fluid_synth_program_select(syn, 0, self.sf, 0, program)
        out = np.zeros((length, 2), dtype=np.float32)
        base = out.ctypes.data
        pos = 0

        def write(upto):
            nonlocal pos
            n = min(upto, length) - pos
            if n > 0:
                ptr = C.c_void_p(base + pos * 8)
                lib.fluid_synth_write_float(syn, n, ptr, 0, 2, ptr, 1, 2)
                pos += n

        for at, _, kind, a, b in sorted(events):
            write(at)
            if kind == "on":
                lib.fluid_synth_noteon(syn, 0, a, b)
            elif kind == "off":
                lib.fluid_synth_noteoff(syn, 0, a)
            else:
                lib.fluid_synth_cc(syn, 0, a, b)
        write(length)
        return out.astype(float)
