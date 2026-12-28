# ADR 0067: de 80 a 150 habitantes por zona

Estado: alcance aprobado por el director el 28-dic-2026 («Más habitantes por zona»).
Falta que lo juegue y medirlo en su equipo.

## Contexto

`02_DECISIONES.md` pide de 80 a 150 habitantes por zona. Las zonas empezaban con entre 10 y 36
porque cada habitante costaba demasiado: 80 en la Lonja subían la media de 2,57 a 6,03 ms.

## Decisión

- **Población:** cada zona empieza con unos 80 y puede llegar a unos 100, repartidos entre sus
  razas. `tools/validar_datos.py` rechaza menos de 80 al empezar o más de 150 de máximo.
- **Lejos de la cámara:** los pacíficos avanzan cada 6 fotogramas con el tiempo acumulado, y
  no se redibujan. Se montan como mucho 3 dibujos nuevos por fotograma.
- **Órdenes repartidas:** las decisiones de cada segundo se reparten entre sus fotogramas, y
  las zonas vecinas no dan su paso a la vez.
- **Espacio:** pasean por un área que crece con la población, en vez de por su casa.
- **Alarmas:** al pedir ayuda acuden como mucho los 6 más cercanos de la misma raza.
- **Conversaciones y nombres:** no se repiten entre los vivos de la misma raza en una zona.
- **Guardado compacto:** no se escribe lo que está vacío. Las partidas anteriores se cargan.
- **Guerras entre zonas:** el grupo que ataca y los umbrales suben con la población.

## Medidas (CPU de la nube, sin gráfica)

| Zona | Antes de esta ADR | 80 sin optimizar | 80 ahora |
|---|---|---|---|
| Lonja | 2,57 ms (16) | 6,03 ms | 3,23 ms |
| Despliegue Cero | 4,84 ms (36) | 6,92 ms | 5,01 ms |

El guardado con las 24 zonas visitadas pasa de 953 a 1198 KB. En 24 batallas simuladas
en Talleres y Encrucijada, el reparto de victorias es parecido al de antes.

## Límites

Los valores son provisionales. Una partida ya empezada conserva a sus habitantes y se va
llenando con llegadas. Sin medir en Windows ni en la gráfica del director.
