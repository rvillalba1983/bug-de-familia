# ADR 0084: tercera persona como segunda vista

Estado: aprobado por el director el 28-dic-2026 («Mi idea es que se pueda usar como ahora o en
tercera persona»). Falta que la juegue.

## Decisión

- **V cambia entre la vista de siempre y la tercera persona**, y el juego recuerda la elegida.
- **La partida sigue ocurriendo en 2D.** `view3d/` solo lee la zona y la dibuja de otra forma: no
  mueve, no decide y no guarda nada. Así las reglas, los guardados y las pruebas valen para las dos.
- **Quien necesite el ratón o un punto de la pantalla pregunta a `WorldView`**, nunca a la cámara 2D.
- **Los personajes siguen siendo los mismos dibujos**, planos y girados hacia la cámara.
- **Controles:** clic derecho hace lo de siempre y arrastrar con él gira la cámara. W va hacia el fondo.
  La rueda acerca y aleja. Las batallas entre razas se ven siempre en 3D (ADR 0118).

## Cómo se dibuja

| Parte | De dónde sale |
|---|---|
| Suelo, conos, minas y marcas | La propia zona 2D, en una imagen que sigue al jugador |
| Edificios y puertas | Un volumen a partir de las paredes, fachadas y bloques |
| Vecinos | Sus esqueletos y su hoja de piezas, en una sola llamada de dibujo |
| Objetos, árboles, drones y bichito | Cada uno se pinta en una casilla de una imagen común |
| Bocadillos, teclas, vida y golpes | Por encima, en el punto de la pantalla que les toca |

Los objetos y los avisos se redirigen con `RenderingServer.canvas_item_set_parent`: no cambian de sitio
en el árbol, y al volver a 2D se devuelven. La vista no se crea hasta que se usa por primera vez.

## Límites

- `Camera3D.project_ray_normal` no tiene en cuenta el centro desplazado: usar `OrbitCamera.ray_through`.
- Una figura nueva que se dibuje sola y cuelgue de `actors` aparece de pie sin hacer nada. Si va tumbada en
  el suelo, hay que añadirla a `ThirdPersonView._lay_flat_things`.
- Un aviso flotante nuevo tiene que entrar en el grupo `Overlay3D.FLOATING`.
- En la nube, sin tarjeta gráfica, cada imagen costaba 2,5 veces más que en 2D con el prototipo. Sin medir en
  un equipo real: el director lo hará cuando esté todo terminado.

## Provisional

Alturas de los edificios, distancias y velocidad de la cámara, luces, niebla y tamaño de los avisos.

## Pruebas

`tests/view3d/`. Comprueban que la misma semilla da la misma partida en las dos vistas y que las 24
zonas se montan en tercera persona.
