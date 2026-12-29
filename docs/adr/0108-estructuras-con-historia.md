# ADR 0108: estructuras con la historia de cada zona

- Fecha: 29-dic-2026
- Estado: aprobado (petición del director); falta que lo vea jugando
- Sustituye: el tejado oscuro de los bloques (ADR 0058) y sus casas en tercera persona (ADR 0084)

## Contexto

El director: «las zonas puestas como negras [...] quiero que sean más estructuras dependiendo de la historia de la
zona» y «pueden ser montañas normales, de basura de algún tipo, si es un cementerio puede tener esa temática. Usemos
estos espacios muertos para dar carácter al juego».

## Decisión

- Los `shape_blocks` conservan posición, tamaño y choque. Lo que se ve lo pone `ZoneStructure`
  (`entities/structures/`), distinto en cada una de las 23 zonas que tienen bloques.
- Cada estructura se describe una sola vez con cuerpos sencillos (`SolidModel`) y de ahí salen el dibujo desde
  arriba y el volumen de la tercera persona, así que las dos vistas enseñan lo mismo.
- Qué hay en cada zona: Antecámara, butacas y columnas de turno; Archivo, archivadores; Asamblea, gradas con
  delegados seta; Atajo, laderas con setas; Cámara, altavoces y timbres; Camino, encías con muelas; Cañón, mesetas
  y bocas de eco; Cementerio, tumbas de robot; Colmena, celdas de miel; Cumbre, picos de papel; Desguace, montañas
  de chatarra; Enchufe, una toma gigante y su circuito; Encrucijada y Gran Cruce, barrios de cada raza; Mercado,
  puestos; Instalación, despachos con cajas caducadas; Lonja, casas de empeño; Paso, sierra nevada con sus nueve
  escalones; Polígono, naves y camiones; Sendero, las casas del medio; Taller, bancos y máquinas; Última Ruta,
  gasolinera, motel y almacén; Valle, bancales a escuadra.
- El dibujo no asoma más de 44 unidades por detrás de la huella (`limit_overhang`): no esconde a nadie.
- La forma depende solo del sitio, así que es igual en cada partida. De noche se encienden ventanas y pilotos.
- Una malla por estructura y vista. La zona más cargada tarda unos 0,2 s más en montarse en la máquina de pruebas.
- Origen del dibujo: código propio, sin recursos externos.

## Cómo cambiar o añadir una

El método `_<zona>` de `LandStructures`, `RoomStructures` o `TownStructures`, y la zona en `ZoneStructure.MAKERS`.
Pruebas: `tests/zones/zone_structures_test.gd`. Alturas en tercera persona, provisionales: `RISE_BY_ZONE`.
