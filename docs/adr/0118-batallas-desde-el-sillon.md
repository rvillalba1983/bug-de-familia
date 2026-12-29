# ADR 0118: las batallas se ven en 3D desde un sillón

Estado: decidido por el director el 29-dic-2026. Falta que lo juegue. Sustituye al ADR 0025.

## Decisión del director

«La vista de batalla desde lejos no me gusta, la vamos a quitar.» Cuando hay una batalla, el protagonista
aparece en un sillón con palomitas y jaleando la pelea, que se ve en 3D.

## Cómo queda

- La oferta de siempre sigue: unirse a un bando, verla desde el sillón o pasar. M sienta a quien se ha unido.
- Se ve en 3D también si se juega con la vista de siempre, que vuelve sola al levantarse (Esc o V).
- 1, 2 y 3 siguen dando x1, x2 y x4. El sillón va siempre en tiempo real.
- Come palomitas, anima cada pocos segundos, salta y las tira cuando cae alguien y, al terminar, lo celebra o
  se enfurruña cuatro segundos. Si se unió a un bando, anima a ese.

## Solución técnica

- `ui/battle_seat.gd` (`BattleSeat`) sustituye a `StrategyView`. Fuerza la tercera persona con
  `ViewSwitcher.force` y usa un plano prestado (`CameraShot`), como las bromas de la cámara (ADR 0086), que no
  pueden saltar mientras tanto.
- El cuerpo del protagonista no se mueve de su sitio en la partida: solo se dibuja en el sillón
  (`ThirdPersonView.sit`). Si alguien lo ataca, se levanta.
- `view3d/armchair_3d.gd` hace sillón, cubo y palomitas con formas de Godot. No hay recursos nuevos.
- La cámara busca el corrillo más cercano y corta a otro lado si una pared lo tapa o el sillón no cabe.
- Los combatientes se paran a 52 unidades y hacen el gesto de golpear (`Guard.brawl`); antes se empujaban
  sin moverse los brazos. El alcance y el daño no cambian. Quien recibe un golpe parpadea, en las dos vistas.

## Provisional

Distancias, tiempos, frases (`data/world/battles.json`, `cheer*`) y colores.

## Pruebas

`tests/despliegue_cero/battle_test.gd`. `tools/captura_sillon.gd` saca capturas en cualquier zona con batallas.
