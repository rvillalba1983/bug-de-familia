# ADR 0101: rasgos, sentidos y armas de cada raza

Estado: aprobado por el director el 29-dic-2026 (programar lo pedido que faltaba). Falta que lo juegue.

## Contexto
`16_razas_facciones.md` da a cada raza sus manías y `31_sistemas_comportamiento.md`, sentidos propios.
En los vecinos solo existía el apagón nocturno de los Jubilados, y todas veían y oían igual. Fuera de
la primera ciudad nadie disparaba.

## Decisión
| Raza | Rasgo | Sentidos | Dispara |
|---|---|---|---|
| Jubilados | Se apagan de noche (ya estaba) | Ven y oyen algo menos | Bolas de petanca |
| Mohócratas | Votan tres veces antes de atacar y a veces sale que no; de día persiguen más despacio | Ven poco pero muy abierto; huelen de cerca | Esporas |
| Plegados | Mojados (lluvia o charcos) no pegan y van lentos | Ven lejos y muy estrecho | Aviones de papel |
| Ecos | Tras cinco segundos sin ruido se desvanecen: lentos y flojos | Casi no ven; oyen mucho, también tras las paredes | Un grito |
| Grux | Se tragan un repuesto tuyo, al pegarte o de carterista | Huelen de cerca | Su dentadura |
| Manada | Solo gira a la derecha: para ir a la izquierda da la vuelta | Huele más que nadie | Paquetes |

- **Oler** no necesita mirar ni lo evitan el agachado o los disfraces, pero sí las paredes. Se dibuja
  como un círculo alrededor del vigilante.
- **Votar** solo es para quien te descubre. Si pegas tú primero, no hay votación.
- **Robo:** el ladrón huye 45 segundos. Un golpe, o la lluvia ácida cerca (huele a azufre), le hace
  devolverlo. Las piezas raras no se roban. La propiedad «Sabor repugnante» los espanta.
- **«Hipotecada»:** a los cinco minutos de llevarla en zonas con Grux viene un cobrador. Se queda tu
  peor repuesto y la deuda se salda, o muerde la pieza y volverá. El mordisco nunca la rompe.
- **Armas:** la segunda vigilante de cada zona dispara el arma de su raza.
- **Los jefes** tienen sus propios sentidos de raza, pero no la manía: ya traen su truco (ADR 0071).
- **Reparto:** datos en `data/world/species_traits.json`; `ZoneTraits` (sentidos y manías) y `ZoneGrux`
  (robos y cobros), con azar propio. Lo robado y la deuda se guardan en `oddities`.

## Provisional
Todos los números de `species_traits.json`, de las armas y de las constantes de las dos clases. El oído
de los Jubilados no puede bajar mucho: con él se resuelve la vía ruidosa de tres casos.

## Pruebas
`tests/zones/zone_traits_test.gd`, `tests/zones/zone_cases_test.gd` y `_comprobar_rasgos` en
`tools/validar_datos.py`.
