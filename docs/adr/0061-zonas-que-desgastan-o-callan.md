# ADR 0061: zonas que desgastan piezas o callan a las IAs

Estado: alcance aprobado por el director el 28-dic-2026 («Zonas que dañan piezas o callan IAs»).
Aplica la decisión P-04. Falta que los juegue.

## Contexto

P-04 fija dos tipos de zona que quitan cosas: las que desgastan o rompen piezas de forma
permanente y las que silencian a las IAs activas y anulan sus ventajas mientras estés dentro.
No había nada programado.

## Decisión

- Una zona lo declara en la sección opcional `climate` de `data/zones/<id>.json`. Lo aplica
  `ZoneClimate` (`scenes/zones/zone_climate.gd`), que documenta el formato.
- **Desgaste (`wear`):** cada zona gasta un tipo de pieza (brazos, piernas, metal, lo que no es
  metal o todo), así que cambiar de piezas sirve de defensa. No gasta bajo techo, bajo un toldo
  ni conversando. Puede romper piezas, pero nunca toca la cabeza ni se lleva la última pierna:
  la zona sola no mata.
- **Silencio (`mute`):** `AiTeam.silenced` hace que ninguna IA pueda hablar, y con eso dejan de
  contar sus ventajas y también sus sabotajes. No se guarda en la partida: lo pone la zona al
  montarse. El protagonista sigue hablando.
- Un rótulo fijo dice siempre qué hace la zona, y el chat marca a las IAs como calladas.
- `tools/validar_datos.py` comprueba la sección.

## Reparto y valores (provisionales)

| Zona | Efecto |
|---|---|
| `taller`, `canon` | Desgastan brazos |
| `ultima_ruta` | Desgasta piernas |
| `desguace` | Desgasta brazos y piernas de metal |
| `colmena` | Desgasta brazos y piernas que no son de metal |
| `instalacion` | Desgasta brazos y piernas |
| `archivo`, `cementerio`, `antecamara`, `cumbre` | Callan a las IAs |

El desgaste es de 0,06 por segundo sobre 100: una pieza nueva aguanta casi media hora.

## Comprobado

`tests/zones/zone_climate_test.gd` y `tests/ui/irc_chat_test.gd`. **Sin comprobar:** jugado a
mano, en Windows y si el ritmo de desgaste resulta justo.
