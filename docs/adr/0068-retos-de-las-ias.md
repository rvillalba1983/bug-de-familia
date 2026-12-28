# ADR 0068: retos que proponen las IAs

Estado: idea aprobada por el director el 28-dic-2026. Falta que lo juegue.

## Decisión

- **Cuándo:** con calma (sin pelea ni batalla), una IA activa propone un reto cada dos o tres
  minutos. En las zonas que las callan no hay retos.
- **Cómo se responde:** una tarjeta arriba a la derecha, sin parar el juego. Y acepta y N
  rechaza o se rinde. Sin respuesta en 20 segundos, se retira.
- **Qué pasa:** ganar da una pieza o arregla la más gastada. Perder solo trae burlas.
- **Los nueve retos:** no ser visto, ir agachado, alejarse corriendo, estarse quieto, hablar con
  vecinos, convertir, acertar seguidas, pelear sin perder piezas y salir de una pelea sin pegar.
  Este último sustituye a «ganar sin brazos»: sin brazos el juego no deja golpear.
- **Datos:** retos y frases de las 20 IAs en `data/ai/dares.json`, que comprueba
  `tools/validar_datos.py`. La lógica está en `AiDares` y la tarjeta en `DareCard`.
- **Azar propio:** los sorteos no gastan la semilla de la partida.
- **Se guarda** cuántos se han ganado y perdido, que servirá para la fama. Un reto a medias se
  olvida, sin contar como perdido, al salir de la zona o recargar.

Cantidades, tiempos y premios son provisionales (constantes de `AiDares` y `dares.json`).
