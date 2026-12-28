# ADR 0074: fama y juicio por ser tú

Estado: idea aprobada por el director el 28-dic-2026. Falta que la juegue.

## Decisión

- **Motes** en `data/world/fame.json`: once, según lo que más hayas hecho (`Deeds`). Los vecinos te
  llaman por el mote o cantan su copla.
- **Faltas:** matar vecinos suma una falta con su raza; huir de un juicio suma dos. Las muertes en
  batalla no cuentan.
- **Carteles de «se busca»** a partir de tres faltas. Arrancar uno quita una.
- **Juicio** a partir de seis: un vecino trae la citación. Se puede ir o huir. Hay tres acusaciones y
  en cada una habla una IA activa o tú. Una de las IAs te traiciona, sus susurros dan pistas y al
  final puedes señalarla. Reglas en `simulation/trial.gd`; textos en `data/world/trial.json`.
- **Sentencias:** absuelto (reputación y una pieza), multa (pierdes un repuesto) o condena (las piezas
  se gastan, sin llegar a romperse). En los tres casos se perdonan las faltas.
- **`StageWindow`** (`ui/stage_window.gd`) es la ventana común del juicio y de la reunión familiar.

## Provisional

Umbrales, esperas y castigos, constantes en `ZoneFame` y `Trial`.

## Pruebas

`tests/zones/zone_fame_test.gd` y `_comprobar_fama` en `tools/validar_datos.py`.
