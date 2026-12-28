# ADR 0058: decoración, noche, halos y sombras en las 24 zonas

Estado: aplicado el 28-dic-2026. Falta que el director lo vea jugando.

## Problema

El director preguntó si servían para el juego las técnicas de un juego 3D (repetición de objetos,
luz direccional, brillo, gradación de color…). La noche visible, las farolas, las grietas, los
charcos y la niebla de la pausa solo existían en `despliegue_cero`; las otras 23 zonas eran un
suelo repetido con dos a cuatro objetos y bloques negros.

## Decisión

El director descarta pasar a 3D y pide llevar cuatro mejoras 2D a todas las zonas, sin zona de
prueba y con el rendimiento como prioridad.

| Mejora | Cómo |
|---|---|
| Decoración | `ZoneDecor`: grupos de piezas según el bioma del suelo, con semilla propia por zona |
| Noche y color | `ZoneAtmosphere`: un `CanvasModulate` con tono por hora real y matiz por bioma |
| Halos | `HaloBatch`: cuadros sumados en una malla para charcos, setas, ventanas y fachadas; `EyeGlow` para los ojos de los Jubilados |
| Sombras alargadas | `LongShadow`: una dirección de sol para muros (malla fija) y personajes (la misma imagen, inclinada) |

- `DespliegueCeroAtmosphere` hereda de `ZoneAtmosphere` y conserva farolas, esporas y lluvia. Su
  ciudad mantiene su suelo; la decoración nueva va en el bosque de alrededor.
- La decoración es solo dibujo. Deja 70 u libres alrededor de lo que se usa, se recoge o explota.
- La noche visible coincide con la de las reglas (21:00 a 8:00). No cambia detección ni alcances.
- Origen de los recursos: dibujo procedural propio en GDScript, sin archivos nuevos ni terceros.

## Rendimiento

- Sin luces 2D, sin resplandor de pantalla y sin nodos por objeto: todo va en mallas por cuadrícula
  de 1000 u y solo se dibuja la parte visible.
- **El filtro de pantalla completa deja de estar siempre puesto.** Era más de una cuarta parte
  del dibujo de la primera ciudad. Ahora solo aparece en la pausa o con contraste alto. Jugando
  queda una viñeta en las esquinas. Se pierden el grano y el refuerzo de saturación.

Medido en la nube, sin gráfica real, de noche y frente a la versión anterior:

| | Primera ciudad | `sendero` | `colmena` |
|---|---|---|---|
| Fotograma con dibujo por software (mediana de tres pasadas) | 43,5 → 33,7 ms | 28,4 → 36,3 ms | 33,0 → 42,1 ms |
| Llamadas de dibujo | 105 → 113 | 87 → 96 | 114 → 123 |
| Procesador por fotograma, sin dibujar | 1,55 → 1,63 ms | — | 0,63 → 0,62 ms |

La subida en las zonas genéricas sale de la decoración (unos 17.000 triángulos en `colmena`). Se
espera mucho menor en una gráfica de verdad, porque el dibujo por software cobra caros los
triángulos pequeños, pero es una suposición. **No se ha medido en una gráfica real**: `tools/medir_windows/MEDIR.bat`.
`tools/captura_zonas.gd` captura y compara las 24 zonas.

## Provisional

Cantidad de decoración, tonos por hora, matices por bioma e intensidad de halos y sombras.
