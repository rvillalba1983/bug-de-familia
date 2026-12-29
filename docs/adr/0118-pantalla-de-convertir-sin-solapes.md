# ADR 0118: la pantalla de convertir, sin nada encima de nada

Fecha: 29-dic-2026. Estado: aceptada (petición del director).

## Contexto

En «¿Para qué quieres la pieza?» las tres IAs se dibujaban encima de la tira de piezas y del
bocadillo del objeto, y el panel de opciones tapaba el objeto elegido y parte del HUD.

## Decisión

La pantalla se reparte en zonas fijas, iguales en todos los pasos de la conversión:

- Izquierda: las ventanas del HUD, como estaban.
- Arriba: la tira con las siete zonas del cuerpo y sus repuestos.
- Centro: bocadillo, objeto iluminado y, abajo, las opciones.
- Derecha: las tres IAs en columna, más pequeñas (`AiSpectres.use_column()`).

El bocadillo se coloca siempre por debajo de la tira, aunque crezca con la letra grande. La pausa
táctica y el viaje entre zonas conservan las IAs en fila. Sus frases van en un tono más claro.

## Comprobación

`test_nada_se_tapa_al_elegir_para_que_es_la_pieza` mide los rectángulos con letra normal y al 150 %.
