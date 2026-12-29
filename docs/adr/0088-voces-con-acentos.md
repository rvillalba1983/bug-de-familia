# ADR 0088: voces con acentos y palabras inventadas

Estado: elegido por el director el 28-dic-2026 tras oír tres muestras («Mezcla: vecinos bajito, IAs normal»).
Pidió además que no digan palabras reales. Falta que las oiga jugando.

## Decisión

- **Hay 40 acentos humanos de 32 idiomas**, hechos con modelos de voz de Piper en local
  (`tools/audio/gen_voces.py`). Sustituyen a los 40 perfiles sintéticos de la ADR 0013.
- **Cada IA y el protagonista hablan en voz normal, cada uno con su acento.** Conservan el timbre de radio, eco o
  distorsión de la ADR 0031. El tono de cada IA se nota menos que antes, para que siga sonando a persona.
- **Los vecinos cuchichean** (`NeighbourWhispers`) cuando pasas cerca, cuando sueltan un bocadillo y cuando hablan
  contigo. Cada uno tiene siempre el mismo acento, que sale de su identificador.
- **Callan** si están en guardia, peleando o detrás de una pared. Suenan tres a la vez como mucho.
- **El volumen es el de «Voces» en F1.** Los susurros usan azar propio y no cambian la semilla de la partida.

## Palabras inventadas

Cada palabra se monta con los sonidos de su idioma y se descarta si se parece a una del diccionario español, del
inglés o del suyo. No hay diccionario para finés, albanés, árabe, tártaro, asamés, oriya, kazajo ni japonés, y los
de nepalí y persa no se usan por la escritura: ahí las palabras son más largas, pero podría colarse alguna.

## Licencias

Solo voces CC0 o CC BY 4.0. `docs/creditos_voces.md` tiene la lista. **Antes de publicar el juego hay que enseñar
esos créditos dentro de él.**

**Volumen de los susurros:** el director lo bajó a la mitad (10 dB) el 29-dic tras oír el vídeo.

## Provisional

Distancia, pausas y volúmenes (constantes de `NeighbourWhispers` y `BlablaVoice`) y qué acento le toca a cada IA
(`data/audio/library.json`, `voices.normal`).

## Pruebas

`tests/core/voces_test.gd`.
