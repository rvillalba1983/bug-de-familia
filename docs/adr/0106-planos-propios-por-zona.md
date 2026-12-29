# ADR 0106: planos propios por zona

- Fecha: 29-dic-2026
- Estado: aprobado por el director el 29-dic, tras ver las tres primeras («Sí, las 20»)

## Contexto

La revisión general (ADR 0095) vio que 23 de las 24 zonas compartían casi el mismo plano: un cuadrado de
4000 × 4000 con cuatro esquinas tapadas, el inicio en el centro y el recinto del caso en el mismo sitio.

## Decisión

Las 23 zonas estrenan plano. `despliegue_cero` conserva el suyo.

| Zona | Plano |
|---|---|
| Gran Mercado | Hileras de puestos con calles y el puesto central en medio de la plaza (4600 × 4000) |
| Colmena Fúngica | Celdas a tresbolillo que solo se comunican por huecos (4200 × 4200) |
| Cañón del Eco | Desfiladero largo que serpentea, con un barranco al este donde está el almacén (3800 × 5400) |
| Las otras 20 | Cada una con una forma sacada de su nombre: estanterías en el Archivo, corros en la Cámara, tumbas en el Cementerio, cuello de botella en el Paso, zigzag en el Sendero... Las formas están en `PLANS` |

- `tools/planos_zona.py` es la fuente: bloques, salidas, barrios, inicio y recinto van a mano; objetos, pistas,
  refugios y puntos del reparto se colocan solos en suelo libre y alcanzable. Repetirlo da lo mismo.
  Las salidas y sus caminos van aparte, en el ADR 0107.
- El recinto del caso se muda entero, sin cambiar por dentro: los retos se resuelven igual.
- La zona lleva `plan: 2`. Una partida guardada con otro plano vuelve a sortear el reparto de esa zona, y quien
  se guardó donde ahora hay un edificio sale a la calle (el jugador, al inicio de la zona).
- Historias, vecinos, salidas y destinos no cambian.

## Para deshacerlo

Devolver a su versión anterior los datos de la zona (`data/zones/<zona>.json` y
`data/investigation/case_<zona>.json`) y dejar el código: así se puede deshacer una sola zona, y las partidas
guardadas con el plano nuevo se recolocan solas al volver al viejo.

## Límites conocidos

- Un altar o una pista de recuerdo de una partida ya empezada en una zona conserva su posición antigua.
- En tercera persona los puestos del mercado se ven como casas altas, igual que cualquier otro bloque.
