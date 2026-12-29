# ADR 0096: Las muertes extrañas las sufre el propio cuerpo

- Fecha: 2026-12-29
- Estado: Aceptada

## Contexto
Las doce muertes de P-27 (ADR 0033) estaban en la partida y salían siempre, pero el director no
las vio al jugar. El cuerpo caía como un muerto corriente y encima se pintaban cuadraditos o
rectángulos transparentes de unos píxeles, descolocados y durante poco más de un segundo; algunos
no se borraban. Además, en las cuatro razas sin esqueleto (Plegado, Eco, Grux y Manada) el cohete,
el muelle, el origami y la prensa movían o encogían al personaje entero, no solo su dibujo.

## Decisión
1. `StrangeDeath` sustituye al cuerpo: recorta el dibujo del personaje y lo rompe, dobla, congela
   o lanza. Vale para cualquier raza con dibujo, tenga o no esqueleto. No mueve al personaje.
2. `DeathMoves` pinta cada muerte en función del segundo, siempre igual para el mismo instante, y
   `DeathShapes` junta los triángulos. La vista 2D los dibuja con `combat/death.gdshader` y la
   tercera persona los pone de pie con `StrangeDeath3D`, así que una muerte se programa una vez.
3. Duran entre 2 y 4 segundos y dejan restos propios (charco, botas humeantes, muelle, cubo,
   avión de papel...) hasta que se retira el cadáver. Los restos se convierten como antes.
4. Cada una lleva su grito de tebeo (`cry` y `cry_at` en `deaths.json`), `DeathCry`.
5. `DeathEffect` queda solo para las chispas del protagonista.

Los progenitores siguen con la caída corriente, para que su cuerpo quede visible (ADR 0043).

## Consecuencias
- El reparto por razas, los números de la semilla y `corpse_time` no cambian.
- Una muerte nueva es una función en `DeathMoves`, su nombre en `ALL` y su entrada en los datos.
- Tiempos y medidas provisionales. Sin sonido propio.
- Al terminar no se vuelve a calcular nada: los restos son un dibujo fijo.
