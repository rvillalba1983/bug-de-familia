# ADR 0116: cada zona tiene sus propios objetos de fondo

**Fecha:** 29-dic-2026. **Estado:** aceptada (aprobada por el director el 29-dic).

## Contexto

Catorce de las 24 zonas repetían los mismos siete objetos de decorado: tres grietas, dos paneles y dos cámaras.
Además, los papeles y tablones pintados en el suelo eran casi tan grandes como un vecino.

## Decisión

- 55 dibujos nuevos, con el estilo y las proporciones del ADR 0117, en `tools/art/objetos_fondo_gen.py`.
- Se colocan en **rincones**: grupos de dos o tres objetos que cuentan algo de la zona (la sala de espera de la
  Antecámara, los ataúdes con corona del Cementerio, la garita y la barrera del Paso). Cada zona tiene entre 10 y 14
  rincones y al menos cinco tipos de objeto; ninguna repite la mezcla de otra.
- La tabla de rincones y la colocación están en `tools/objetos_fondo.py`. Busca suelo libre y alcanzable, lejos de
  recintos, caminos, rutas, pruebas y vecinos, y no mueve nada de lo que ya había. `planos_zona.py` lo llama al
  final, así que rehacer un plano no pierde los objetos. No editar a mano las claves `fondo_*` de los JSON.
- Los paneles y cámaras repetidos se cambian por objetos de la zona, con los mismos ids y materiales: las partidas
  guardadas siguen valiendo.
- Todos se pueden convertir, y los vecinos los usan como sitios a los que pasear (ADR 0091).
- Papeles, tablones y chatarra del suelo, más pequeños.

## Consecuencias

- Unos 25 nodos más por zona. No chocan ni se actualizan: solo se dibujan.
- Provisional: cuántos rincones hay por zona y la distancia entre ellos.
- Origen de los dibujos: generados por código propio, sin servicios externos. Coste: 0.
