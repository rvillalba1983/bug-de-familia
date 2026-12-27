# ADR 0055: batallas en las nueve zonas con razas rivales

Estado: decisiones del director del 27-dic-2026 (fase 4). Falta que juegue las batallas.

## Decisiones del director

- Solo hay batallas entre razas rivales, en las zonas donde conviven: Jubilados y Mohócratas
  (`despliegue_cero`, `el_enchufe`, `paso`, `taller`), Plegados y Grux (`camino`, `encrucijada`,
  `gran_cruce`, `valle`) y Ecos y Manada (`camara`).
- P-64: si se cambia de zona o se recarga en plena batalla, se corta sin ganador y se puede
  volver a hablar con quien dio la misión para luchar otra vez.
- P-65: ganar la batalla de una misión da una pieza de repuesto del material de la raza que
  gana, además de la reputación.

## Solución técnica

- `BattleDirector` pasa a `scenes/zones/` y trabaja con cualquier `ZoneBase`. `rival_pair()` saca
  la pareja de las razas de la zona; sin pareja, la zona no crea batallas ni sus misiones.
- El frente es el punto medio entre los hogares, salvo en `despliegue_cero`, que conserva el suyo.
- Acude la mitad de cada raza, entre 3 y 8 (`FIGHTING_SHARE`, provisional). Con todos, una
  batalla acababa con una raza entera en las zonas pequeñas. En la primera ciudad siguen
  siendo 8 por bando.
- Al montar la zona, las misiones `en_batalla` vuelven a `contada`. Conservan su plazo, y se
  cancelan si quien las dio cayó en la batalla.
- La pieza la crea `PieceForge` con calidad 0,7 (provisional) para la primera ranura con sitio. Si no cabe
  ninguna, se avisa y no se da. El botín de `data/combat/battles.json` sigue sin usarse: es de
  `BattleSystem`, cuya retirada está en la fase 6.
- La guerra de un caso por datos (`ZoneChallenges`) empieza una batalla real, una sola vez.

## Comprobado

48 batallas simuladas en las ocho zonas nuevas, con el jugador quieto: todas terminaron, en
16-33 s. En todas ganó alguna vez cada raza. En `encrucijada`, con 3 por bando, ganaron más
los Grux: 20 de 30 semillas.
`gran_cruce` da los mismos resultados porque comparte trazado.
Sin comprobar: nadie las ha jugado a mano ni se ha medido la velocidad en el PC del director.
