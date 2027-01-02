# Revisión de las uniones del mapa

Base revisada en `59277af4`. Se decodificaron los 256 PNG del repositorio y se comprobaron las 480 uniones. Ningún sector casi uniforme. Los 11 avisos corresponden a contrastes localizados. Se conservan las alertas y las imágenes originales.

| Mosaicos (x,z) | Salto medio RGB | Observación en el recorte |
|---|---:|---|
| 4,3 → 5,3 | 59,9 | El agua se aclara al entrar en Cumbres Eternas desde Valle. El contraste termina en la orilla. |
| 10,3 → 11,3 | 44,0 | Hielo y agua oscura en el borde occidental de 11,3. |
| 11,2 → 11,3 | 30,4 | El mismo cuerpo de agua cruza el borde norte. Cumbres Eternas y Tierras Calcinadas. |
| 9,6 → 9,7 | 32,3 | Agua y hielo en la entrada a Cordillera. Las dos orillas continúan. |
| 15,6 → 15,7 | 13,5 | Cambio de textura rocosa entre Calcinadas y Desierto de Cristal. El salto se concentra en la parte oriental. |
| 4,9 → 5,9 | 32,2 | Agua del pantano y agua de río del lado de Ciudad. |
| 5,8 → 5,9 | 25,8 | El mismo cambio de agua junto a las copas. |
| 1,9 → 1,10 | 19,5 | Agua verdosa a azulada entre Pantano y Reino Sumergido. |
| 1,10 → 2,10 | 13,9 | Cambio inverso en la orilla oriental. |
| 4,11 → 4,12 | 29,6 | Tramos de agua entre Pantano y Reino Sumergido, interrumpidos por tierra y vegetación. |
| 5,11 → 5,12 | 22,8 | Continuación del cambio anterior en la mitad occidental. |

El análisis cruzó los recortes con la zonificación de `tools/mundo/mundo.py` en los centros de los sectores de 256 m. En `src/world/mundo/sector.gd`, el centro determina la región y la selección de materiales de agua y acantilado. Un mosaico cartográfico de 512 m abarca cuatro sectores. Los límites de materiales pueden coincidir con la cuadrícula y producir cambios bruscos incluso en el mismo lago. Esas discontinuidades visuales siguen presentes. Una nueva captura con los mismos materiales no las suaviza.

No hubo evidencia de sectores vacíos, desplazamiento de geometría o cambios de exposición de borde completo. No se recapturaron sectores. La revisión no sustituye una comparación en vivo cuando cambian los materiales.

## Cómo verificar un aviso

Cada archivo `union_X_Z_X_Z.png` muestra 96 píxeles de cada lado sin interpolar. El primer sector ocupa la mitad superior. Las uniones verticales se transponen. El perfil de luminancia mide el cambio medio firmado de la primera a la segunda mitad en 16 tramos de 64 píxeles. Un cambio del mismo signo mayor de 6 en todos los tramos sugiere revisar la iluminación. Es una señal para inspección y no una orden de regeneración.
