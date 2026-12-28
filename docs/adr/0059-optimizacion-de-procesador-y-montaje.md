# ADR 0059: Optimización del procesador, el montaje de zonas y el panel

- Estado: aceptada
- Fecha: 28-dic-2026
- Relacionadas: 0031 (pasos con dirección), 0032 (rendimiento), 0057 (peligros), 0058 (aspecto de las zonas)

## Contexto

El director quiere el juego bien optimizado. Se midieron las 24 zonas en la nube, sin gráfica: el coste
medio de los guiones ya era bajo (alrededor de 1 ms por fotograma), pero había tirones y montar una zona
tardaba 232 ms de media.

## Decisión

| Qué pasaba | Qué se hace |
|---|---|
| Un grupo que echaba a andar a la vez pisaba en el mismo fotograma, cada 0,3 s | Cada personaje empieza en un punto al azar de su primer paso. El jugador, no: su primer paso suena al momento |
| Cada paso abría un archivo Ogg (unos 0,65 ms) | Los seis pasos se guardan en WAV sin comprimir. Son los mismos sonidos, convertidos con ffmpeg |
| Cada personaje leía el catálogo de sonidos entero | Se lee una vez y se comparte |
| La rejilla de rutas miraba cada celda contra cada obstáculo | Se rellena por rectángulos. 725 258 celdas comparadas con el código anterior: ninguna distinta |
| Cada esqueleto montaba sus animaciones | Una biblioteca por vista, compartida |
| La simulación repartía entre hilos una resta por habitante | Un bucle (sustituye lo hecho para P-30 en ese punto) |
| El chat rehacía la lista de nombres cada segundo y mezclaba rectángulos y textos, igual que el panel del cuerpo | La lista cambia solo si cambia algo, y los textos se dibujan al final |

De paso se corrige un fallo: al crecer un habitante se dejaban tres huecos de esqueleto para cinco vistas.
Ahora los quita `GuardVisual.reset_rigs()`.

## Medidas

En la nube, sin tarjeta gráfica. Valen las proporciones, no los números.

| | Antes | Después |
|---|---|---|
| Montar una zona, media de las 24 | 232 ms | 78 ms |
| Montar la primera ciudad | 494 ms | 116 ms |
| Fotogramas de más de 8 ms (1500 por zona, 24 zonas) | 118 | 18 |
| Llamadas de dibujo del panel y lo que queda a la vista | 69 | 46 |

Con el aspecto nuevo de la ADR 0058 encima, montar una zona queda en unos 155 ms.

## Consecuencias

- El panel sale idéntico píxel a píxel en la captura comparada (sin movimiento).
- Los pasos de un grupo ya no suenan al unísono: es el único cambio que se puede notar al jugar.
- `tools/audio/gen_audio.py` escribe los pasos en WAV.
- Sin comprobar: Windows y la gráfica Intel HD 520 del director.
