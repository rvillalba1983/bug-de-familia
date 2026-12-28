# ADR 0066: lluvia visible, casas opacas y bordes del mapa

- Estado: aceptada
- Fecha: 28-dic-2026
- Relacionadas: 0057 (peligros), 0058 (aspecto de las zonas), 0059 (optimización)

## Contexto

Al grabar un vídeo del juego se vieron tres fallos de aspecto. El director pidió arreglarlos.

## Decisión

| Qué pasaba | Qué se hace |
|---|---|
| La lluvia ácida eran gotas finas, transparentes y repartidas en un área mucho mayor que la pantalla | Gotas más grandes, claras y opacas, que nacen justo encima de la pantalla. Siguen a la cámara y no al jugador, que en los bordes del mapa no está en el centro |
| Las dos casas grandes de Despliegue Cero se aclaraban a 460 de su interior | Se aclaran entre 220 y 60, medidos al edificio dibujado: quien está detrás del tejado también se ve |
| Fuera del mapa se veía el gris del motor | `MapEdge` pinta el mismo suelo en penumbra, solo por fuera del mapa |
| El desplazamiento de la cámara por los paneles dejaba sin ver la franja derecha de todas las zonas, con sus salidas | `CameraZoom` amplía el límite derecho lo mismo que desplaza |

Las distancias y el número de gotas (220) son provisionales.

## Rendimiento

La lluvia sigue siendo una sola llamada de dibujo. El suelo deja de pintarse sobre un fondo liso del
mismo tamaño. Sin medir en una gráfica real.
